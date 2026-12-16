local C=require(game.ReplicatedStorage.HordeShared.Config)
local B=require(game.ReplicatedStorage.HordeShared.Board)
local E={}
function E.level(city) return city.level or 1 end
function E.population(city) return city.population or (city.capital and 2 or 1) end
function E.terrainProduction(s,city)
 local localYield={gold=0,food=0,wood=0}
 local tile=s.tiles[city.tile]
 local home=C.Terrain[tile.terrain].resource
 local count={}
 for _,neighbor in ipairs(B.neighbors(s,tile)) do
  local resource=C.Terrain[neighbor.terrain].resource
  if resource and neighbor.owner==city.owner then count[resource]=(count[resource] or 0)+1 end
 end
 for _,resource in ipairs(C.ResourceOrder) do
  if resource==home or (count[resource] or 0)>=2 then localYield[resource]=1 end
 end
 return localYield
end
function E.silkRoad(s,f)
 local hub=s.cities[C.SilkRoad.site]
 if not hub or hub.owner~=f or not hub.buildings.market then return false end
 for _,id in ipairs(s.cityOrder) do
  local other=s.cities[id]
  if other~=hub and other.owner==f and other.buildings.market then return true end
 end
 return false
end
function E.cityIncome(s,city)
 local yield={gold=0,food=0,wood=0}
 if city.owner=="neutral" then return yield end
 yield.gold=city.capital and 6 or 4
 yield.food=4
 yield.wood=3
 local surroundings=E.terrainProduction(s,city)
 local levelIncome=C.SettlementLevels[E.level(city)].income
 for _,key in ipairs(C.ResourceOrder) do yield[key]+=surroundings[key]+(levelIncome[key] or 0) end
 for _,kind in ipairs(C.BuildingOrder) do
  if city.buildings[kind] then
   local def=C.Buildings[kind]
   for key,value in pairs(def.income or {}) do yield[key]+=value end
   if def.terrain then yield[def.terrain]+=surroundings[def.terrain] end
  end
 end
 if city.id==C.SilkRoad.site and E.silkRoad(s,city.owner) then yield.gold+=C.SilkRoad.gold end
 return yield
end
function E.specializations(city)
 local specialties={}
 for _,kind in ipairs(C.BuildingOrder) do
  local name=C.Buildings[kind].specialty
  if name and city.buildings[kind] then table.insert(specialties,name) end
 end
 return specialties
end
function E.growth(city)
 return math.min(city.buildings.farm and 2 or 1,C.SettlementLevels[E.level(city)].cap-E.population(city))
end
function E.afford(s,f,cost)
 for _,key in ipairs(C.ResourceOrder) do
  local missing=(cost[key] or 0)-s.resources[f][key]
  if missing>0 then return false,"Need "..missing.." more "..key.."." end
 end
 return true
end
function E.recruitTile(s,city)
 local t=s.tiles[city.tile]
 if not t.unit then return t end
 for _,v in ipairs(B.neighbors(s,t)) do
  if not v.unit and v.owner==city.owner and C.Terrain[v.terrain].move<99 then return v end
 end
end
local function friendly(s,f,cityId)
 if s.result then return false,"Campaign has ended." end
 if s.active~=f then return false,"Wait for your turn." end
 local city=s.cities[cityId]
 if not city or city.owner~=f then return false,"Select a friendly city." end
 return city
end
function E.canDevelop(s,f,cityId)
 local city,reason=friendly(s,f,cityId)
 if not city then return false,reason end
 local nextLevel=C.SettlementLevels[E.level(city)+1]
 if not nextLevel then return false,"This settlement is fully developed." end
 if E.population(city)<nextLevel.population then return false,"Needs "..nextLevel.population.." population." end
 if #E.specializations(city)<nextLevel.buildings then
  return false,("Needs %d economic %s."):format(nextLevel.buildings,nextLevel.buildings==1 and "building" or "buildings")
 end
 if city.built==s.turn then return false,"This settlement already built or upgraded this turn." end
 return E.afford(s,f,nextLevel.cost)
end
function E.canTrade(s,f,cityId,deal)
 local city,reason=friendly(s,f,cityId)
 if not city then return false,reason end
 local definition=C.TradeDeals[deal]
 if not definition then return false,"Unknown exchange." end
 if not city.buildings.market then return false,"Build a Market in this settlement first." end
 if s.tradeTurn and s.tradeTurn[f]==s.turn then return false,"One exchange per faction per turn." end
 return E.afford(s,f,definition.cost)
end
function E.eligible(s,f,cityId,kind,operation)
 local city,reason=friendly(s,f,cityId)
 if not city then return false,reason end
 local definitions=operation=="build" and C.Buildings or operation=="recruit" and C.Units
 local def=definitions and definitions[kind]
 if not def then return false,"Unknown action." end
 if operation=="build" then
  if city.buildings[kind] then return false,"Already built." end
  if E.level(city)<(def.minLevel or 1) then return false,"Develop this settlement to a Town first." end
  if city.built==s.turn then return false,"This settlement already built or upgraded this turn." end
 else
  local roster=C.Civilizations[f].recruit
  if roster and not table.find(roster,kind) then return false,"This civilization cannot recruit that unit." end
  if city.recruited==s.turn then return false,"This city already recruited this turn." end
  local count=0
  for _,u in pairs(s.units) do if u.faction==f then count+=1 end end
  if count>=C.MaxUnits then return false,"Army limit reached." end
  if not E.recruitTile(s,city) then return false,"Clear a city or adjacent friendly tile." end
 end
 return E.afford(s,f,def.cost)
end
return E
