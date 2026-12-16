local P=game:GetService("Players")
P.CharacterAutoLoads=false
local Shared=game.ReplicatedStorage:WaitForChild("HordeShared")
local C=require(Shared.Config)
local profile=C.MapProfiles[C.PrimaryMap]
local M=require(script.Parent.Match)
local AI=require(script.Parent.AI)
local Renderer=require(script.Parent.Renderer)
local remote=Shared.Remotes.Command
local combatCue=Shared.Remotes.CombatCue
local renderer=Renderer.new()
local current,saved,host
local busy=false
local generation=0
local last={}
local function response(success,message)
 return {ok=success,message=message,state=current,hasSave=saved~=nil,income=current and M.income(current,current.playerFaction)}
end
local function showMatch()
 generation+=1
 current.matchId=generation
 renderer:reset(current)
 renderer:update(current)
end
local function process(player,r)
 if type(r)~="table" or type(r.action)~="string" then return response(false,"Invalid command.") end
 if r.action=="status" then return response(true) end
 if host and host~=player then return response(false,"This server already has a campaign commander.") end
 local now=os.clock()
 if now-(last[player] or -10)<.09 then return response(false,"One command at a time.") end
 last[player]=now
 local action=r.action
 if action=="start" then
  local n=r.size
  if type(n)~="number" or not profile.sizes[n] or r.faction~=profile.player then
   return response(false,"Choose an available civilization and supported map.")
  end
  local seed=r.seed
  if type(seed)~="number" or seed~=seed or seed%1~=0 or seed<1 or seed>2000000000 then seed=Random.new():NextInteger(1,2000000000) end
  host=player
  current=M.new(n,seed,profile.player,profile.opponent)
  showMatch()
  return response(true,"Capture "..current.cities[current.enemyCapital].name..". Use a labeled ford or bridge.")
 elseif action=="continue" then
  if not saved then return response(false,"No checkpoint in this server session.") end
  host=player
  current=M.snapshot(saved);current.events={}
  showMatch()
  return response(true,"Checkpoint restored.")
 end
 if not current or host~=player then return response(false,"Start a campaign first.") end
 if r.matchId~=current.matchId or r.turn~=current.turn then
  return response(false,"That order belongs to an earlier campaign or turn.")
 end
 local commander=current.playerFaction
 if action=="save" then
  if current.active~=commander or current.result then return response(false,"Save during your active turn.") end
  saved=M.snapshot(current);saved.events={}
  return response(true,"Checkpoint saved for this server session.")
 end
 if current.active~=commander or current.result then return response(false,"The campaign is no longer accepting orders.") end
 current.events={}
 local speed=type(r.speed)=="string" and C.AnimationSpeed[r.speed] or C.AnimationSpeed.Normal
 local success,message
 if action=="move" and type(r.unit)=="string" and type(r.tile)=="string" then success,message=M.move(current,commander,r.unit,r.tile)
 elseif action=="moveGroup" and type(r.units)=="table" and type(r.tile)=="string" then
  success,message=M.moveGroup(current,commander,r.units,r.tile)
 elseif action=="attack" and type(r.unit)=="string" and type(r.target)=="string" then success,message=M.attack(current,commander,r.unit,r.target)
 elseif action=="recruit" and type(r.city)=="string" and type(r.kind)=="string" then success,message=M.recruit(current,commander,r.city,r.kind)
 elseif action=="build" and type(r.city)=="string" and type(r.kind)=="string" then success,message=M.build(current,commander,r.city,r.kind)
 elseif action=="develop" and type(r.city)=="string" then success,message=M.develop(current,commander,r.city)
 elseif action=="trade" and type(r.city)=="string" and type(r.deal)=="string" then success,message=M.trade(current,commander,r.city,r.deal)
 elseif action=="end" then
  local enemy=current.opponentFaction
  M.begin(current,enemy)
  local actions=AI.run(current)
  if not current.result then
   current.turn+=1
   local inc=M.begin(current,commander)
   message=string.format("%s took %d actions. Income +%d gold, +%d food, +%d wood.",
    C.Factions[enemy].name,actions,inc.gold,inc.food,inc.wood)
  else message=C.Factions[enemy].name.." seized "..current.cities[current.playerCapital].name.."." end
  success=true
 else success=false;message="Unknown or malformed order." end
 if success then
  local strike=action=="attack" and current.events[1] or nil
  local playback=action=="end" and math.min(speed,C.AnimationSpeed.Fast) or speed
  local windup=renderer:update(current,current.events,strike,playback)
  if strike then
   combatCue:FireClient(player,current.matchId,strike,windup,playback,false)
  elseif action=="end" then
   local shown,count={},0
   for index=#current.events,1,-1 do
    local event=current.events[index]
    if event.kind=="attack" and not shown[event.tile] then
     shown[event.tile]=true
     count+=1
     combatCue:FireClient(player,current.matchId,event,(.32+(count-1)*.13)*playback,playback,true)
     if count==4 then break end
    end
   end
  end
 end
 return response(success,message)
end
remote.OnServerInvoke=function(player,r)
 if busy then return response(false,"An order or enemy turn is being resolved.") end
 busy=true
 local ok,value=xpcall(process,debug.traceback,player,r)
 busy=false
 if ok then return value end
 warn("[HORDE] Command failed: "..tostring(value))
 return response(false,"The order stopped due to a server error.")
end
P.PlayerRemoving:Connect(function(player)
 last[player]=nil
 if host==player then host=nil end
end)
print("[HORDE] Campaign server ready.")
