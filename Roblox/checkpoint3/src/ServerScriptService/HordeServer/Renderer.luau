local C = require(game.ReplicatedStorage.HordeShared.Config)
local B = require(game.ReplicatedStorage.HordeShared.Board)
local Economy = require(game.ReplicatedStorage.HordeShared.Economy)
local Art = require(script.Parent.CampaignArt)
local Tween = game:GetService("TweenService")
local R = {}
R.__index = R
local V = Vector3.new
local P = C.Palette
local GOLD = Color3.fromHex("DFC070")
local CITY = V(-1.65,0,-.35)
local GARRISON = V(2.12,0,1.38)
local TILE_SCALE = C.HexRadius/4.48
local unitCode = {archer="HA",light="LC",heavy="HC",spear="SP",infantry="INF"}
local unitAngle = {archer=.39,light=-.25,heavy=-.42,spear=.52,infantry=-.14}
local strikePose = {
 archer={pull=.35,reach=.24,lift=.16,tilt=-10,release=.11},
 light={pull=.30,reach=1.48,lift=.32,tilt=12,release=.12},
 heavy={pull=.56,reach=1.62,lift=.11,tilt=8,release=.17},
 spear={pull=.27,reach=1.13,lift=.04,tilt=16,release=.12},
 infantry={pull=.42,reach=1.02,lift=.24,tilt=20,release=.14},
}
local THREAT = Color3.fromHex("FFA88D")
local rgb=Color3.fromHex
local groundTints={
 Plains={rgb("DCE8B7"),rgb("F1E7C0"),rgb("CBD8B4"),rgb("F7ECD1")},
 Steppe={rgb("E4D69D"),rgb("ECDCB0"),rgb("BFCB9A"),rgb("E9D8B1")},
 Forest={rgb("AAC9B2"),rgb("C1D6B9"),rgb("B6CBB7")},
 Hills={rgb("EBDEBE"),rgb("D7D2B6"),rgb("F6DEBD")},
 Mountains={rgb("DDE5EE"),rgb("F2EEEE")},
 Water={rgb("91BCBD"),rgb("9BC9C9"),rgb("80AFBC"),rgb("A2CACB")},
 Ford={rgb("BBD6C8")},Bridge={rgb("A6C8C3")},
}
local function holdingTint(owner)
 return owner=="mongol" and rgb("DBBA78") or owner=="rus" and rgb("AABED8") or C.Factions[owner].color
