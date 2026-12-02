-- Run in the Studio Server Command Bar during Play.
local Shared=game.ReplicatedStorage.HordeShared
local C=require(Shared.Config)
local M=require(game.ServerScriptService.HordeServer.Match)
local A=require(game.ServerScriptService.HordeServer.AI)
local tested=0
for faction,profile in pairs(C.SkirmishFactions) do
 local s=M.new(12,1811,faction)
 assert(s.active==faction and s.playerFaction==faction)
 assert(s.cities.sarai.owner==faction and s.cities.sarai.name==profile.start)
 for i,kind in ipairs(profile.units) do
  local army=s.units[s.unitOrder[i]]
  assert(army.kind==kind and army.faction==faction and army.mp>0)
 end
 assert(M.build(s,faction,"sarai","farm"))
 assert(not M.build(s,faction,"sarai","farm"))
 M.begin(s,"rus")
 A.run(s)
 if not s.result then M.begin(s,faction) end
 for id,army in pairs(s.units) do
  assert(s.tiles[army.tile].unit==id)
 end
 tested+=1
end
assert(tested==5)
return tested
