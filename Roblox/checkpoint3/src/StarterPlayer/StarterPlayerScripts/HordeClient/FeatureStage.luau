local Tween=game:GetService("TweenService")
local storage=game:GetService("ReplicatedStorage")
local C=require(storage.HordeShared.Config)
local Layout=require(script.Parent.FeatureScenes)
local Stage={}

function Stage.mount(parent,scene)
 local view=Instance.new("ViewportFrame")
 view.Name="AnimatedScene"
 view.Size=UDim2.fromScale(1,1)
 view.BackgroundTransparency=1
 view.ImageTransparency=.66
 view.Ambient=scene=="defeat" and Color3.fromHex("9DA7B0") or Color3.fromHex("C4BFAC")
 view.LightColor=scene=="defeat" and Color3.fromHex("CFB8A1") or Color3.fromHex("FFF1C9")
 view.LightDirection=Vector3.new(-1,-1,-.6)
 view.Parent=parent
 local world=Instance.new("WorldModel")
 world.Name="Miniatures"
 world.Parent=view
 for _,row in ipairs(Layout[scene]) do
  local name,x,y,z,scale,yaw=table.unpack(row)
  local original=storage.FrontierStage:FindFirstChild(name) or storage.FrontierPortraits:FindFirstChild(name)
  local mesh=original:Clone()
  mesh.Size*=scale
  if name=="HorseArcher" then mesh.Size*=C.Art.unitShape.archer end
  if name=="River" then mesh.Color=Color3.fromHex("9CBFC0") end
  local ground=name=="Meadow" or name=="Steppe" or name=="HillGround" or name=="River"
  mesh.CFrame=CFrame.new(x,y+(ground and -1 or 1)*mesh.Size.Y*.5,z)*CFrame.Angles(0,math.rad(yaw),0)
  mesh.Anchored=true
  mesh.Parent=world
 end
 local camera=Instance.new("Camera")
 camera.FieldOfView=35
 camera.Parent=view
 view.CurrentCamera=camera
 local sweep
 local function compose()
  if sweep then sweep:Cancel() end
  local aspect=view.AbsoluteSize.X/math.max(view.AbsoluteSize.Y,1)
  local pull=math.clamp(.72/math.max(aspect,.4),1,1.52)
  local target=Vector3.new(.25,-.30,-2.6)
  local start=Vector3.new(11,10,16)*pull
  local finish=Vector3.new(8,11,17)*pull
  camera.CFrame=CFrame.lookAt(target+start,target)
  sweep=Tween:Create(camera,TweenInfo.new(12,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),
   {CFrame=CFrame.lookAt(target+finish,target)})
  sweep:Play()
 end
 view:GetPropertyChangedSignal("AbsoluteSize"):Connect(compose)
 view.Destroying:Connect(function() if sweep then sweep:Cancel() end end)
 compose()
 Tween:Create(view,TweenInfo.new(.33),{ImageTransparency=0}):Play()
 return view
end
return Stage
