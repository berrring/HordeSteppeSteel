local UIS=game:GetService("UserInputService")
local Run=game:GetService("RunService")
local C=require(game.ReplicatedStorage.HordeShared.Config)
local B=require(game.ReplicatedStorage.HordeShared.Board)
local Camera={}
local target=C.FieldOrigin
local focus=target
local zoom=82
local smoothed=zoom
local yaw=math.rad(29)
local smoothYaw=yaw
local minX,maxX,minZ,maxZ=target.X-10,target.X+110,target.Z-10,target.Z+105
local mapSpan=90
local mapCenter=target
local paused=true
local dockHeight=0
local dockOffset=0
local drag=false
local touches={}
local encounterOffset=Vector3.zero
local encounterUntil=0
local encounterCenter
local function releaseEncounter() encounterUntil=0 end
local function pan(dx,dy)
 releaseEncounter()
 local right=Vector3.new(math.cos(smoothYaw),0,-math.sin(smoothYaw))
 local back=Vector3.new(math.sin(smoothYaw),0,math.cos(smoothYaw))
 target-=right*dx*(zoom/670)
 target+=back*dy*(zoom/670)
end
function Camera.configure(n,first)
 releaseEncounter();encounterOffset=Vector3.zero
 local a,b=B.position(0,0),B.position(n-1,n-1)
 mapSpan=math.max(b.X-a.X,b.Z-a.Z)+C.HexRadius*2
 minX=a.X+3;maxX=b.X-3;minZ=a.Z+3;maxZ=b.Z-3
 mapCenter=(a+b)/2
 target=first and first:Lerp(mapCenter,.11) or mapCenter
 focus=target
 zoom=first and 62 or mapSpan*1.20
 smoothed=zoom
end
local function limitZoom(value,cam)
 local viewport=cam.ViewportSize
 local aspect=viewport.X/math.max(viewport.Y,1)
 local limit=mapSpan*(aspect<.9 and 1.72 or 1.30)
 return math.clamp(value,34,limit)
end
function Camera.focus(p) releaseEncounter();target=Vector3.new(p.X,C.FieldOrigin.Y,p.Z) end
function Camera.pause(v) paused=v;drag=false;table.clear(touches);releaseEncounter() end
function Camera.encounter(origin,destination,duration)
 if paused or drag or next(touches) or duration<=0 then return end
 local camera=workspace.CurrentCamera
 local _,fromVisible=camera:WorldToViewportPoint(origin)
 local _,toVisible=camera:WorldToViewportPoint(destination)
 if not (fromVisible or toVisible) then return end
 encounterCenter=(origin+destination)*.5
 encounterUntil=os.clock()+duration
