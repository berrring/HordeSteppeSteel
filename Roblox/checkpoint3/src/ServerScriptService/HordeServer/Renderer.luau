local C = require(game.ReplicatedStorage.HordeShared.Config)
local B = require(game.ReplicatedStorage.HordeShared.Board)
local Art = require(script.Parent.CampaignArt)
local Tween = game:GetService("TweenService")
local R = {}
R.__index = R
local V = Vector3.new
local P = C.Palette
local GOLD = Color3.fromHex("DFC070")
local CITY = V(-1.65,0,-.35)
local GARRISON = V(2.0,0,1.08)
local TILE_SCALE = C.HexRadius/4.48
local unitCode = {archer="HA",light="LC",heavy="HC",spear="SP",infantry="INF"}
local unitAngle = {archer=.39,light=-.25,heavy=-.42,spear=.52,infantry=-.14}
local THREAT = Color3.fromHex("FFA88D")
local WATERCOLOR=Color3.fromHex("96C7CB")
local DIRT={Color3.fromHex("E7EDCF"),Color3.fromHex("F3EBD8"),Color3.fromHex("FBF4D8"),Color3.fromHex("E5EAD2")}

local function folder(parent,name)
 local f = Instance.new("Folder")
 f.Name = name
 f.Parent = parent
 return f
end

local function part(parent,name,size,pose,color)
 local p = Instance.new("Part")
 p.Name = name
 p.Size = size
 p.CFrame = pose
 p.Color = color
 p.Material = Enum.Material.SmoothPlastic
 p.TopSurface = Enum.SurfaceType.Smooth
 p.BottomSurface = Enum.SurfaceType.Smooth
 p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery = true,false,false,false
 p.CastShadow = false
 p.Parent = parent
 return p
end

local function bounds(model,id,mesh)
 local p = part(model,"Selection bounds",mesh.Size,mesh.CFrame,P.ink)
 p.Transparency = 1
 p.CanQuery = true
 p:SetAttribute("TileId",id)
 return p
end

local function nameplate(anchor,name,text,color,size,offset,distance)
 local gui = Instance.new("BillboardGui")
 gui.Name = name
 gui.Size = size
 gui.StudsOffsetWorldSpace = offset
 gui.AlwaysOnTop = true
 gui.MaxDistance = distance
 gui.Parent = anchor
 local label = Instance.new("TextLabel")
 label.Name = "Text"
 label.BackgroundColor3 = Color3.fromHex("26333A")
 label.BackgroundTransparency = .14
 label.Size = UDim2.fromScale(1,1)
 label.Font = Enum.Font.GothamBold
 label.TextSize = 12
 label.Text = text
 label.TextColor3 = color
 label.Parent = gui
 local round = Instance.new("UICorner")
 round.CornerRadius = UDim.new(0,5)
 round.Parent = label
 return gui
end

local axes = {{1,0},{.5,math.sqrt(3)/2},{-.5,math.sqrt(3)/2},{-1,0},{-.5,-math.sqrt(3)/2},{.5,-math.sqrt(3)/2}}
function R.new()
 return setmetatable({},R)
end

function R:surface(tile)
 return B.position(tile.q,tile.r)+V(0,C.Terrain[tile.terrain].height,0)
end

