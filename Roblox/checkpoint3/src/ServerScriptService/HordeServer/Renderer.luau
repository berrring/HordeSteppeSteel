local C = require(game.ReplicatedStorage.HordeShared.Config)
local B = require(game.ReplicatedStorage.HordeShared.Board)
local Art = require(script.Parent.CampaignArt)
local Tween = game:GetService("TweenService")
local R = {}
R.__index = R
local V = Vector3.new
local P = C.Palette
local GOLD = Color3.fromHex("DFC070")
local CITY = C.ConstructionSlots.fortress.offset
local GARRISON = V(2.0,0,1.08)
local TILE_SCALE = C.HexRadius/4.48
local unitCode = {archer="HA",light="LC",heavy="HC",spear="SP",infantry="INF"}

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
 part(world,"Atlas backdrop",V(430,.15,430),CFrame.new(middle-V(0,2.15,0)),Color3.fromHex("3B5360"))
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
  local variants = C.Art.props[terrain]
  if terrain=="Bridge" or terrain=="Ford" then
   local crossing = Art.mesh(variants[1],CFrame.new(point+V(0,.03,0)),terrain=="Bridge" and 1.33 or 1.05)
   crossing.Parent = details
   nameplate(crossing,"Crossing",terrain=="Bridge" and "BRIDGE · 1" or "FORD · 2",P.snow,
    UDim2.fromOffset(74,17),V(0,1.05,-1.45),69)
  elseif not tile.city and variants and terrain~="Water" then
   local size = terrain=="Forest" and (.72+index*.024) or .80
   local shift = terrain=="Mountains" and V(0,0,0) or V(-1.75,0,-1.80)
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
 local direction=u.faction==s.playerFaction and -math.pi*.40 or math.pi*.43
 return CFrame.new(self:surface(t)+offset+V(0,.07,0))*CFrame.Angles(0,direction,0)
end

