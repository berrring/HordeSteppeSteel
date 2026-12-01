local Shared=game.ReplicatedStorage.HordeShared
local C,B,Combat,E=require(Shared.Config),require(Shared.Board),require(Shared.Combat),require(Shared.Economy)
local M=require(game.ServerScriptService.HordeServer.Match)
local AI=require(game.ServerScriptService.HordeServer.AI)
local checks={}
local function check(ok,label) assert(ok,label);table.insert(checks,label) end
local function place(s,id,key)
 local u=s.units[id];s.tiles[u.tile].unit=nil
 assert(not s.tiles[key].unit);u.tile=key;s.tiles[key].unit=id
 s.tiles[key].terrain="Plains"
end
local s=M.new(12,1811)
place(s,"U1","4:6");place(s,"U4","5:6")
local a,t=s.units.U1,s.units.U4
t.hp=7
for _,n in ipairs(B.neighbors(s,s.tiles[t.tile])) do
 if not n.unit then n.owner="rus";n.terrain="Plains" end
end
local r=Combat.calculate(s,a,t)
check(r.retreated and r.hpAfter>0 and r.hpAfter<=6,"Low-health survivor has deterministic friendly retreat")
check(t.hp==7 and t.tile=="5:6","Calculator is pure")
local dest=r.retreatTo
check(M.attack(s,"mongol",a.id,t.id) and t.tile==dest and s.tiles[dest].unit==t.id and not s.tiles["5:6"].unit,"Retreat commits occupancy exactly once")
check(t.mp==0 and t.attacked and not M.attack(s,"mongol",a.id,t.id),"Retreat spends budgets; repeat attack rejected")
check(s.events[1].result.defenderKind=="infantry" and s.events[1].result.attackerKind=="archer","Result identifies horse archer and infantry")
local blocked=M.new(12,1811)
place(blocked,"U1","4:6");place(blocked,"U4","5:6");blocked.units.U4.hp=7
for _,n in ipairs(B.neighbors(blocked,blocked.tiles["5:6"])) do n.owner="neutral" end
check(Combat.calculate(blocked,blocked.units.U1,blocked.units.U4).retreatBlocked,"No legal escape reports blocked retreat")
blocked.units.U1.kind="spear";blocked.units.U4.kind="archer"
check(Combat.calculate(blocked,blocked.units.U1,blocked.units.U4).counterBonus==4,"Spearman counter against mounted target")
blocked.units.U1.kind="infantry"
check(Combat.calculate(blocked,blocked.units.U1,blocked.units.U4).counterBonus==0,"Infantry receives no spear bonus")
local economy=M.new(12,1811)
economy.resources.mongol.gold=0
local eligible,reason=E.eligible(economy,"mongol","sarai","farm","build")
check(not eligible and reason=="Need 3 more gold." and not M.build(economy,"mongol","sarai","farm"),"UI and server share precise affordability rejection")
economy.resources.mongol.gold=34
check(M.build(economy,"mongol","sarai","farm"),"First build accepted")
local gold,wood=economy.resources.mongol.gold,economy.resources.mongol.wood
check(not M.build(economy,"mongol","sarai","farm") and economy.resources.mongol.gold==gold and economy.resources.mongol.wood==wood,"Duplicate build cannot charge twice")
M.begin(economy,"rus")
gold=economy.resources.rus.gold
check(M.recruit(economy,"rus","novgorod","spear") and economy.resources.rus.gold==gold-C.Units.spear.cost.gold,"Rus recruitment pays exact shared cost")
gold=economy.resources.rus.gold
check(M.build(economy,"rus","novgorod","fortress") and economy.resources.rus.gold==gold-C.Buildings.fortress.cost.gold,"Rus construction pays exact shared cost")
check(not M.attack(economy,"rus","U4","U1"),"Nonadjacent Rus attack rejected")
local poor=M.new(12,1811);M.begin(poor,"rus");poor.resources.rus={gold=0,food=0,wood=0}
local serial=poor.serial;AI.run(poor)
check(poor.serial==serial and next(poor.cities.novgorod.buildings)==nil,"Impoverished AI receives no free units or construction")
local frontier=M.new(12,1811);M.begin(frontier,"rus")
place(frontier,"U1","8:6")
AI.run(frontier)
check(frontier.cities.novgorod.buildings.fortress==true,"Threatened border settlement gains paid fortress")
local passive=M.new(12,1811)
local turns=0
for turn=1,100 do
 if passive.result then break end
 M.begin(passive,"rus");AI.run(passive)
 for _,purse in pairs(passive.resources) do for _,value in pairs(purse) do assert(value>=0) end end
 if not passive.result then passive.turn+=1;M.begin(passive,"mongol") end
 turns=turn
end
check(passive.result=="rus","AI can defeat an idle player through normal turns")
return {checks=checks,passiveDefeatTurn=turns,random="Adapter RNG; repeat in Studio with Roblox Random"}
