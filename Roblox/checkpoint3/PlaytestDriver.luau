-- Run in the Studio Client command context during a Checkpoint 3 local Play
-- session. Uses the campaign's regular player command endpoint.
local shared=game.ReplicatedStorage.HordeShared
local C,B=require(shared.Config),require(shared.Board)
local remote=shared.Remotes.Command
local driver={}

local function distances(state,goal)
 local queue,dist={goal},{[goal.id]=0}
 local index=1
 while queue[index] do
  local tile=queue[index]
  index+=1
  for _,nextTile in ipairs(B.neighbors(state,tile)) do
   if dist[nextTile.id]==nil and C.Terrain[nextTile.terrain].move<99 then
    dist[nextTile.id]=dist[tile.id]+1
    table.insert(queue,nextTile)
   end
  end
 end
 return dist
end

function driver.run(mode,speed)
 local response=remote:InvokeServer({action="status"})
 local state=assert(response.state,"Start a campaign first")
 local player=state.playerFaction
 local started=os.clock()
 local timings={}
 local totals={moves=0,attacks=0,recruits=0,builds=0,turns=0}
 local function send(action,args)
  task.wait(.11)
  args=args or {}
  args.action=action
  args.matchId=state.matchId
  args.turn=state.turn
  args.speed=speed
  local before=os.clock()
  local reply=remote:InvokeServer(args)
  if reply.ok then
   timings[action]=timings[action] or {}
   table.insert(timings[action],(os.clock()-before)*1000)
  end
  state=assert(reply.state,reply.message)
  return reply.ok
 end
 local function hit(unit)
  if not unit or unit.attacked or state.result then return end
  local best
  for _,id in ipairs(state.unitOrder) do
   local enemy=state.units[id]
   if enemy and enemy.faction~=player and B.distance(state.tiles[unit.tile],state.tiles[enemy.tile])<=C.Units[unit.kind].range then
    if not best or enemy.hp<best.hp then best=enemy end
   end
  end
  if best and send("attack",{unit=unit.id,target=best.id}) then totals.attacks+=1 end
 end
 for _=1,30 do
  if state.result then break end
  if mode=="active" then
   local route=distances(state,state.tiles[state.cities[state.enemyCapital].tile])
   for _,id in ipairs(state.unitOrder) do
    local unit=state.units[id]
    if state.result then break end
    if not unit or unit.faction~=player then continue end
    hit(unit)
    unit=state.units[id]
    if not unit or state.result then break end
    local range=B.moveRange(state,unit)
    local best,score=nil,math.huge
    for _,tile in ipairs(state.order) do
     if range[tile] then
      local value=(route[tile] or 100)*10+range[tile]
      local city=state.tiles[tile].city
      if city and state.cities[city].owner~=player then value-=6 end
      if value<score then best,score=tile,value end
     end
    end
    if best and (route[best] or 100)<(route[unit.tile] or 100) and send("move",{unit=id,tile=best}) then totals.moves+=1 end
    hit(state.units[id])
   end
   for _,id in ipairs(state.cityOrder) do
    if state.result then break end
    if state.cities[id].owner==player then
     if send("recruit",{city=id,kind="heavy"}) or send("recruit",{city=id,kind="infantry"}) then totals.recruits+=1 end
     if send("build",{city=id,kind="farm"}) then totals.builds+=1 end
    end
   end
  end
  if not state.result then
   assert(send("end"),"End turn was rejected")
   totals.turns+=1
  end
 end
 totals.result=state.result or "unfinished"
 totals.turn=state.turn
 totals.seconds=os.clock()-started
 totals.timing={}
 for action,samples in pairs(timings) do
  table.sort(samples)
  local sum=0
  for _,value in ipairs(samples) do sum+=value end
  totals.timing[action]={count=#samples,mean=sum/#samples,p95=samples[math.ceil(.95*#samples)]}
 end
 return totals
end

return driver
