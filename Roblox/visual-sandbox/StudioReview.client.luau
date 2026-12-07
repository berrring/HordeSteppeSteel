local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local Input = game:GetService("UserInputService")

local V = Vector3.new
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local scene = workspace:WaitForChild("Eastern Frontier")
StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, false)
camera.CameraType = Enum.CameraType.Scriptable
camera.FieldOfView = 30

Lighting.ClockTime = 14.1
Lighting.GeographicLatitude = 29
Lighting.GlobalShadows = true
Lighting.ShadowSoftness = .53
Lighting.Brightness = 2.7
Lighting.ExposureCompensation = .44
Lighting.Ambient = Color3.fromHex("B5B8BD")
Lighting.OutdoorAmbient = Color3.fromHex("B9BDC6")
Lighting.ColorShift_Top = Color3.fromHex("18100A")
Lighting.EnvironmentDiffuseScale = .35
Lighting.EnvironmentSpecularScale = .17

local floor = Instance.new("Part")
floor.Name = "Slate display surface"
floor.Size = V(600,.1,600)
floor.Position = V(0,-1.67,0)
floor.Color = Color3.fromHex("35434D")
floor.Anchored = true
floor.CanCollide = false
floor.CanQuery = false
floor.CanTouch = false
floor.CastShadow = false
floor.Material = Enum.Material.SmoothPlastic
floor.TopSurface = Enum.SurfaceType.Smooth
floor.BottomSurface = Enum.SurfaceType.Smooth
floor.Parent = workspace

local gui = Instance.new("ScreenGui")
gui.Name = "FrontierReview"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local function panel(class,name,position,size)
 local obj = Instance.new(class)
 obj.Name = name
 obj.Position = position
 obj.Size = size
 obj.BackgroundColor3 = Color3.fromHex("24333E")
 obj.BackgroundTransparency = .09
 obj.BorderSizePixel = 0
 obj.TextColor3 = Color3.fromHex("F3E7CB")
 obj.Font = Enum.Font.GothamMedium
 obj.TextSize = 14
 local corner = Instance.new("UICorner")
 corner.CornerRadius = UDim.new(0,7)
 corner.Parent = obj
 obj.Parent = gui
 return obj
end

local title = panel("TextLabel","Title",UDim2.fromOffset(16,12),UDim2.fromOffset(252,35))
title.Text = "HORDE  /  THE EASTERN FRONTIER"
local selectedLabel = panel("TextLabel","Selection",UDim2.new(1,-252,0,12),UDim2.fromOffset(236,35))
selectedLabel.Visible = false

local views = {
 {name="Frontier",eye=V(44,53,55),target=V(1,.4,0)},
 {name="Sarai",eye=V(13,27,33),target=V(-9,.8,0)},
 {name="River crossing",eye=V(-21,32,26),target=V(3,1,0)},
}
local currentView = 1
local cameraTween
local function setView(index,animate)
 currentView = index
 local view = views[index]
 local aspect = camera.ViewportSize.X/math.max(camera.ViewportSize.Y,1)
 local framing = math.max(1,1.5/math.max(aspect,.5))
 local pose = CFrame.lookAt(view.target+(view.eye-view.target)*framing,view.target)
 if cameraTween then cameraTween:Cancel() end
 if animate then
  cameraTween = TweenService:Create(camera,TweenInfo.new(.42,Enum.EasingStyle.Sine),{CFrame=pose})
  cameraTween:Play()
 else
  camera.CFrame = pose
 end
 camera.Focus = CFrame.new(view.target)
end
for i,view in ipairs(views) do
 local button = panel("TextButton","View"..i,UDim2.new(.5,(i-2)*110-52,1,-44),UDim2.fromOffset(104,32))
 button.Text = view.name
 button.Activated:Connect(function() setView(i,true) end)
end
local keys = {[Enum.KeyCode.One]=1,[Enum.KeyCode.Two]=2,[Enum.KeyCode.Three]=3}

local selected = Instance.new("Highlight")
selected.Name = "Review selection"
selected.DepthMode = Enum.HighlightDepthMode.Occluded
selected.FillTransparency = .87
selected.FillColor = Color3.fromHex("EDC570")
selected.OutlineColor = Color3.fromHex("FFF0AE")
selected.Enabled = false
selected.Parent = scene

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Include
rayParams.FilterDescendantsInstances = {scene}
local animation
local animatedModel, rest, driver, motionConnection
local function releaseMotion()
 if animation then animation:Cancel() end
 if motionConnection then motionConnection:Disconnect() end
 if driver then driver:Destroy() end
 if animatedModel then animatedModel:PivotTo(rest) end
end
local function pick(screen)
 local ray = camera:ViewportPointToRay(screen.X,screen.Y)
 local hit = workspace:Raycast(ray.Origin,ray.Direction*500,rayParams)
 local model = hit and hit.Instance:FindFirstAncestorOfClass("Model")
 local isUnit = model and model.Name:match("^Unit_")
 local label = model and model.Name:match("^%a+_(.*)_%d+")
 selected.Enabled = label ~= nil
 selected.Adornee = label and model or nil
 selectedLabel.Visible = label ~= nil
 if not label then return end
 selectedLabel.Text = (label:gsub("_"," "))
 if isUnit then
  releaseMotion()
  animatedModel, rest = model,model:GetPivot()
  driver = Instance.new("CFrameValue")
  driver.Value = rest
  motionConnection = driver.Changed:Connect(function(pose) model:PivotTo(pose) end)
  animation = TweenService:Create(driver,TweenInfo.new(.23,Enum.EasingStyle.Sine,Enum.EasingDirection.Out,0,true),
   {Value=rest+V(0,.36,0)})
  animation:Play()
 end
end
Input.InputBegan:Connect(function(input,processed)
 if processed then return end
 if keys[input.KeyCode] then setView(keys[input.KeyCode],true)
 elseif input.UserInputType==Enum.UserInputType.MouseButton1 then pick(Input:GetMouseLocation()) end
end)
Input.TouchTap:Connect(function(points,processed)
 if not processed and points[1] then pick(points[1]) end
end)
camera:GetPropertyChangedSignal("ViewportSize"):Connect(function() setView(currentView,false) end)
setView(1,false)

-- Capture-free benchmark, started explicitly with B in a normal Studio Play run.
local benchmarking = false
Input.InputBegan:Connect(function(input,processed)
 if processed or input.KeyCode~=Enum.KeyCode.B or benchmarking then return end
 benchmarking = true
 task.spawn(function()
  local results = {}
  for index,view in ipairs(views) do
   setView(index,false)
   task.wait(1.5)
   local times,elapsed = {},0
   repeat
    local dt = RunService.RenderStepped:Wait()
    elapsed += dt
    table.insert(times,dt*1000)
   until elapsed>=4
   table.sort(times)
   results[index] = string.format("%s %.1f fps, p95 %.1f ms",view.name,#times/elapsed,
    times[math.ceil(#times*.95)])
  end
  print("HORDE_FRONTIER_BENCH | "..table.concat(results," | ").." | "..tostring(camera.ViewportSize))
  benchmarking = false
  setView(1,false)
 end)
end)
