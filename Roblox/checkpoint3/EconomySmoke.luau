-- Run in Studio's server VM with the Checkpoint 3 economy build.
local server=game.ServerScriptService.HordeServer
local shared=game.ReplicatedStorage.HordeShared
local M,AI=require(server.Match),require(server.AI)
local B,C,E=require(shared.Board),require(shared.Config),require(shared.Economy)
local s=M.new(12,1811)
local faction=s.playerFaction
local capital=s.cities[s.playerCapital]
local other=s.cities[C.SilkRoad.site]
local bank=s.resources[faction]
local checks={}
local function check(condition,label)
 assert(condition,label)
 table.insert(checks,label)
end
local function nextTurn()
 s.turn+=1
 M.begin(s,faction)
end
local function charge(before,cost)
 for _,resource in ipairs(C.ResourceOrder) do
  assert(bank[resource]==before[resource]-(cost[resource] or 0),resource.." charge mismatch")
 end
end

check(E.population(capital)==2 and E.level(capital)==1,"Opening capital is a village with population 2")
check(not M.develop(s,faction,capital.id),"Population gates development")
check(not M.build(s,faction,capital.id,"market"),"Market requires a town")
check(not M.develop(s,faction,s.enemyCapital),"Cannot develop an enemy settlement")
local start=table.clone(bank)
check(M.build(s,faction,capital.id,"farm"),"Farm can be built")
charge(start,C.Buildings.farm.cost)
nextTurn()
check(E.population(capital)==4,"Farm grows population by 2 to village cap")
local funds=bank.gold
bank.gold=0
check(not M.develop(s,faction,capital.id) and E.level(capital)==1,"Unaffordable development is rejected")
bank.gold=funds
local beforeTown,oldYield=table.clone(bank),E.cityIncome(s,capital)
check(M.develop(s,faction,capital.id),"Eligible village develops into town")
charge(beforeTown,C.SettlementLevels[2].cost)
local townYield=E.cityIncome(s,capital)
check(townYield.gold-oldYield.gold==2 and townYield.food-oldYield.food==1,"Town yield matches preview")
check(not M.build(s,faction,capital.id,"market"),"Development uses the construction slot")
nextTurn()
check(M.build(s,faction,capital.id,"market"),"Town can build a market")
local before=table.clone(bank)
check(M.trade(s,faction,capital.id,"buyTimber"),"Market executes a valid order")
check(bank.gold==before.gold-4 and bank.wood==before.wood+2,"Exchange charges 4 and grants 2")
before=table.clone(bank)
check(not M.trade(s,faction,capital.id,"sellFood"),"Faction cannot exchange twice in a turn")
charge(before,{})
check(not M.trade(s,faction,capital.id,"not_a_deal"),"Unknown exchange rejected")
nextTurn()
check(E.population(capital)==7,"Population stops at town cap")
if bank.wood<C.SettlementLevels[3].cost.wood then nextTurn() end
before=table.clone(bank)
check(M.develop(s,faction,capital.id),"Two specialties and population 7 unlock city")
charge(before,C.SettlementLevels[3].cost)
local cityYield=E.cityIncome(s,capital)
check(E.level(capital)==3 and cityYield.wood>townYield.wood,"City increases production")
check(not M.develop(s,faction,capital.id),"No level above city")
for _=1,4 do nextTurn() end
check(E.population(capital)==10,"City population is capped at 10")

local tile=s.tiles[capital.tile]
local neighbors=B.neighbors(s,tile)
for _,adj in ipairs(neighbors) do adj.owner="neutral" end
local localYield=E.terrainProduction(s,capital)
check(localYield.food==1 and localYield.wood==0,"Home Steppe produces local food")
for i=1,2 do neighbors[i].terrain="Forest";neighbors[i].owner=faction end
check(E.terrainProduction(s,capital).wood==1,"Two owned forests add local timber")
local wood=E.cityIncome(s,capital).wood
capital.buildings.lumber=true
check(E.cityIncome(s,capital).wood==wood+5,"Timber specialization gains an additional local timber")

other.owner=faction
local disconnected=M.income(s,faction).gold
check(not E.silkRoad(s,faction),"One market cannot activate a route")
other.buildings.market=true
check(E.silkRoad(s,faction) and M.income(s,faction).gold==disconnected+5,"Ford market adds 2 gold plus 3 trade gold")
other.owner=s.opponentFaction
check(not E.silkRoad(s,faction),"Losing the Ford immediately cuts trade income")

local rival=M.new(12,1811)
local rus=rival.opponentFaction
local rusCapital=rival.cities[rival.enemyCapital]
rival.turn=3
rusCapital.buildings.farm=true
rusCapital.population=4
M.begin(rival,rus)
AI.run(rival)
check(E.level(rusCapital)==2,"AI develops a safe capital")
rival.turn+=1
M.begin(rival,rus)
AI.run(rival)
check(rusCapital.buildings.market,"AI builds a town market")
rival.turn+=1
M.begin(rival,rus)
rival.resources[rus].gold=20
rival.resources[rus].wood=6
AI.run(rival)
check(rival.tradeTurn[rus]==rival.turn,"AI buys scarce timber through its market")
for _,amount in pairs(rival.resources[rus]) do assert(amount>=0) end
return {checks=checks,aiLevel=E.level(rusCapital),aiMarket=true}
