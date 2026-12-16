local C=require(game.ReplicatedStorage.HordeShared.Config)
local B=require(game.ReplicatedStorage.HordeShared.Board)
local Combat=require(game.ReplicatedStorage.HordeShared.Combat)
local Economy=require(game.ReplicatedStorage.HordeShared.Economy)
local M={}
local function copy(x)
 if type(x)~="table" then return x end
 local out={}
 for k,v in pairs(x) do out[k]=copy(v) end
 return out
end
function M.snapshot(s) return copy(s) end
M.cityDefense=Combat.cityDefense
function M.income(s,f)
 local out={gold=0,food=0,wood=0}
 local raw={gold=0,food=0,wood=0}
 for _,id in ipairs(s.cityOrder) do
  local city=s.cities[id]
  if city.owner==f then
   for key,value in pairs(Economy.cityIncome(s,city)) do out[key]+=value end
  end
 end
 for _,id in ipairs(s.order) do
  local t=s.tiles[id]
  if t.owner==f then
   local res=C.Terrain[t.terrain].resource
   if res then raw[res]+=1 end
   local perks=C.Civilizations[f].perks
   local bonus=perks and perks.terrainIncome and perks.terrainIncome[t.terrain]
   for key,value in pairs(bonus or {}) do raw[key]+=value end
  end
 end
 for k,v in pairs(raw) do out[k]+=math.floor(v/3) end
 return out
end
local function claim(s,t,owner)
 t.owner=owner
 if not t.city then return end
 local c=s.cities[t.city]
 local prior=c.owner
 c.owner=owner
 for _,n in ipairs(B.neighbors(s,t)) do
  if not n.city and not n.unit and C.Terrain[n.terrain].move<99 then n.owner=owner end
 end
 if prior~=owner then
  c.recruited=nil
  c.built=nil
  s.stats.captures[owner]+=1
  if c.capital then s.result=owner end
  table.insert(s.events,{kind="capture",tile=t.id,text=c.name.." captured by "..C.Factions[owner].name.."."})
 end
end
local function resetBudget(u)
 local def=C.Units[u.kind]
 local perks=C.Civilizations[u.faction].perks
 u.mp=def.move+(def.mounted and perks and perks.mountedMove or 0)
 u.attacked=false
end
local function spawn(s,f,kind,t,ready)
 assert(not t.unit and C.Terrain[t.terrain].move<99)
 s.serial+=1
 local def=C.Units[kind]
 local id="U"..s.serial
 local u={id=id,faction=f,kind=kind,tile=t.id,hp=def.hp,maxHp=def.hp,mp=0,attacked=true}
 if ready then resetBudget(u) end
 s.units[id]=u;table.insert(s.unitOrder,id);t.unit=id
 return u
end
function M.new(n,seed,faction,opponent,mapKey)
 local map=assert(C.MapProfiles[mapKey or C.PrimaryMap],"Unsupported map profile")
 local s=B.generate(n,seed,map)
 local player=faction or map.player
 local rival=opponent or map.opponent
 local profile=assert(C.Civilizations[player],"Unsupported player faction")
 local enemy=assert(C.Civilizations[rival],"Unsupported opponent")
 assert(player~=rival,"Civilizations must differ")
 s.playerFaction=player
 s.opponentFaction=rival
 s.playerCapital=map.playerCapital;s.enemyCapital=map.enemyCapital;s.objectives=table.clone(map.objectives)
 s.turn=1;s.active=player;s.serial=0;s.units={};s.unitOrder={};s.events={}
 s.resources={[player]=copy(C.Start),[rival]=copy(C.Start)}
 s.tradeTurn={}
 s.stats={kills={[player]=0,[rival]=0},captures={[player]=0,[rival]=0},recruits={[player]=0,[rival]=0}}
 for _,p in ipairs({{player,s.playerCapital,profile},{rival,s.enemyCapital,enemy}}) do
  local f,city,side=table.unpack(p)
  local c=s.cities[city]
  c.name=side.capital;c.owner=f
  local home=s.tiles[c.tile]
  claim(s,home,f)
  local positions={{home.q,home.r},{home.q,home.r-1},{home.q,home.r+1}}
  for i,point in ipairs(positions) do
   local tile=s.tiles[B.key(point[1],point[2])]
   if C.Terrain[tile.terrain].move>2 then tile.terrain="Plains" end
   tile.owner=f
   spawn(s,f,side.start[i],tile,f==player)
  end
 end
 return s
end
local function action(s,f)
 return not s.result and s.active==f
end
local function access(s,f,id)
 if not action(s,f) then return nil,"Wait for your turn." end
 local u=s.units[id]
 if not u or u.faction~=f then return nil,"Select one of your units." end
 return u
end
function M.move(s,f,id,dest)
 local u,msg=access(s,f,id)
 if not u then return false,msg end
 local t=s.tiles[dest]
 if not t then return false,"That tile is outside the map." end
 local costs,prev=B.moveRange(s,u)
 if not costs[dest] then return false,"Destination is blocked or out of movement range." end
 local route={dest}
 local k=dest
 while prev[k] and prev[k]~=u.tile do k=prev[k];table.insert(route,1,k) end
 local from=u.tile
 s.tiles[from].unit=nil;t.unit=id;u.tile=dest
 u.mp-=costs[dest]
 table.insert(s.events,{kind="move",unit=id,from=from,route=route})
 claim(s,t,f)
 return true,"Moved "..C.Units[u.kind].name.."."
