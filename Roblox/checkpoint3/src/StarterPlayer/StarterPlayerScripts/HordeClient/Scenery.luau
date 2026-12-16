-- Small decoration is client-only. Terrain and gameplay anchors stay in the
-- replicated scene. Hide details only near the edge of the view or at distance.
local Run=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local templates=game.ReplicatedStorage:WaitForChild("FrontierDetails")
local Scenery={}
local V=Vector3.new
local near,far=53,69
local updateInterval=.18
local warmGrass={Color3.fromHex("DAD3A0"),Color3.fromHex("B8C093"),Color3.fromHex("E5D7B0")}

function Scenery.start()
 local world,folder,tiles,added,removed
 local records={}
 local pools={}
 local elapsed=0
 local oldView,oldFocus,oldViewport
 local dirty=true

 local function recycle(record)
  if not record.part then return end
  record.part.Parent=nil
  local pool=pools[record.name]
  if not pool then pool={};pools[record.name]=pool end
  table.insert(pool,record.part)
  record.part=nil
 end

 local function add(tile)
  local q,r=tile.Name:match("^(%d+):(%d+)$")
  if not q or tile:GetAttribute("HasSettlement") then return end
  local index=bit32.bxor(tonumber(q)*73856093,tonumber(r)*19349663,world:GetAttribute("Seed"))%101
  local terrain=tile:GetAttribute("Terrain")
  local base=tile.Position+V(0,tile.Size.Y/2,0)
  local entries={}
  local function entry(name,offset,yaw,scale,tint)
   table.insert(entries,{name=name,position=base+offset,yaw=yaw,scale=scale,tint=tint})
  end
  local side=index%2==0 and -1 or 1
  local hue=warmGrass[index%#warmGrass+1]
  if terrain=="Water" or terrain=="Bridge" or terrain=="Ford" then
   if terrain=="Water" then entry("Glints",V(0,.021,0),index%5*.27,.78+(index%7)*.033,Color3.fromHex("D0E6E3")) end
   if terrain~="Water" or index%4==0 then
    entry("Reeds",V(side*2.85,.025,1.37),index*.24,.72+(index%5)*.042,hue)
   end
  elseif terrain=="Steppe" or terrain=="Plains" then
   entry("Grass",V(side*(1.74+(index%4)*.24),0,-1.18+(index%7)*.32),index*.73,.65+(index%7)*.075,hue)
   if index%7==0 then
    entry("Hills",V(-side*2.02,.012,1.75),index*.28,.33,Color3.fromHex("D0BEA1"))
   end
  elseif terrain=="Forest" and index%3~=0 then
   entry("Grass",V(side*2.29,0,1.20),index*.45,.67,hue)
  elseif terrain=="Hills" and index%3==0 then
   entry("Hills",V(side*2.2,.012,1.28),index*.35,.37,Color3.fromHex("D4BE9E"))
  end
  if #entries>0 then records[tile]=entries;dirty=true end
 end

 local function track(current,currentTiles)
  if added then added:Disconnect();removed:Disconnect() end
  for _,entries in pairs(records) do for _,record in ipairs(entries) do recycle(record) end end
  table.clear(records)
  if folder then folder:Destroy() end
  world,tiles=current,currentTiles
  dirty=true
  if not tiles then return end
  folder=Instance.new("Folder")
  folder.Name="Nearby terrain details"
  folder.Parent=workspace
  for _,tile in ipairs(tiles:GetChildren()) do add(tile) end
  added=tiles.ChildAdded:Connect(add)
  removed=tiles.ChildRemoved:Connect(function(tile)
   for _,record in ipairs(records[tile] or {}) do recycle(record) end
   records[tile]=nil
  end)
 end

 local function spawn(record)
  local pool=pools[record.name]
  local template=templates[record.name]
  local part=pool and table.remove(pool) or template:Clone()
  part.Size=template.Size*record.scale
  part.Color=record.tint
  part.CFrame=CFrame.new(record.position+V(0,part.Size.Y/2,0))*CFrame.Angles(0,record.yaw,0)
  part.Anchored=true
  part.CanCollide=false;part.CanTouch=false;part.CanQuery=false;part.CastShadow=false
  part.Parent=folder
  record.part=part
 end

 Run.Heartbeat:Connect(function(dt)
  elapsed+=dt
  if elapsed<updateInterval then return end
  elapsed=0
  local current=workspace:FindFirstChild("HordeWorld")
  local currentTiles=current and current:FindFirstChild("Tiles")
  if current~=world or currentTiles~=tiles then track(current,currentTiles) end
  local camera=workspace.CurrentCamera
  if not camera or not tiles then return end
  local view,focus,viewport=camera.CFrame,camera.Focus.Position,camera.ViewportSize
  if not dirty and oldView and (view.Position-oldView.Position).Magnitude<1
    and view.LookVector:Dot(oldView.LookVector)>.9995 and (focus-oldFocus).Magnitude<1
    and oldViewport==viewport then return end
  oldView,oldFocus,oldViewport=view,focus,viewport
  dirty=false
  debug.profilebegin("Horde/Scenery visibility")
  local candidates={}
  for _,entries in pairs(records) do
   for _,record in ipairs(entries) do
    local radius=record.part and far or near
    local delta=record.position-focus
    local point=camera:WorldToViewportPoint(record.position)
    local margin=record.part and 90 or 52
    local visible=delta:Dot(delta)<radius*radius and point.Z>0
     and point.X>=-margin and point.X<=viewport.X+margin
     and point.Y>=-margin and point.Y<=viewport.Y+margin
    if visible then
     record.distance=delta:Dot(delta)-(record.part and 16 or 0)
     table.insert(candidates,record)
    elseif record.part then recycle(record) end
   end
  end
  table.sort(candidates,function(a,b) return a.distance<b.distance end)
  local eyeDistance=(view.Position-focus).Magnitude
  local budget=(UIS.TouchEnabled and not UIS.KeyboardEnabled) and 29 or eyeDistance>94 and 36 or 48
  for i,record in ipairs(candidates) do
   if i<=budget then
    if not record.part then spawn(record) end
   else recycle(record) end
  end
  debug.profileend()
 end)
end

return Scenery
