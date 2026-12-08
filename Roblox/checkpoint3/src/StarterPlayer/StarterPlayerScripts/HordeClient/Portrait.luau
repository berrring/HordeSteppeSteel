local S=require(script.Parent.UISkin)
local C=require(game.ReplicatedStorage.HordeShared.Config)
local Portrait={}
local assets=game.ReplicatedStorage:FindFirstChild("FrontierPortraits")

function Portrait.show(parent,name,asset,size,position,mark,showcase)
 local view=Instance.new("ViewportFrame")
 view.Name=name
 view.Size=size
 view.Position=position
 view.BackgroundColor3=Color3.fromHex("38443A")
 view.BackgroundTransparency=showcase and 1 or 0
 view.BorderSizePixel=0
 view.Ambient=Color3.fromHex("BCB4A2")
 view.LightColor=Color3.fromHex("FFF0D6")
 view.LightDirection=Vector3.new(-1,-2,-1)
 view.Parent=parent
 if not showcase then S.round(view,7) end
 local source=assets and assets:FindFirstChild(asset or "")
 if not source then
  local glyph=S.label(view,"Symbol",mark or "◆",UDim2.fromScale(1,1),nil,{size=26,color=S.Gold})
  glyph.TextXAlignment=Enum.TextXAlignment.Center
  return view
 end
 local model=source:Clone()
 model.Anchored=true
 for _,profile in pairs(C.Civilizations) do
  local shape
  for kind,key in pairs(profile.units) do
   if key==asset then shape=C.Art.unitShape[kind];break end
  end
  if shape then model.Size*=shape;break end
 end
 model.CFrame=CFrame.Angles(0,math.rad(22),0)
 model.Parent=view
 local camera=Instance.new("Camera")
 camera.FieldOfView=32
 camera.Parent=view
 view.CurrentCamera=camera
 local function fit()
  local ratio=view.AbsoluteSize.X/math.max(1,view.AbsoluteSize.Y)
  local radius=model.Size.Magnitude*.5
  local distance=radius/(math.tan(math.rad(camera.FieldOfView*.5))*math.max(.42,math.min(1,ratio)))
  camera.CFrame=CFrame.lookAt(Vector3.new(1,.42,-.64).Unit*distance,Vector3.zero)
 end
 view:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
 fit()
 return view
end
return Portrait
