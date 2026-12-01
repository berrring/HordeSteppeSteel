-- Automated rules-level campaign, not a substitute for a Studio recording.
local Shared=game.ReplicatedStorage.HordeShared
local C,B=require(Shared.Config),require(Shared.Board)
local M=require(game.ServerScriptService.HordeServer.Match)
local AI=require(game.ServerScriptService.HordeServer.AI)
local function distances(s,goal)
 local q={goal};local dist={[goal.id]=0};local i=1
 while q[i] do
  local t=q[i];i+=1
  for _,n in ipairs(B.neighbors(s,t)) do
   if not dist[n.id] and C.Terrain[n.terrain].move<99 then dist[n.id]=dist[t.id]+1;table.insert(q,n) end
  end
 end
 return dist
end
local function playerTurn(s)
 local function strike(u)
  local best
  for _,id in ipairs(s.unitOrder) do
   local enemy=s.units[id]
   if enemy and enemy.faction=="rus" and B.distance(s.tiles[u.tile],s.tiles[enemy.tile])<=C.Units[u.kind].range then
    if not best or enemy.hp<best.hp then best=enemy end
   end
  end
  if best and not u.attacked then M.attack(s,"mongol",u.id,best.id) end
 end
 local route=distances(s,s.tiles[s.cities.novgorod.tile])
 for _,id in ipairs(s.unitOrder) do
  local u=s.units[id]
  if u and u.faction=="mongol" and not s.result then
   strike(u)
   local range=B.moveRange(s,u);local best;local value=math.huge
   for _,tile in ipairs(s.order) do
    if range[tile] then
     local score=(route[tile] or 100)*10+range[tile]
     if s.tiles[tile].city and s.cities[s.tiles[tile].city].owner~="mongol" then score-=6 end
     if score<value then best=tile;value=score end
    end
   end
   if best and (route[best] or 100)<(route[u.tile] or 100) then M.move(s,"mongol",u.id,best) end
   if not s.result then strike(u) end
  end
 end
 for _,id in ipairs(s.cityOrder) do
  if s.cities[id].owner=="mongol" and not s.result then
   if not M.recruit(s,"mongol",id,"heavy") then M.recruit(s,"mongol",id,"infantry") end
   M.build(s,"mongol",id,"farm")
  end
 end
end
local outcomes={}
for _,scenario in ipairs({"active","idle"}) do
 local s=M.new(12,1811)
 for _=1,100 do
  if scenario=="active" then playerTurn(s) end
  if s.result then break end
  M.begin(s,"rus");AI.run(s)
  if s.result then break end
  s.turn+=1;M.begin(s,"mongol")
 end
 outcomes[scenario]={result=s.result or "unfinished",turn=s.turn}
end
assert(outcomes.active.result=="mongol","Active player should win the reference campaign")
assert(outcomes.idle.result=="rus","Idle player should lose the reference campaign")
return outcomes
