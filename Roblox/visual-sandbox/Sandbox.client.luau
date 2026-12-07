local AssetService = game:GetService("AssetService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local V = Vector3.new
local catalog = HttpService:JSONDecode(require(script.MeshCatalog))
local player = Players.LocalPlayer
StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat,false)
local camera = workspace.CurrentCamera
while not camera do
 workspace:GetPropertyChangedSignal("CurrentCamera"):Wait()
 camera = workspace.CurrentCamera
end
camera.CameraType = Enum.CameraType.Scriptable
camera.FieldOfView = 29

Lighting.ClockTime = 14.6
Lighting.GeographicLatitude = 24
Lighting.GlobalShadows = true
Lighting.ShadowSoftness = .46
Lighting.Brightness = 2.0
Lighting.Ambient = Color3.fromHex("909198")
Lighting.OutdoorAmbient = Color3.fromHex("A3AEB7")
Lighting.EnvironmentDiffuseScale = .4
Lighting.EnvironmentSpecularScale = .12

local board = Instance.new("Model")
board.Name = "Eastern frontier diorama"
board.Parent = workspace
local triangleCount = 0
local stage = Instance.new("Part")
stage.Name = "Diorama backdrop"
stage.Size = V(600,.1,600)
stage.Position = V(0,-3.6,0)
stage.Color = Color3.fromHex("44535B")
stage.Anchored, stage.CanCollide, stage.CanTouch, stage.CanQuery = true,false,false,false
stage.CastShadow = false
stage.Material = Enum.Material.SmoothPlastic
stage.Parent = workspace

local function importMesh(name)
 local source = catalog.assets[name]
 local mesh = assert(AssetService:CreateEditableMesh(), "Editable mesh memory limit reached")
 local vertices, positions, colors, normals = {}, {}, {}, {}
 local minimum,maximum=V(math.huge,math.huge,math.huge),V(-math.huge,-math.huge,-math.huge)
 for i, point in ipairs(source.vertices) do
  positions[i] = V(point[1],point[2],point[3])
  minimum=V(math.min(minimum.X,point[1]),math.min(minimum.Y,point[2]),math.min(minimum.Z,point[3]))
  maximum=V(math.max(maximum.X,point[1]),math.max(maximum.Y,point[2]),math.max(maximum.Z,point[3]))
 end
 local center=(minimum+maximum)/2
 for i, position in ipairs(positions) do vertices[i]=mesh:AddVertex(position-center) end
 for _, face in ipairs(source.faces) do
  local a,b,c,key = table.unpack(face)
  local cross = (positions[b]-positions[a]):Cross(positions[c]-positions[a])
  if cross.Magnitude > .000001 then
   local id = mesh:AddTriangle(vertices[a],vertices[b],vertices[c])
   local direction=cross.Unit
   local normalKey=string.format("%.3f,%.3f,%.3f",direction.X,direction.Y,direction.Z)
   if not normals[normalKey] then normals[normalKey]=mesh:AddNormal(direction) end
   local normal=normals[normalKey]
   mesh:SetFaceNormals(id,{normal,normal,normal})
   if not colors[key] then colors[key] = mesh:AddColor(Color3.fromHex(catalog.palette[key]),1) end
   local color = colors[key]
   mesh:SetFaceColors(id,{color,color,color})
  end
 end
 local part = AssetService:CreateMeshPartAsync(Content.fromObject(mesh),{
  CollisionFidelity=Enum.CollisionFidelity.Box,
  RenderFidelity=Enum.RenderFidelity.Precise,
 })
 part.Name = name
 part.Anchored = true
 part.CanCollide = false
 part.CanTouch = false
 part.CanQuery = false
 part.Color = Color3.new(1,1,1)
 part.Material = Enum.Material.SmoothPlastic
 part.CFrame=CFrame.new(center)
 return part
end

local views = {
 {name="Frontier",eye=V(49,61,62),target=V(1,.4,0)},
 {name="Sarai",eye=V(15,30,36),target=V(-9,.8,0)},
 {name="River crossing",eye=V(-18,33,24),target=V(3,1,0)},
}
local viewTween
local function setView(index,animate)
 local view = views[index]
 local aspect = camera.ViewportSize.X/math.max(camera.ViewportSize.Y,1)
 local framing = math.max(1,1.5/math.max(aspect,.5))
 local pose = CFrame.lookAt(view.target+(view.eye-view.target)*framing,view.target)
 if viewTween then viewTween:Cancel() end
 if animate then
  viewTween = TweenService:Create(camera,TweenInfo.new(.42,Enum.EasingStyle.Sine),{CFrame=pose,Focus=CFrame.new(view.target)})
  viewTween:Play()
 else
  camera.CFrame=pose
  camera.Focus=CFrame.new(view.target)
 end
 board:SetAttribute("CameraView",view.name)
end

local gui = Instance.new("ScreenGui")
gui.Name = "Diorama"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local function panel(class,name,position,size)
 local obj=Instance.new(class)
 obj.Name=name;obj.Position=position;obj.Size=size
 obj.BackgroundColor3=Color3.fromHex("273348")
 obj.BackgroundTransparency=.12;obj.BorderSizePixel=0
 obj.TextColor3=Color3.fromHex("EEE1C4")
 obj.Font=Enum.Font.GothamMedium;obj.TextSize=14
 local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,7);corner.Parent=obj
 obj.Parent=gui
 return obj
end
local title=panel("TextLabel","Title",UDim2.fromOffset(16,12),UDim2.fromOffset(252,35))
title.Text="HORDE  /  THE EASTERN FRONTIER"
local status=panel("TextLabel","ImportStatus",UDim2.fromOffset(16,55),UDim2.fromOffset(252,30))
status.Text="Preparing the diorama…"
local currentView=1
local function selectView(index,animate)
 currentView=index
 setView(index,animate)
end
for i,view in ipairs(views) do
 local button=panel("TextButton","View"..i,UDim2.new(.5,(i-2)*111-53,1,-44),UDim2.fromOffset(106,32))
 button.Text=view.name
 button.Activated:Connect(function() selectView(i,true) end)
end
local keys={[Enum.KeyCode.One]=1,[Enum.KeyCode.Two]=2,[Enum.KeyCode.Three]=3}
UserInputService.InputBegan:Connect(function(input,processed)
 if not processed and keys[input.KeyCode] then selectView(keys[input.KeyCode],true) end
end)
camera:GetPropertyChangedSignal("ViewportSize"):Connect(function() setView(currentView,false) end)
selectView(1,false)

local started=os.clock()
for name,source in pairs(catalog.assets) do
 local part=importMesh(name)
 part.Parent=board
 triangleCount+=#source.faces
end
board:SetAttribute("Triangles",triangleCount)
board:SetAttribute("MeshParts",#board:GetChildren())
board:SetAttribute("AuthoredInstances",catalog.instances)
board:SetAttribute("ImportSeconds",os.clock()-started)
status:Destroy()

local elapsed,frames=0,0
local sample
sample=RunService.RenderStepped:Connect(function(dt)
 elapsed+=dt
 frames+=1
 if elapsed>=5 then
  board:SetAttribute("SampleFPS",math.floor(frames/elapsed+.5))
  sample:Disconnect()
 end
end)
