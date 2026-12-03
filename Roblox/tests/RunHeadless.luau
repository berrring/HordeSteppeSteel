-- Lune adapter: executes production rules without Roblox services.
-- Random is deterministic here but is NOT Roblox's Random implementation.
local fs=require("@lune/fs")
local luau=require("@lune/luau")
local roblox=require("@lune/roblox")
local cache={}
local shared="src/ReplicatedStorage/HordeShared/"
local server="src/ServerScriptService/HordeServer/"
local sharedRefs={Config=shared.."Config.luau",Board=shared.."Board.luau",Combat=shared.."Combat.luau",Economy=shared.."Economy.luau"}
local serverRefs={Match=server.."Match.luau",AI=server.."AI.luau"}
local fakeGame={ReplicatedStorage={HordeShared=sharedRefs},ServerScriptService={HordeServer=serverRefs}}
local Random={}
function Random.new(seed)
 local value=seed or 1
 return {NextNumber=function() value=(value*48271)%2147483647;return value/2147483647 end}
end
local loadModule
loadModule=function(path)
 if cache[path] then return cache[path] end
 local env={game=fakeGame,script={Parent=serverRefs},require=loadModule,Random=Random,Color3=roblox.Color3,Vector3=roblox.Vector3}
 local value=luau.load(fs.readFile(path),{debugName=path,environment=env})()
 cache[path]=value
 return value
end
local function compileTree(path)
 for _,name in ipairs(fs.readDir(path)) do
  local full=path.."/"..name
  if fs.isDir(full) then compileTree(full)
  elseif name:match("%.luau$") then luau.compile(fs.readFile(full)) end
 end
end
compileTree("src")
for _,path in ipairs({"tests/MatchSmoke.luau","tests/Checkpoint2.luau","tests/CampaignScenarios.luau","tests/SkirmishFactions.luau"}) do
 local result=loadModule(path)
 print(path,result)
end
