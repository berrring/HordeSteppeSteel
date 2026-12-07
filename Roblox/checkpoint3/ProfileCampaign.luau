-- Studio Client command context. Start a campaign first. This script is not
-- embedded in the shipping place.
local Run=game:GetService("RunService")
local Stats=game:GetService("Stats")
local Scene=game:GetService("SceneAnalysisService")
local Lighting=game:GetService("Lighting")
local player=game.Players.LocalPlayer
local camera=workspace.CurrentCamera
local world=assert(workspace:FindFirstChild("HordeWorld"),"Start a campaign")
local digits=function(x) return math.round(x*100)/100 end

local function memory()
 local out={total=digits(Stats:GetTotalMemoryUsageMb())}
 for _,name in {"LuaHeap","Instances","GraphicsMeshParts","GraphicsTexture","GraphicsParticles","PhysicsParts","Gui"} do
  local tag=Enum.DeveloperMemoryTag[name]
  if tag then out[name]=digits(Stats:GetMemoryUsageMbForTag(tag)) end
 end
 return out
end

local function scenes()
 local out={}
 for _,name in {"GetInstanceCompositionAsync","GetTriangleCompositionAsync","GetScriptMemoryAsync"} do
  local ok,result=pcall(function() return Scene[name](Scene) end)
  if not ok then out[name]=tostring(result);continue end
  local data={total=result.Size or result.Sizes,groups={}}
  for _,node in result.Children or {} do data.groups[node.Name]=node.Size or node.Sizes end
  if name=="GetScriptMemoryAsync" then
   local function scan(node)
    if node.Children then
     for _,child in node.Children do scan(child) end
    elseif node.Name:find("Horde",1,true) then data.groups[node.Name]=node.Size end
   end
   scan(result)
  end
  out[name]=data
 end
 return out
end

local function sample()
 local elapsed,renderCpu,renderGpu,frames=0,0,0,{}
 repeat
  local dt=Run.RenderStepped:Wait()
  elapsed+=dt
  renderCpu+=Stats.RenderCPUFrameTime
  renderGpu+=Stats.RenderGPUFrameTime
  table.insert(frames,dt*1000)
 until elapsed>=5
 table.sort(frames)
 return {fps=digits(#frames/elapsed),p95ms=digits(frames[math.ceil(#frames*.95)]),
  renderCpuMs=digits(renderCpu*1000/#frames),renderGpuMs=digits(renderGpu*1000/#frames),frames=#frames}
end

local function run(diagnose)
 local hud=player.PlayerGui:WaitForChild("HordeUI")
 local results={viewport=tostring(camera.ViewportSize),size=world:GetAttribute("MapSize"),
  seed=world:GetAttribute("Seed"),quality=tostring(UserSettings().GameSettings.SavedQualityLevel)}
 task.wait(2)
 results.full=sample()
 results.memory=memory()
 results.scene=scenes()
 if diagnose then
  local shadows=Lighting.GlobalShadows
  Lighting.GlobalShadows=false
  task.wait(1)
  results.noShadows=sample()
  Lighting.GlobalShadows=shadows
  hud.Enabled=false
  task.wait(1)
  results.noHud=sample()
  hud.Enabled=true
  local changed={}
  for _,obj in world:GetDescendants() do
   if obj:IsA("BasePart") then changed[obj]=obj.LocalTransparencyModifier;obj.LocalTransparencyModifier=1
   elseif obj:IsA("BillboardGui") then changed[obj]=obj.Enabled;obj.Enabled=false end
  end
  task.wait(1)
  results.noBoardVisuals=sample()
  for obj,value in pairs(changed) do
   if obj:IsA("BasePart") then obj.LocalTransparencyModifier=value else obj.Enabled=value end
  end
 end
 return results
end

return run