function R:animate(model,u,s,route,strike,intro)
 local key = u.id
 local version = (self.motion[key] or 0)+1
 self.motion[key] = version
 local motion = self.motion
 task.spawn(function()
  local function tween(target,duration)
   if motion[key]~=version or not model.Parent then return false end
   local driver=Instance.new("CFrameValue")
   driver.Value=model:GetPivot()
   local connection=driver.Changed:Connect(function(pose)
    if motion[key]==version and model.Parent then model:PivotTo(pose) end
   end)
   local animation=Tween:Create(driver,TweenInfo.new(duration,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Value=target})
   animation:Play();animation.Completed:Wait();connection:Disconnect();driver:Destroy()
   return motion[key]==version and model.Parent~=nil
  end
  local home=self:unitPose(s,u,u.tile)
  if intro then
   model:PivotTo(home+V(0,.9,0))
   if not tween(home,.28) then return end
  end
  for _,dest in ipairs(route or {}) do
   if not tween(self:unitPose(s,u,dest),.13) then return end
  end
  if strike and s.tiles[strike.tile] and strike.from==u.tile then
   local target=self:surface(s.tiles[strike.tile])
   local direction=(target-home.Position)*V(1,0,1)
   if direction.Magnitude>.01 then
    local isRanged=C.Units[u.kind].range>1
    local offset=direction.Unit*(isRanged and .30 or .90)+V(0,.22,0)
    if tween(home+offset,.14) then tween(home,.20) end
   end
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
  part(f,"Territory edge",V(C.HexRadius*.92,.063,.15),CFrame.lookAt(mid,mid+v),C.Factions[owner].color)
 end
end

local function factionColor(key)
 return key=="neutral" and P.snow or C.Factions[key].color
end

function R:drawCity(c,t)
 local surface=self:surface(t)
 local profile=C.Civilizations[c.owner]
 local fortified=c.buildings.fortress
 local asset=fortified and (profile and profile.fort or "Palisade") or
  (profile and (c.capital and profile.capitalArt or profile.city) or "Hamlet")
 local pose=CFrame.new(surface+CITY+V(0,.13,0))*CFrame.Angles(0,math.pi*.12,0)
 local scale=fortified and 1.03 or c.capital and 1.08 or .93
 local model,main=Art.group(asset,pose,scale)
 model.Name=c.id
 model:SetAttribute("TileId",c.tile)
 model:SetAttribute("Owner",c.owner)
 bounds(model,c.tile,main)
 local tint=factionColor(c.owner)
 local marker=part(model,"City marker",V(.1,.1,.1),CFrame.new(main.Position+V(0,main.Size.Y/2+.35,0)),tint)
 marker.Transparency=1
 nameplate(marker,"Name",(c.capital and "◆ " or "")..c.name,c.owner=="neutral" and P.snow or tint,
  UDim2.fromOffset(110,19),V(0,0,0),c.capital and 150 or 100)
 local path=Art.mesh("Path",CFrame.new(surface+V(-.55,0,1.60))*CFrame.Angles(0,-.32,0),.83)
 path.CastShadow=false;path.Parent=model
 local supplies=Art.mesh("Supplies",CFrame.new(surface+V(.43,0,-2.06)),.82)
 supplies.Parent=model
 for _,kind in ipairs({"farm","lumber"}) do
  if c.buildings[kind] then
   local slot=C.ConstructionSlots[kind]
   local upgrade=Art.mesh(kind=="farm" and "Farm" or "Lumber",CFrame.new(surface+slot.offset),.70)
   upgrade:SetAttribute("TileId",c.tile)
   upgrade.CanQuery=true
   upgrade.Parent=model
  end
 end
 model.Parent=self.cityRoot
 return model
end

function R:update(s)
 debug.profilebegin("Horde/Update campaign models")
 local routes,strikes,newUnits={},{},{}
 for _,event in ipairs(s.events) do
  if event.kind=="move" then
   local path=routes[event.unit] or {}
   for _,id in ipairs(event.route) do table.insert(path,id) end
   routes[event.unit]=path
  elseif event.kind=="attack" then strikes[event.unit]=event
  elseif event.kind=="recruit" then newUnits[event.unit]=true end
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
  if not s.units[id] then model:Destroy();self.units[id]=nil;self.motion[id]=nil end
 end
 for _,id in ipairs(s.unitOrder) do
  local u=s.units[id]
  if not u then continue end
  local model=self.units[id]
  if not model then
   local asset=C.Civilizations[u.faction].units[u.kind]
   local pose=self:unitPose(s,u,u.tile)
   local mesh
   model,mesh=Art.group(asset,pose,1.06)
   model.Name=id
   local hitbox=bounds(model,u.tile,mesh)
   local gui=nameplate(hitbox,"Health",unitCode[u.kind],P.snow,UDim2.fromOffset(48,17),
    V(0,mesh.Size.Y/2+.32,0),77)
   local bar=Instance.new("Frame")
   bar.Name="Bar"
   bar.BorderSizePixel=0
   bar.BackgroundColor3=u.faction==s.playerFaction and GOLD or Color3.fromHex("F39C87")
   bar.Position=UDim2.fromScale(0,.84)
   bar.Parent=gui.Text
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
  if model:GetAttribute("HP")~=u.hp then
   model:SetAttribute("HP",u.hp)
   local badge=model["Selection bounds"].Health.Text
   badge.Text=unitCode[u.kind].."  "..u.hp
   badge.Bar.Size=UDim2.fromScale(u.hp/u.maxHp,.16)
  end
  if routes[id] or strikes[id] or newUnits[id] then self:animate(model,u,s,routes[id],strikes[id],newUnits[id]) end
 end
 for _,id in ipairs(s.cityOrder) do
  local c=s.cities[id]
  local mark=c.owner..tostring(c.buildings.fortress)..tostring(c.buildings.farm)..tostring(c.buildings.lumber)
  local record=self.cities[id]
  if not record or record.mark~=mark then
   if record then record.model:Destroy() end
   self.cities[id]={model=self:drawCity(c,s.tiles[c.tile]),mark=mark}
  end
 end
 debug.profileend()
end
return R