end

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
 part(world,"Atlas backdrop",V(430,.15,430),CFrame.new(middle-V(0,2.15,0)),rgb("485A5B"))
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
  local index=bit32.bxor(tile.q*73856093,tile.r*19349663,s.seed)%97
  local palette=groundTints[terrain]
  local tint=palette[index%#palette+1]
  mesh.Color=tint
  mesh:SetAttribute("GroundTint",tint)
  local variants = C.Art.props[terrain]
  if terrain=="Bridge" or terrain=="Ford" then
   local crossing = Art.mesh(variants[1],CFrame.new(point+V(0,.035,0)),terrain=="Bridge" and 1.41 or 1.15)
   crossing.Name=terrain=="Bridge" and "Timber crossing" or "Stone crossing"
   crossing.Color=terrain=="Bridge" and rgb("F0D5AE") or rgb("E0E6D1")
   crossing.Parent = details
   nameplate(crossing,"Crossing",terrain=="Bridge" and "BRIDGE · 1" or "FORD · 2",P.snow,
    UDim2.fromOffset(83,19),V(0,1.30,-1.45),155)
  elseif not tile.city and variants and terrain~="Water" then
   local size=(terrain=="Forest" and 1.03 or .85)+(index%7)*.038
   local shift=terrain=="Mountains" and V(0,0,0) or V(-1.65+(index%3)*.5,0,-1.70+(index%4)*.38)
   local prop=Art.mesh(variants[index%#variants+1],CFrame.new(point+shift)*CFrame.Angles(0,index*.67,0),size)
   prop.Color=terrain=="Forest" and rgb("D0DCC1") or terrain=="Mountains" and rgb("EEE8DE") or rgb("DBC7A7")
   prop.CastShadow=terrain=="Mountains"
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
  local function tween(target,duration,stagger)
   if motion[key]~=version or not model.Parent then return false end
   local driver=Instance.new("CFrameValue")
   driver.Value=model:GetPivot()
   local start=driver.Value
   local members={}
   if stagger then
    for _,piece in ipairs(model:GetChildren()) do
     if piece:IsA("MeshPart") then members[piece]=start:ToObjectSpace(piece.CFrame) end
    end
   end
   local distance=(start.Position-target.Position).Magnitude
   local connection=driver.Changed:Connect(function(pose)
    if motion[key]~=version or not model.Parent then return end
    model:PivotTo(pose)
    if stagger and distance>.01 then
     local phase=math.clamp((pose.Position-start.Position).Magnitude/distance,0,1)
     for piece,relative in pairs(members) do
      local rank=piece:GetAttribute("FormationRank") or 0
      local step=math.sin(phase*math.pi)*rank
      piece.CFrame=pose*relative*CFrame.new(0,step*.14,step*stagger)*CFrame.Angles(step*.12,0,0)
     end
    end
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
   if not tween(pose,pace,.18) then return end
  end
  if not action then return end
  if action.strike then
   local direction=(action.point-home.Position)*V(1,0,1)
   if direction.Magnitude<.01 then return end
   local style=strikePose[action.kind] or strikePose.infantry
   local facing=CFrame.lookAt(home.Position,home.Position+direction)
   if not tween(facing-direction.Unit*style.pull,.17,.18) then return end
   local finish=(facing+direction.Unit*style.reach+V(0,style.lift,0))*CFrame.Angles(math.rad(-style.tilt),0,0)
   if tween(finish,style.release,.47) then tween(home,.22,.21) end
   return
  end
  task.wait(action.windup*speed)
  if motion[key]~=version or not model.Parent then return end
  local pivot=model:GetPivot()
  local away=(pivot.Position-action.point)*V(1,0,1)
  if away.Magnitude>.01 then away=away.Unit*.66 end
  if action.defeated then
   for _,mesh in ipairs(model:GetChildren()) do
    if mesh:IsA("MeshPart") then Tween:Create(mesh,TweenInfo.new(.33*speed),{Transparency=1}):Play() end
   end
   tween((pivot+away+V(0,-.38,0))*CFrame.Angles(0,0,math.rad(32)),.34)
   if model.Parent then model:Destroy() end
   return
  end
  if tween((pivot+away+V(0,.16,0))*CFrame.Angles(math.rad(-12),0,0),.11,.28) then
   if action.retreated then
    local facing=CFrame.lookAt(pivot.Position,Vector3.new(home.X,pivot.Y,home.Z))
    local retreat=CFrame.lookAt(home.Position,home.Position+facing.LookVector)
    if tween(retreat,.30,.44) then tween(home,.12) end
   else
    tween(home,.16)
   end
  end
 end)
end

function R:ownerOverlay(s,t)
 local owner=t.owner
 local ground=self.tiles[t.id]
 local tint=ground:GetAttribute("GroundTint")
 if owner=="neutral" then
  ground.Color=tint
 else
  ground.Color=tint:Lerp(holdingTint(owner),t.terrain=="Water" and .16 or .31)
 end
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
  local color=holdingTint(owner):Lerp(C.Factions[owner].color,.32)
  local line=part(f,"Territory edge",V(C.HexRadius*.89,.043,.11),CFrame.lookAt(mid,mid+v),color)
  line.Transparency=.16
 end
end

local function factionColor(key)
 return key=="neutral" and P.snow or C.Factions[key].color
end

function R:drawCity(c,t,speed)
 local ground=self:surface(t)
 local level=Economy.level(c)
 local profile=C.Civilizations[c.owner]
 local asset=profile and (c.capital and profile.capitalArt or profile.city) or "Hamlet"
 local rise=(c.capital and .27 or .13)+({0,.26,.56})[level]
 local yaw=c.owner=="rus" and math.rad(-13) or math.pi*.12
 local pose=CFrame.new(ground+CITY+V(0,rise,0))*CFrame.Angles(0,yaw,0)
 local scale=(c.capital and 1.28 or c.owner=="neutral" and .67 or .90)*({1,1.10,1.20})[level]
 local model,main=Art.group(asset,pose,scale)
 model.Name=c.id
 main.Name="Landmark"
 model:SetAttribute("TileId",c.tile)
 model:SetAttribute("Owner",c.owner)
 model:SetAttribute("SettlementLevel",level)
 main.Color=c.owner=="rus" and rgb("EEE0CA") or c.owner=="neutral" and rgb("F5EADD") or rgb("FFF2D4")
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
 for tier=2,level do
  local height=tier==2 and .26 or .30
  local y=(c.capital and .27 or .02)+(tier==3 and .26 or 0)+height/2
  local span=(c.capital and 4.05 or 2.75)-(tier-2)*.37
  local platform=CFrame.new(ground+CITY+V(0,y,0))
  local stone=Color3.fromHex(tier==2 and "908574" or "B5A283")
  if c.owner=="rus" then
   part(model,"Development terrace "..tier,V(span+.25,height,span*.66),platform*CFrame.Angles(0,yaw,0),stone)
  else
   local step=part(model,"Development terrace "..tier,V(height,span,span),platform*CFrame.Angles(0,0,math.pi/2),stone)
   step.Shape=Enum.PartType.Cylinder
  end
 end
 local marker=part(model,"City marker",V(.1,.1,.1),CFrame.new(main.Position+V(0,main.Size.Y/2+.25,0)),tint)
 marker.Transparency=1
 local plate=nameplate(marker,"Name",(c.capital and "◆ " or "")..c.name.."  "..({"I","II","III"})[level],tint,
 UDim2.fromOffset(c.capital and 146 or 120,c.capital and 24 or 18),V(0,0,0),c.capital and 220 or 140)
 plate.Text.TextSize=c.capital and 13 or 11
 if c.capital and level<3 then
  local flag=CFrame.new(main.Position+V(0,main.Size.Y/2+.22,0))*CFrame.Angles(0,yaw,0)
  part(model,"Capital flagpole",V(.10,1.4,.10),flag,P.wood)
  part(model,"Capital pennant",V(1.10,.58,.08),flag*CFrame.new(-.59,.34,0),tint)
 end
 local path=Art.mesh("Path",CFrame.new(ground+V(-.45,.014,1.96))*CFrame.Angles(0,-.38,0),.85)
 path.Name="Approach"
 path.CastShadow=false
 path.Parent=model
 if profile then
  local annex=c.owner=="mongol" and "Ger" or profile.city
  local district=Art.mesh(annex,CFrame.new(ground+V(-3.08,0,2.02))*CFrame.Angles(0,-.22,0),
   (c.capital and .43 or .35)+(level-1)*.055)
  district.Name=c.owner=="mongol" and "Felt quarter" or c.owner=="rus" and "Timber quarter" or "Outer quarter"
  district.CastShadow=false
  district.Parent=model
  if level>=2 then
   local site=CFrame.new(ground+V(-1.58,.018,-2.50))*CFrame.Angles(0,-.22,0)
   local court=Art.mesh("Supplies",site,.56)
   court.Name="Town service court"
   court.CastShadow=false
   court.Parent=model
   if level==3 then
    local districtHall=Art.mesh(annex,site*CFrame.new(-.12,.08,-.12),.29)
    districtHall.Name="City craft quarter"
    districtHall.CastShadow=false
    districtHall.Parent=model
    local standard=CFrame.new(main.Position+V(0,main.Size.Y/2+.32,0))*CFrame.Angles(0,-.13,0)
    local banner=part(model,"City standard pole",V(.10,1.62,.10),standard,P.wood)
    part(model,"City standard",V(1.36,.72,.085),banner.CFrame*CFrame.new(-.72,.36,0),tint)
    part(model,"City standard trim",V(1.36,.10,.10),banner.CFrame*CFrame.new(-.72,.05,0),P.wood)
   end
  end
 end
 model.Parent=self.cityRoot
 if speed and speed>0 then
  local finish=main.CFrame
  main.CFrame=finish+V(0,.45,0)
  Tween:Create(main,TweenInfo.new(.38*speed,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{CFrame=finish}):Play()
 end
 return {model=model,owner=c.owner,level=level,buildings={}}
end

function R:addBuilding(record,c,t,kind,speed)
 local slot=C.ConstructionSlots[kind]
 local pose=CFrame.new(self:surface(t)+slot.offset)*CFrame.Angles(0,slot.yaw,0)
 local upgrade=Art.mesh(slot.asset,pose,slot.scale)
 upgrade.Color=kind=="farm" and rgb("F8E2A9") or kind=="lumber" and rgb("E7D5B2") or rgb("FFF0D3")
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
 if kind=="market" then
  local profile=C.Civilizations[c.owner]
  local pavilion=Art.mesh(c.owner=="mongol" and "Ger" or profile.city,pose*CFrame.new(-.22,.02,.16),.42)
  pavilion.Name="Market pavilion"
  pavilion.CastShadow=false
  pavilion.Parent=upgrade
  local sign=pose*CFrame.new(-.78,.68,.65)
  part(upgrade,"Market sign post",V(.07,1.36,.07),sign,P.wood)
  part(upgrade,"Market cloth",V(.56,.47,.065),sign*CFrame.new(.29,.34,0),Color3.fromHex("BE784B"))
  if speed>0 then
   local finishPavilion=pavilion.CFrame
   pavilion.CFrame=finishPavilion+V(0,.35,0)
   Tween:Create(pavilion,TweenInfo.new(.32*speed,Enum.EasingStyle.Back,Enum.EasingDirection.Out),
    {CFrame=finishPavilion}):Play()
  end
 end
 if speed>0 then
  Tween:Create(upgrade,TweenInfo.new(.34*speed,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),
   {CFrame=finish,Size=size}):Play()
 end
end

function R:update(s,events,strike,speed)
 debug.profilebegin("Horde/Update campaign models")
 speed=speed or C.AnimationSpeed.Normal
 local routes,newUnits,newBuildings,newLevels={},{},{},{}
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
  elseif event.kind=="build" then newBuildings[event.tile]=event.building
  elseif event.kind=="develop" then newLevels[event.tile]=true end
 end
 local windup=0
 local actions={}
 if strike then
  local style=strikePose[strike.result.attackerKind] or strikePose.infantry
  windup=.17+style.release
  actions[strike.unit]={strike=true,kind=strike.result.attackerKind,point=self:surface(s.tiles[strike.tile])}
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
   local shape=C.Art.unitShape[u.kind]
   model,mesh=Art.group(asset,pose*CFrame.new(0,0,-.47),shape*.79)
   model.WorldPivot=pose
   for side=-1,1,2 do
    local spacing=C.Units[u.kind].mounted and 1.16 or .88
    local follower=Art.mesh(asset,pose*CFrame.new(side*spacing,0,.67)*CFrame.Angles(0,side*.19,0),shape*.60)
    follower.Name=side<0 and "Left miniature" or "Right miniature"
    follower.CastShadow=false
    follower:SetAttribute("FormationRank",side<0 and .65 or 1)
    follower.Parent=model
   end
   model.Name=id
   local hitbox=bounds(model,u.tile,mesh)
   local formationCF,formationSize=model:GetBoundingBox()
   hitbox.Size=formationSize
   hitbox.CFrame=formationCF
   local gui=nameplate(hitbox,"Health",unitCode[u.kind],P.snow,UDim2.fromOffset(68,23),
    V(0,formationSize.Y/2+.43,0),186)
   local badge=gui.Text
   badge.TextSize=12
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
   track.Size=UDim2.new(1,-10,0,4)
   track.Position=UDim2.new(0,5,1,-4)
   track.Parent=badge
   local bar=Instance.new("Frame")
   bar.Name="Bar"
   bar.BorderSizePixel=0
   bar.Parent=track
   if u.faction~="mongol" and u.faction~="rus" then
    for _,piece in ipairs(model:GetChildren()) do
     if piece:IsA("MeshPart") then piece.Color=Color3.new(1,1,1):Lerp(factionColor(u.faction),.34) end
    end
   end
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
  if not record or record.owner~=c.owner or record.level~=Economy.level(c) then
   if record then record.model:Destroy() end
   record=self:drawCity(c,s.tiles[c.tile],newLevels[c.tile] and speed)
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