end
function M.moveGroup(s,f,ids,goalId)
 if not action(s,f) then return false,"Wait for your turn." end
 local goal=s.tiles[goalId]
 if not goal or C.Terrain[goal.terrain].move>=99 or goal.unit then
  return false,"Choose an open land tile or crossing for the group."
 end
 local units,seen={},{}
 for index,id in pairs(ids) do
  if type(index)~="number" or index%1~=0 or index<1 or index>C.MaxUnits
   or type(id)~="string" or seen[id] then return false,"Invalid army group." end
  local u=access(s,f,id)
  if not u then return false,"Select your own armies for a group order." end
  seen[id]=true
  units[index]=u
 end
 -- Reject sparse lists before planning any moves.
 local count=0
 for _ in pairs(seen) do count+=1 end
 for index=1,count do
  if not units[index] then return false,"Invalid army group." end
 end
 local moved=0
 for _,order in ipairs(B.groupMoves(s,units,goal)) do
  if s.result then break end
  if M.move(s,f,order.unit,order.tile) then moved+=1 end
 end
 if moved==0 then return false,"No selected army can advance toward that tile." end
 return true,("Advanced %d of %d armies."):format(moved,count)
end
function M.damage(s,u,target) return Combat.calculate(s,u,target).damage end
function M.attack(s,f,id,targetId)
 local u,msg=access(s,f,id)
 if not u then return false,msg end
 local t=s.units[targetId]
 if not t or t.faction==f then return false,"Choose an enemy unit." end
 if u.attacked then return false,"This unit has already attacked." end
 if B.distance(s.tiles[u.tile],s.tiles[t.tile])>C.Units[u.kind].range then return false,"Enemy is beyond attack range." end
 local result=Combat.calculate(s,u,t)
 local damage=result.damage
 u.attacked=true
 u.mp=math.max(0,u.mp-1)
 t.hp=result.hpAfter
 local detail=Combat.describe(result)
 table.insert(s.events,{kind="attack",unit=id,target=targetId,from=u.tile,tile=t.tile,damage=damage,defeated=t.hp==0,result=result,text=detail})
 if t.hp==0 then
  s.tiles[t.tile].unit=nil
  s.units[targetId]=nil
  s.stats.kills[f]+=1
 end
 if result.retreated then
  s.tiles[t.tile].unit=nil
  t.tile=result.retreatTo;s.tiles[t.tile].unit=targetId;t.mp=0;t.attacked=true
  table.insert(s.events,{kind="move",unit=targetId,from=result.retreatFrom,route={result.retreatTo}})
 end
 return true,detail
end
M.afford=Economy.afford
local function pay(s,f,cost)
 for k,v in pairs(cost) do s.resources[f][k]-=v end
end
M.recruitTile=Economy.recruitTile
function M.recruit(s,f,cityId,kind)
 local ok,reason=Economy.eligible(s,f,cityId,kind,"recruit")
 if not ok then return false,reason end
 local city,def=s.cities[cityId],C.Units[kind]
 local t=Economy.recruitTile(s,city)
 pay(s,f,def.cost)
 local u=spawn(s,f,kind,t,false)
 city.recruited=s.turn
 s.stats.recruits[f]+=1
 table.insert(s.events,{kind="recruit",unit=u.id,tile=t.id,text=C.Units[kind].name.." rallied at "..city.name.."."})
 return true,"Recruited "..def.name..". Ready next turn."
end
function M.build(s,f,cityId,kind)
 local ok,reason=Economy.eligible(s,f,cityId,kind,"build")
 if not ok then return false,reason end
 local city,def=s.cities[cityId],C.Buildings[kind]
 pay(s,f,def.cost);city.buildings[kind]=true;city.built=s.turn
 table.insert(s.events,{kind="build",tile=city.tile,building=kind,faction=f})
 return true,def.name.." constructed at "..city.name.."."
end
function M.develop(s,f,cityId)
 local ok,reason=Economy.canDevelop(s,f,cityId)
 if not ok then return false,reason end
 local city=s.cities[cityId]
 local nextLevel=Economy.level(city)+1
 local definition=C.SettlementLevels[nextLevel]
 pay(s,f,definition.cost)
 city.level=nextLevel
 city.built=s.turn
 table.insert(s.events,{kind="develop",tile=city.tile,level=nextLevel,faction=f})
 return true,city.name.." developed into a "..definition.name.."."
end
function M.trade(s,f,cityId,deal)
 local ok,reason=Economy.canTrade(s,f,cityId,deal)
 if not ok then return false,reason end
 local definition=C.TradeDeals[deal]
 pay(s,f,definition.cost)
 for key,value in pairs(definition.gain) do s.resources[f][key]+=value end
 s.tradeTurn=s.tradeTurn or {}
 s.tradeTurn[f]=s.turn
 table.insert(s.events,{kind="trade",tile=s.cities[cityId].tile,gain=definition.gain,faction=f})
 return true,"Market exchange complete."
end
function M.begin(s,f)
 s.active=f
 local income=M.income(s,f)
 for k,v in pairs(income) do s.resources[f][k]+=v end
 for _,id in ipairs(s.cityOrder) do
  local city=s.cities[id]
  if city.owner==f then city.population=Economy.population(city)+Economy.growth(city) end
 end
 for _,id in ipairs(s.unitOrder) do
  local u=s.units[id]
  if u and u.faction==f then resetBudget(u) end
 end
 return income
end
return M
