-- Run in the Studio Server command context with the Checkpoint 3 place open.
local Shared=game.ReplicatedStorage.HordeShared
local B=require(Shared.Board)
local C=require(Shared.Config)
local M=require(game.ServerScriptService.HordeServer.Match)
local s=M.new(12,1811)
local ally=s.playerFaction
local goal="4:6"
local units={s.units.U1,s.units.U2,s.units.U3}
local ids={"U1","U2","U3"}
local plan=B.groupMoves(s,units,s.tiles[goal])
assert(#plan>=2,"Opening group must advance multiple armies")
local readOnly=M.snapshot(s)
for _,badList in ipairs({{"U1","U1"},{"U1","U4"},{[1]="U1",[3]="U3"},{[1]="U1",[C.MaxUnits+1]="U2"}}) do
 assert(not M.moveGroup(s,ally,badList,goal),"Invalid group should be rejected")
end
assert(not M.moveGroup(s,ally,ids,s.units.U4.tile),"Occupied enemy tile should be rejected")
for _,id in ipairs(ids) do
 assert(s.units[id].tile==readOnly.units[id].tile and s.units[id].mp==readOnly.units[id].mp)
end
assert(#s.events==0,"Rejected orders must preserve the board")
assert(M.moveGroup(s,ally,ids,goal))
local visited={}
for _,order in ipairs(plan) do
 local u=s.units[order.unit]
 assert(u.tile==order.tile,"Server and preview must agree")
 assert(not visited[u.tile] and s.tiles[u.tile].unit==u.id,"Destination must be unique")
 assert(u.mp>=0 and u.mp<readOnly.units[u.id].mp,"Normal movement cost must be spent")
 assert(s.tiles[u.tile].owner==ally,"Normal territory capture must apply")
 visited[u.tile]=true
end
for _,id in ipairs(ids) do s.units[id].mp=0 end
assert(not M.moveGroup(s,ally,ids,"5:6"),"Spent armies must stay put")
return {moved=#plan,previewMatched=true,invalidOrdersRejected=true}