end
function Camera.setDockHeight(height) dockHeight=height end
function Camera.start()
 local cam=workspace.CurrentCamera
 cam.CameraType=Enum.CameraType.Scriptable
 cam.FieldOfView=48
 UIS.InputBegan:Connect(function(input,gp)
  if gp or paused or UIS:GetFocusedTextBox() then return end
  if input.UserInputType==Enum.UserInputType.MouseButton2 then drag=true;releaseEncounter() end
  if input.KeyCode==Enum.KeyCode.Q then yaw-=math.pi/6;releaseEncounter() end
  if input.KeyCode==Enum.KeyCode.E then yaw+=math.pi/6;releaseEncounter() end
 end)
 UIS.InputEnded:Connect(function(input)
  if input.UserInputType==Enum.UserInputType.MouseButton2 then drag=false end
 end)
 UIS.InputChanged:Connect(function(input,gp)
  if paused then return end
  if input.UserInputType==Enum.UserInputType.MouseWheel and not gp then
   zoom=limitZoom(zoom-input.Position.Z*8,cam);releaseEncounter()
  end
  if drag and input.UserInputType==Enum.UserInputType.MouseMovement then
   pan(input.Delta.X,input.Delta.Y)
  end
 end)
 UIS.TouchStarted:Connect(function(input,processed)
  if not processed and not paused then touches[input]=input.Position;releaseEncounter() end
 end)
 UIS.TouchMoved:Connect(function(input)
  local last=touches[input]
  if not last or paused then return end
  local current=input.Position
  touches[input]=current
  for other,position in pairs(touches) do
   if other~=input then
    zoom=limitZoom(zoom+((last-position).Magnitude-(current-position).Magnitude)*.16,cam)
    return
   end
  end
  local delta=current-last
  pan(delta.X,delta.Y)
 end)
 UIS.TouchEnded:Connect(function(input) touches[input]=nil end)
 Run:BindToRenderStep("HordeStrategyCamera",Enum.RenderPriority.Camera.Value+1,function(dt)
  debug.profilebegin("Horde/Strategy camera")
  local right=Vector3.new(math.cos(smoothYaw),0,-math.sin(smoothYaw))
  local forward=Vector3.new(-math.sin(smoothYaw),0,-math.cos(smoothYaw))
  if not paused and not UIS:GetFocusedTextBox() then
   local x=(UIS:IsKeyDown(Enum.KeyCode.D) and 1 or 0)-(UIS:IsKeyDown(Enum.KeyCode.A) and not UIS:IsKeyDown(Enum.KeyCode.LeftControl) and 1 or 0)
   local z=(UIS:IsKeyDown(Enum.KeyCode.W) and 1 or 0)-(UIS:IsKeyDown(Enum.KeyCode.S) and 1 or 0)
   if x~=0 or z~=0 then releaseEncounter() end
   target+=(right*x+forward*z)*(22+smoothed*.21)*dt
  end
  zoom=limitZoom(zoom,cam)
  local overview=math.clamp((zoom/mapSpan-.84)*1.36,0,.72)
  local xInset=(maxX-minX)*overview*.5
  local zInset=(maxZ-minZ)*overview*.5
  target=Vector3.new(math.clamp(target.X,minX+xInset,maxX-xInset),C.FieldOrigin.Y,
   math.clamp(target.Z,minZ+zInset,maxZ-zInset))
  local alpha=1-math.exp(-dt*10)
  focus=focus:Lerp(target,alpha);smoothed+=(zoom-smoothed)*alpha;smoothYaw+=(yaw-smoothYaw)*alpha
  if (focus-target).Magnitude<.001 then focus=target end
  if math.abs(zoom-smoothed)<.001 then smoothed=zoom end
  if math.abs(yaw-smoothYaw)<.0001 then smoothYaw=yaw end
  local eye=Vector3.new(math.sin(smoothYaw)*.68,.735,math.cos(smoothYaw)*.68)*smoothed
  local viewport=cam.ViewportSize
  local halfHeight=eye.Magnitude*math.tan(math.rad(cam.FieldOfView/2))
  local topAllowance=viewport.Y<430 and 86 or 42
  local offset=math.clamp((dockHeight+24-topAllowance)/math.max(1,viewport.Y),0,.36)
  dockOffset+=(offset-dockOffset)*alpha
  if math.abs(dockOffset-offset)<.001 then dockOffset=offset end
  local bias=Vector3.zero
  if encounterUntil>os.clock() then
   bias=(encounterCenter-focus)*Vector3.new(.23,0,.23)
   if bias.Magnitude>5 then bias=bias.Unit*5 end
  end
  encounterOffset=encounterOffset:Lerp(bias,alpha)
  if (encounterOffset-bias).Magnitude<.001 then encounterOffset=bias end
  local center=focus-forward*(halfHeight*dockOffset/.735)+encounterOffset
  local pose,lookAt=CFrame.lookAt(center+eye,center),CFrame.new(focus)
  if cam.CFrame~=pose then cam.CFrame=pose end
  if cam.Focus~=lookAt then cam.Focus=lookAt end
  debug.profileend()
 end)
end
return Camera
