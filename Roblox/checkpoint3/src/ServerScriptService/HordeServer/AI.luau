local C=require(game.ReplicatedStorage.HordeShared.Config)
local B=require(game.ReplicatedStorage.HordeShared.Board)
local M=require(script.Parent.Match)
local A={}
local function enemies(s,u)
 local best,val
 for _,id in ipairs(s.unitOrder) do
  local v=s.units[id]
  if v and v.faction~=u.faction and B.distance(s.tiles[u.tile],s.tiles[v.tile])==1 then
   local score=v.hp-M.damage(s,u,v)
   if not val or score<val then best,val=v,score end
  end
 end
 return best
end
local function distances(s,goal)
 local open={goal}
 local seen={[goal.id]=0}
 local i=1
 while i<=#open do
  local t=open[i];i+=1
  for _,n in ipairs(B.neighbors(s,t)) do
   if C.Terrain[n.terrain].move<99 and not seen[n.id] then
    seen[n.id]=seen[t.id]+1;table.insert(open,n)
   end
  end
 end
 return seen
end
function A.run(s)
 local count=0
 local opponent=s.opponentFaction
 local profile=C.Civilizations[opponent]
 -- Prioritize the threatened owned settlement nearest an enemy.
 local cap=s.tiles[s.cities[s.enemyCapital].tile]
 local threat
 local threatDistance=math.huge
 for _,cityId in ipairs(s.cityOrder) do
  local city=s.cities[cityId]
  if city.owner==opponent then
   for _,unitId in ipairs(s.unitOrder) do
    local enemy=s.units[unitId]
    if enemy and enemy.faction==s.playerFaction then
     local distance=B.distance(s.tiles[enemy.tile],s.tiles[city.tile])
     if distance<=3 and distance<threatDistance then
      threatDistance=distance;threat=s.tiles[enemy.tile];cap=s.tiles[city.tile]
     end
    end
   end
  end
 end
 for _,id in ipairs(s.unitOrder) do
  local u=s.units[id]
  if u and u.faction==opponent and not s.result then
   local victim=enemies(s,u)
   if victim and not u.attacked then if M.attack(s,opponent,id,victim.id) then count+=1 end end
   local goal=threat and cap
   if not goal then
    for _,k in ipairs(s.objectives) do
     local city=s.cities[k]
     if city.owner~=opponent then goal=s.tiles[city.tile];break end
    end
   end
   if goal then
    local route=distances(s,goal)
    local opts=B.moveRange(s,u)
    local best,bestValue
    for _,t in ipairs(s.order) do
     if opts[t] then
      local tile=s.tiles[t]
      local distance=route[t] or 100
      local value=-distance*10-opts[t]*.2+(tile.owner==opponent and 0 or 2)
      if not bestValue or value>bestValue then best,bestValue=t,value end
     end
    end
    local current=route[u.tile] or 100
    if best and (route[best] or 100)<current and M.move(s,opponent,id,best) then count+=1 end
   end
   victim=enemies(s,u)
   if victim and not u.attacked and not s.result then if M.attack(s,opponent,id,victim.id) then count+=1 end end
  end
 end
 if not s.result then
  for _,id in ipairs(s.cityOrder) do
   if s.cities[id].owner==opponent then
    if M.recruit(s,opponent,id,(profile.recruit or profile.start)[s.turn%2+1]) then count+=1 end
    if threat and id==s.tiles[cap.id].city and M.build(s,opponent,id,"fortress") then count+=1
    elseif M.build(s,opponent,id,s.turn%2==0 and "farm" or "lumber") then count+=1 end
   end
  end
 end
 return count
end
return A
