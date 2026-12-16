-- Studio Client command context in a fresh local Play server.
local command=game.ReplicatedStorage.HordeShared.Remotes.Command
local checks={}
local function check(value,label)
 assert(value,label)
 table.insert(checks,label)
end
local function send(input)
 task.wait(.115)
 return command:InvokeServer(input)
end
local start=send({action="start",size=12,seed=1811,faction="mongol"})
check(start.ok and start.state.resources.mongol.gold==34,"Start uses the server's opening funds")
local s=start.state
local world=workspace:WaitForChild("HordeWorld")
local tiles=world.Tiles
local initial=tiles:FindFirstChild("1:6")
local function order(action,extra)
 extra=extra or {}
 extra.action=action
 extra.matchId=s.matchId
 extra.turn=s.turn
 local reply=send(extra)
 s=reply.state
 return reply
end
local wrong=send({action="develop",city="sarai",matchId=s.matchId-1,turn=s.turn})
check(not wrong.ok and s.matchId==wrong.state.matchId,"Old match generation rejected")
local snapshot=table.clone(s.resources.mongol)
check(not order("build",{city="novgorod",kind="farm"}).ok,"Enemy construction rejected")
check(not order("trade",{city="sarai",deal="buyTimber"}).ok,"Trading without a market rejected")
check(s.resources.mongol.gold==snapshot.gold and s.resources.mongol.wood==snapshot.wood,
 "Rejected orders leave resources unchanged")
check(order("build",{city="sarai",kind="farm",gold=9999,cost={}}).ok and s.resources.mongol.gold==snapshot.gold-3
 and s.resources.mongol.wood==snapshot.wood-7,"Server applies canonical cost")
check(order("save").ok,"Session save accepted")
local saved=s
check(order("end",{speed="Fast"}).ok and s.turn==2,"Fast AI turn advances")
check(order("develop",{city="sarai",speed="Instant"}).ok and s.cities.sarai.level==2,"Instant development updates state")
check(order("end",{speed="Instant"}).ok and s.turn==3,"Instant AI turn advances")
check(order("build",{city="sarai",kind="market"}).ok,"Market becomes available in a Town")
check(order("trade",{city="sarai",deal="buyTimber"}).ok and s.tradeTurn.mongol==3,"Exchange updates faction quota")
check(not order("trade",{city="sarai",deal="sellFood"}).ok,"Second exchange rejected")
local loaded=send({action="continue"})
check(loaded.ok and loaded.state.turn==saved.turn and loaded.state.matchId~=saved.matchId,"Restore creates a new match generation")
check(loaded.state.cities.sarai.level==1 and loaded.state.cities.sarai.buildings.farm
 and not loaded.state.cities.sarai.buildings.market and loaded.state.tradeTurn.mongol==nil,"Restore rolls back level, buildings and market quota")
check(loaded.state.resources.mongol.gold==saved.resources.mongol.gold,"Restore rolls back the treasury")
local restarted=send({action="start",size=12,seed=1811,faction="mongol"})
check(restarted.ok and restarted.state.turn==1 and not restarted.state.cities.sarai.buildings.farm,
 "Restart resets development")
check(workspace.HordeWorld==world and world.Tiles:FindFirstChild("1:6")==initial,"Same-map restart retains terrain instances")
check(#world.Armies:GetChildren()==6 and #world.Settlements:GetChildren()==4,"Restart leaves one set of armies and settlements")
return checks