function R:reset(s)
 local boardKey=table.concat({s.size,s.seed,s.playerFaction,s.opponentFaction},":")
 if self.world and self.boardKey==boardKey then
  self.unitRoot:ClearAllChildren()
  self.cityRoot:ClearAllChildren()
  self.borderRoot:ClearAllChildren()
  self.units,self.cities,self.bands,self.motion,self.stamp,self.owners={},{},{},{},{},{}
  return
 end
 if self.world then self.world:Destroy() end
 self.boardKey=boardKey
 self.tiles,self.units,self.cities,self.bands,self.motion,self.stamp,self.owners = {},{},{},{},{},{},{}
 local world = Instance.new("Model")
 world.Name = "HordeWorld"
 world:SetAttribute("MapSize",s.size)
 world:SetAttribute("Seed",s.seed)
 self.world = world
 self.tileRoot = folder(world,"Tiles")
 self.unitRoot = folder(world,"Armies")
 self.cityRoot = folder(world,"Settlements")
 self.borderRoot = folder(world,"Borders")
 local details = folder(world,"Terrain")
 local first,last = B.position(0,0),B.position(s.size-1,s.size-1)
 local middle = (first+last)/2
 part(world,"Atlas backdrop",V(430,.15,430),CFrame.new(middle-V(0,2.15,0)),Color3.fromHex("3C5558"))
 for _,id in ipairs(s.order) do
  local tile = s.tiles[id]
  local terrain = tile.terrain
  local point = self:surface(tile)
  local mesh = Art.mesh(C.Art.terrain[terrain], CFrame.new(point), TILE_SCALE)
  mesh.Position = point-V(0,mesh.Size.Y/2,0)
  mesh.Name = id
  mesh.CastShadow = false
  mesh.CanQuery = true
  mesh:SetAttribute("TileId",id)
  mesh:SetAttribute("Terrain",terrain)
  mesh:SetAttribute("HasSettlement",tile.city~=nil)
  mesh.Parent = self.tileRoot
  self.tiles[id] = mesh
  local index = (tile.q*113+tile.r*73+s.seed)%9
  if terrain=="Water" or terrain=="Bridge" or terrain=="Ford" then
   mesh.Color=WATERCOLOR
  elseif terrain=="Steppe" or terrain=="Plains" or terrain=="Hills" then
   mesh.Color=DIRT[index%#DIRT+1]
  end
  local variants = C.Art.props[terrain]
  if terrain=="Bridge" or terrain=="Ford" then
   local crossing = Art.mesh(variants[1],CFrame.new(point+V(0,.03,0)),terrain=="Bridge" and 1.33 or 1.05)
   crossing.Parent = details
   nameplate(crossing,"Crossing",terrain=="Bridge" and "BRIDGE · 1" or "FORD · 2",P.snow,
    UDim2.fromOffset(79,18),V(0,1.15,-1.45),82)
  elseif not tile.city and variants and terrain~="Water" then
   local size = terrain=="Forest" and (.89+index*.024) or .80
   local shift = terrain=="Mountains" and V(0,0,0) or V(-1.65,0,-1.65)
   local prop = Art.mesh(variants[index%#variants+1],CFrame.new(point+shift)*CFrame.Angles(0,index*.67,0),size)
   prop.CastShadow = terrain~="Hills"
   prop.Parent = details
  end
 end
 world.Parent=workspace
end

function R:unitPose(s,u,tileId)
 local t=s.tiles[tileId]
 local offset=t.city and GARRISON or V(0,0,0)
 local direction=(u.faction==s.playerFaction and -math.pi*.40 or math.pi*.43)+(unitAngle[u.kind] or 0)
 return CFrame.new(self:surface(t)+offset+V(0,.07,0))*CFrame.Angles(0,direction,0)
end

function R:animate(model,key,home,path,action,intro,speed)
 local version = (self.motion[key] or 0)+1
 self.motion[key] = version
 if speed==0 then model:PivotTo(home);return end
 local motion = self.motion
 task.spawn(function()
  local function tween(target,duration)
   if motion[key]~=version or not model.Parent then return false end
   local driver=Instance.new("CFrameValue")
   driver.Value=model:GetPivot()
   local connection=driver.Changed:Connect(function(pose)
    if motion[key]==version and model.Parent then model:PivotTo(pose) end
   end)
   local easing=#path>1 and Enum.EasingStyle.Linear or Enum.EasingStyle.Quad
   local animation=Tween:Create(driver,TweenInfo.new(duration*speed,easing,Enum.EasingDirection.Out),{Value=target})
   animation:Play();animation.Completed:Wait();connection:Disconnect();driver:Destroy()
   return motion[key]==version and model.Parent~=nil
  end
  if intro then
   model:PivotTo(home+V(0,.9,0))
   if not tween(home,.28) then return end
  end
  local pace=#path>0 and math.min(.13,.44/#path) or .13
  for _,pose in ipairs(path) do
   if not tween(pose,pace) then return end
  end
  if not action then return end
  if action.strike then
   local direction=(action.point-home.Position)*V(1,0,1)
   if direction.Magnitude<.01 then return end
   local facing=CFrame.lookAt(home.Position,home.Position+direction)
   if not tween(facing-direction.Unit*.42,.11) then return end
   local force=action.ranged and .32 or 1.62
   local finish=facing+direction.Unit*force+V(0,action.ranged and .12 or .32,0)
   if tween(finish,action.ranged and .11 or .14) then tween(home,.24) end
   return
  end
  task.wait(action.windup*speed)
  if motion[key]~=version or not model.Parent then return end
  local pivot=model:GetPivot()
  local away=(pivot.Position-action.point)*V(1,0,1)
  if away.Magnitude>.01 then away=away.Unit*.66 end
  if action.defeated then
   local mesh=model:FindFirstChildWhichIsA("MeshPart")
   if mesh then Tween:Create(mesh,TweenInfo.new(.33*speed),{Transparency=1}):Play() end
   tween((pivot+away+V(0,-.38,0))*CFrame.Angles(0,0,math.rad(32)),.34)
   if model.Parent then model:Destroy() end
   return
  end
  if tween((pivot+away+V(0,.16,0))*CFrame.Angles(math.rad(-12),0,0),.11) then
   tween(home,action.retreated and .27 or .16)
  end
 end)
end

function R:ownerOverlay(s,t)
 local owner=t.owner
 local p=self:surface(t)
 local draw={}
 local pattern=owner
 if owner~="neutral" then
  local adjacent=B.neighbors(s,t)
  for i,axis in ipairs(axes) do
   local axisV=V(axis[1],0,axis[2])
   local neighborOwner
   for _,n in ipairs(adjacent) do
    if (B.position(n.q,n.r)-B.position(t.q,t.r)).Unit:Dot(axisV)>.998 then neighborOwner=n.owner;break end
   end
   if neighborOwner~=owner then draw[i]=axisV;pattern..=tostring(i) end
  end
 end
 if pattern==self.stamp[t.id] then return end
 self.stamp[t.id]=pattern
 if self.bands[t.id] then self.bands[t.id]:Destroy();self.bands[t.id]=nil end
 if owner=="neutral" then return end
 local f=folder(self.borderRoot,t.id)
 self.bands[t.id]=f
 for _,v in pairs(draw) do
  local mid=p+v*C.HexRadius*.79+V(0,.047,0)
  local color=C.Factions[owner].color:Lerp(Color3.fromHex("BF9B5C"),.18)
  part(f,"Territory edge",V(C.HexRadius*.92,.063,.115),CFrame.lookAt(mid,mid+v),color)
 end
end

local function factionColor(key)
 return key=="neutral" and P.snow or C.Factions[key].color
end

function R:drawCity(c,t)
 local ground=self:surface(t)
 local profile=C.Civilizations[c.owner]
 local asset=profile and (c.capital and profile.capitalArt or profile.city) or "Hamlet"
 local rise=c.capital and .27 or .13
 local yaw=c.owner=="rus" and math.rad(-13) or math.pi*.12
 local pose=CFrame.new(ground+CITY+V(0,rise,0))*CFrame.Angles(0,yaw,0)
 local scale=c.capital and 1.28 or c.owner=="neutral" and .62 or .80
 local model,main=Art.group(asset,pose,scale)
 model.Name=c.id
 main.Name="Landmark"
 model:SetAttribute("TileId",c.tile)
 model:SetAttribute("Owner",c.owner)
 bounds(model,c.tile,main)
 local tint=factionColor(c.owner)
 if c.capital then
  local center=ground+CITY+V(0,.13,0)
  if c.owner=="rus" then
   part(model,"Timber hall stone plinth",V(5.25,.27,3.35),CFrame.new(center)*CFrame.Angles(0,yaw,0),Color3.fromHex("858276"))
  else
   local base=part(model,"Council dais",V(.27,4.76,4.76),CFrame.new(center)*CFrame.Angles(0,0,math.pi/2),Color3.fromHex("908574"))
   base.Shape=Enum.PartType.Cylinder
  end
 end
 local marker=part(model,"City marker",V(.1,.1,.1),CFrame.new(main.Position+V(0,main.Size.Y/2+.25,0)),tint)
 marker.Transparency=1
 local plate=nameplate(marker,"Name",(c.capital and "◆ " or "")..c.name,tint,
  UDim2.fromOffset(c.capital and 124 or 106,c.capital and 22 or 18),V(0,0,0),c.capital and 150 or 100)
 plate.Text.TextSize=c.capital and 13 or 11
 local path=Art.mesh("Path",CFrame.new(ground+V(-.45,.014,1.96))*CFrame.Angles(0,-.38,0),.85)
 path.Name="Approach"
 path.CastShadow=false
 path.Parent=model
 if profile then
  local annex=c.owner=="mongol" and "Ger" or profile.city
  local district=Art.mesh(annex,CFrame.new(ground+V(-3.08,0,2.02))*CFrame.Angles(0,-.22,0),c.capital and .43 or .35)
  district.Name=c.owner=="mongol" and "Felt quarter" or c.owner=="rus" and "Timber quarter" or "Outer quarter"
  district.CastShadow=false
  district.Parent=model
 end
 model.Parent=self.cityRoot
 return {model=model,owner=c.owner,buildings={}}
end

function R:addBuilding(record,c,t,kind,speed)
 local slot=C.ConstructionSlots[kind]
 local pose=CFrame.new(self:surface(t)+slot.offset)*CFrame.Angles(0,slot.yaw,0)
 local upgrade=Art.mesh(slot.asset,pose,slot.scale)
 upgrade.Name=C.Buildings[kind].name
 upgrade:SetAttribute("TileId",c.tile)
 upgrade.CastShadow=false
 local finish,size=upgrade.CFrame,upgrade.Size
 if speed>0 then
  upgrade.Size=Vector3.new(size.X,size.Y*.16,size.Z)
  upgrade.CFrame=finish-V(0,(size.Y-upgrade.Size.Y)*.5,0)
 end
 upgrade.CanQuery=true
 upgrade.Parent=record.model
 record.buildings[kind]=upgrade
 if speed>0 then
  Tween:Create(upgrade,TweenInfo.new(.34*speed,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),
   {CFrame=finish,Size=size}):Play()
 end
end

function R:update(s,events,strike,speed)
 debug.profilebegin("Horde/Update campaign models")
 speed=speed or C.AnimationSpeed.Normal
 local routes,newUnits,newBuildings={},{},{}
 for _,event in ipairs(events or s.events) do
  if event.kind=="move" then
   local isRetreat=strike and strike.result.retreated and event.unit==strike.target
    and event.from==strike.result.retreatFrom and event.route[1]==strike.result.retreatTo
   if not isRetreat then
    local path=routes[event.unit] or {}
    for _,id in ipairs(event.route) do table.insert(path,id) end
    routes[event.unit]=path
   end
  elseif event.kind=="recruit" then newUnits[event.unit]=true
  elseif event.kind=="build" then newBuildings[event.tile]=event.building end
 end
 local windup=0
 local actions={}
 if strike then
  local ranged=strike.result.range>1
  windup=ranged and .34 or .25
  actions[strike.unit]={strike=true,ranged=ranged,point=self:surface(s.tiles[strike.tile])}
  actions[strike.target]={windup=windup,point=self:surface(s.tiles[strike.from]),
   defeated=strike.defeated,retreated=strike.result.retreated}
 end
 local function poses(u,id)
  local path={}
  for _,dest in ipairs(routes[id] or {}) do table.insert(path,self:unitPose(s,u,dest)) end
  return path
 end
 local changed={}
 for _,id in ipairs(s.order) do
  local tile=s.tiles[id]
  if self.owners[id]~=tile.owner then
   self.owners[id]=tile.owner
   self.tiles[id]:SetAttribute("Owner",tile.owner)
   changed[id]=tile
   for _,neighbor in ipairs(B.neighbors(s,tile)) do changed[neighbor.id]=neighbor end
  end
 end
 for _,tile in pairs(changed) do self:ownerOverlay(s,tile) end
 for id,model in pairs(self.units) do
  if not s.units[id] then
   if actions[id] and speed>0 then
    local hitbox=model["Selection bounds"]
    hitbox.CanQuery=false
    hitbox.Health.Enabled=false
    local victim={faction=model:GetAttribute("Faction"),kind=model:GetAttribute("Kind")}
    self:animate(model,id,model:GetPivot(),poses(victim,id),actions[id],false,speed)
   else
    model:Destroy()
   end
   self.units[id]=nil
  end
 end
 for _,id in ipairs(s.unitOrder) do
  local u=s.units[id]
  if not u then continue end
  local model=self.units[id]
  if not model then
   local asset=C.Civilizations[u.faction].units[u.kind]
   local pose=self:unitPose(s,u,u.tile)
   local mesh
   model,mesh=Art.group(asset,pose,C.Art.unitShape[u.kind])
   model.Name=id
   local hitbox=bounds(model,u.tile,mesh)
   local gui=nameplate(hitbox,"Health",unitCode[u.kind],P.snow,UDim2.fromOffset(53,19),
    V(0,mesh.Size.Y/2+.25,0),81)
   local badge=gui.Text
   badge.TextSize=11
   local stripe=Instance.new("Frame")
   stripe.Name="FactionStripe"
   stripe.Size=UDim2.new(0,3,1,-5)
   stripe.Position=UDim2.fromOffset(3,2)
   stripe.BackgroundColor3=u.faction==s.playerFaction and factionColor(u.faction) or THREAT
   stripe.BorderSizePixel=0
   stripe.Parent=badge
   local track=Instance.new("Frame")
   track.Name="Track"
   track.BackgroundColor3=Color3.fromHex("151D1C")
   track.BorderSizePixel=0
   track.Size=UDim2.new(1,-8,0,3)
   track.Position=UDim2.new(0,4,1,-3)
   track.Parent=badge
   local bar=Instance.new("Frame")
   bar.Name="Bar"
   bar.BorderSizePixel=0
   bar.Parent=track
   if u.faction~="mongol" and u.faction~="rus" then mesh.Color=Color3.new(1,1,1):Lerp(factionColor(u.faction),.34) end
   model.Parent=self.unitRoot
   self.units[id]=model
  end
  if model:GetAttribute("TileId")~=u.tile then
   model:SetAttribute("TileId",u.tile)
   model["Selection bounds"]:SetAttribute("TileId",u.tile)
  end
  if not model:GetAttribute("Faction") then
   model:SetAttribute("Faction",u.faction);model:SetAttribute("Kind",u.kind)
  end
  local ready=u.mp>0 or not u.attacked
  if model:GetAttribute("HP")~=u.hp or model:GetAttribute("Ready")~=ready then
   model:SetAttribute("HP",u.hp)
   model:SetAttribute("Ready",ready)
   local badge=model["Selection bounds"].Health.Text
   badge.Text=unitCode[u.kind].." "..u.hp..(ready and "" or " –")
   badge.TextColor3=ready and P.snow or Color3.fromHex("B9BEB8")
   badge.Track.Bar.Size=UDim2.fromScale(u.hp/u.maxHp,1)
   badge.Track.Bar.BackgroundColor3=u.hp<=u.maxHp*.3 and THREAT or u.faction==s.playerFaction and GOLD or Color3.fromHex("E3B695")
  end
  if routes[id] or actions[id] or newUnits[id] then
   self:animate(model,id,self:unitPose(s,u,u.tile),poses(u,id),actions[id],newUnits[id],speed)
  end
 end
 for _,id in ipairs(s.cityOrder) do
  local c=s.cities[id]
  local record=self.cities[id]
  if not record or record.owner~=c.owner then
   if record then record.model:Destroy() end
   record=self:drawCity(c,s.tiles[c.tile])
   self.cities[id]=record
  end
  for _,kind in ipairs(C.BuildingOrder) do
   if c.buildings[kind] and not record.buildings[kind] then
    self:addBuilding(record,c,s.tiles[c.tile],kind,newBuildings[c.tile]==kind and speed or 0)
   end
  end
 end
 debug.profileend()
 return windup*speed
end
return R
