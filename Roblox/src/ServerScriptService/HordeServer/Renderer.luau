local C=require(game.ReplicatedStorage.HordeShared.Config)
local B=require(game.ReplicatedStorage.HordeShared.Board)
local Art=require(script.Parent.CampaignArt)
local Tween=game:GetService("TweenService")
local R={}
R.__index=R
local P=C.Palette
-- Back-left building pad and front-right army slot for the default camera.
local cityOffset=C.ConstructionSlots.fortress.offset
local garrisonOffset=Vector3.new(1.90,0,.87)
local unitBadge={archer="HA",light="LC",heavy="HC",spear="SP",infantry="INF"}
local terrainTint={
 Plains=P.steppe:Lerp(P.snow,.23),
 Steppe=P.steppe,
 Forest=P.steppe:Lerp(P.steel,.55),
 Hills=P.wood:Lerp(P.snow,.37),
 Mountains=P.steel:Lerp(P.snow,.76),
 Water=P.steel:Lerp(Color3.fromHex("4D8294"),.57),
 Ford=Color3.fromHex("557D81"),
 Bridge=Color3.fromHex("4D6576"),
}
local function folder(p,n)
 local f=Instance.new("Folder");f.Name=n;f.Parent=p;return f
end
local function part(p,n,size,cf,col,kind)
 local b=Instance.new("Part");b.Name=n;b.Size=size;b.CFrame=cf;b.Color=col;b.Material=kind or Enum.Material.SmoothPlastic
 b.TopSurface=Enum.SurfaceType.Smooth;b.BottomSurface=Enum.SurfaceType.Smooth
 b.Anchored=true;b.CanCollide=false;b.CanTouch=false;b.CanQuery=false;b.Parent=p;return b
end
local function disc(parent,name,center,diameter,height,color)
 local p=part(parent,name,Vector3.new(height,diameter,diameter),
  CFrame.new(center)*CFrame.Angles(0,0,math.pi/2),color)
 p.Shape=Enum.PartType.Cylinder
 p.CastShadow=false
 return p
end
local function selectionBounds(model,pose,size)
 local p=part(model,"Selection bounds",size,pose,C.Palette.ink)
 p.Transparency=1
 p.CanQuery=true
 return p
end
local function label(p,text,color)
 local a=Instance.new("BillboardGui")
 a.Name="Label";a.AlwaysOnTop=true;a.MaxDistance=94;a.Size=UDim2.fromOffset(108,19);a.StudsOffsetWorldSpace=Vector3.new(0,2.38,0)
 local t=Instance.new("TextLabel");t.BackgroundColor3=C.Palette.ink;t.BackgroundTransparency=.11;t.TextColor3=color
 t.Font=Enum.Font.GothamMedium;t.TextSize=12;t.Size=UDim2.fromScale(1,1);t.Text=text;t.Parent=a
 local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,5);c.Parent=t
 a.Parent=p
 return a
end
local function rusUnit(kind)
 local m=Instance.new("Model");m.WorldPivot=CFrame.identity
 local tint=C.Factions.rus.color
 local steel=C.Palette.steel:Lerp(C.Palette.snow,.24)
 local function piece(n,x,y,z,v,col,cf)
  return part(m,n,v,cf or CFrame.new(x,y,z),col)
 end
 piece("Rus tunic",0,.98,0,Vector3.new(.72,.78,.47),tint)
 piece("Mail mantle",0,1.31,.02,Vector3.new(.84,.27,.55),steel)
 piece("Face",0,1.56,.028,Vector3.new(.43,.40,.37),Color3.fromHex("B78B6B"))
 local helm=Instance.new("WedgePart")
 helm.Name="Pointed iron helmet";helm.Size=Vector3.new(.49,.35,.44);helm.CFrame=CFrame.new(0,1.86,0)
 helm.Color=steel;helm.Anchored=true;helm.CanCollide=false;helm.CanQuery=false;helm.CanTouch=false;helm.Parent=m
 for _,i in ipairs({-1,1}) do
  piece("Boot",i*.22,.33,.04*i,Vector3.new(.25,.62,.32),C.Palette.wood)
  piece("Sleeve",i*.43,1.06,.18,Vector3.new(.23,.42,.22),steel)
 end
 piece("Crimson wooden shield",-.43,.99,.36,Vector3.new(.58,.79,.12),tint,CFrame.new(-.43,.99,.36)*CFrame.Angles(0,0,.12))
 piece("Shield boss",-.43,1.02,.431,Vector3.new(.12,.12,.055),C.Palette.snow)
 if kind=="spear" then
  piece("Spear",.49,1.35,.27,Vector3.new(.07,2.54,.07),C.Palette.wood,CFrame.new(.49,1.35,.27)*CFrame.Angles(.15,0,-.16))
  piece("Spear leaf",.69,2.60,.44,Vector3.new(.135,.24,.09),C.Palette.snow)
 else
  piece("Axe handle",.49,1.31,.36,Vector3.new(.075,.90,.07),C.Palette.wood,CFrame.new(.49,1.31,.36)*CFrame.Angles(.10,0,-.45))
  piece("Axe head",.65,1.70,.36,Vector3.new(.315,.22,.092),C.Palette.snow)
 end
 return m
end
local axes={{1,0},{.5,math.sqrt(3)/2},{-.5,math.sqrt(3)/2},{-1,0},{-.5,-math.sqrt(3)/2},{.5,-math.sqrt(3)/2}}
function R.new()
 return setmetatable({tiles={},units={},cities={},bands={},stamp={},motion={}},R)
end
function R:reset(s)
 if self.world then self.world:Destroy() end
 self.tiles={};self.units={};self.cities={};self.bands={};self.stamp={};self.motion={}
 local root=Instance.new("Model");root.Name="HordeWorld"
 root.ModelStreamingMode=Enum.ModelStreamingMode.Persistent
 root:SetAttribute("MapSize",s.size);root:SetAttribute("Seed",s.seed)
 self.world=root
 self.tileRoot=folder(root,"Tiles")
 self.borderRoot=folder(root,"Borders")
 self.unitRoot=folder(root,"Armies")
 self.cityRoot=folder(root,"Settlements")
 local props=folder(root,"Terrain Props")
 local N=s.size
 local extent=(N-1)*math.sqrt(3)*C.HexRadius
 local depth=(N-1)*1.5*C.HexRadius
 local mapCenter=C.FieldOrigin+Vector3.new(extent/2+2,0,depth/2)
 part(root,"Map foundation",Vector3.new(extent+15,.95,depth+12),CFrame.new(mapCenter-Vector3.new(0,.62,0)),P.steel)
 part(root,"Map plinth",Vector3.new(extent+15.4,.26,depth+12.4),CFrame.new(mapCenter-Vector3.new(0,1.21,0)),P.steel:Lerp(P.wood,.44))
 for _,id in ipairs(s.order) do
  local t=s.tiles[id]
  local a=C.Terrain[t.terrain];local p=B.position(t.q,t.r)
  local slabSize=Vector3.new(C.HexRadius*math.sqrt(3)*.978,a.height+.14,C.HexRadius*.978)
  local pose=CFrame.new(p+Vector3.new(0,(a.height-.14)/2,0))
  local material=Enum.Material.SmoothPlastic
  local tilt=(t.q*3+t.r*7)%5
  local topColor=terrainTint[t.terrain]:Lerp(P.snow,tilt*.012)
  local tile=part(self.tileRoot,id,slabSize,pose,topColor,material)
  for i=1,2 do
   local wing=part(tile,"Hex wing "..i,slabSize,pose*CFrame.Angles(0,i*math.pi/3,0)+Vector3.new(0,i*.003,0),topColor,material)
   wing:SetAttribute("TileId",id);wing.CanQuery=true
  end
  tile.CanCollide=false;tile.CanQuery=true;tile.CanTouch=false
  tile:SetAttribute("TileId",id);tile:SetAttribute("Q",t.q);tile:SetAttribute("R",t.r);tile:SetAttribute("Terrain",t.terrain)
  tile:SetAttribute("Traversable",a.move<99);tile:SetAttribute("MoveCost",a.move)
  tile:SetAttribute("Resource",a.resource)
  tile.Parent=self.tileRoot;self.tiles[id]=tile
  if t.terrain=="Ford" or t.terrain=="Bridge" then
   local marker=label(tile,t.terrain=="Ford" and "FORD · 2" or "BRIDGE · 1",P.snow)
   marker.MaxDistance=69
   marker.Size=UDim2.fromOffset(70,16)
   marker.StudsOffsetWorldSpace=Vector3.new(0,1.05,-1.7)
   if t.terrain=="Bridge" then
    for _,side in ipairs({-1,1}) do
     part(props,"Bridge rail",Vector3.new(7,.22,.15),CFrame.new(p+Vector3.new(0,.50,side*1.42)),P.wood)
    end
    for plank=-3,3 do
     part(props,"Bridge plank",Vector3.new(.96,.12,2.85),CFrame.new(p+Vector3.new(plank,.24,0)),P.wood:Lerp(P.snow,.30+(plank%2)*.07))
    end
   else
    for stone=-2,2 do
     disc(props,"Ford stepping stone",p+Vector3.new(stone*1.18,.17,(stone%2)*.22),1.04,.12,P.snow:Lerp(P.wood,.36))
    end
   end
  end
  local idx=(t.q*113+t.r*73+s.seed)%7
  local name,scale
  if not t.city then
   if t.terrain=="Forest" then name=idx%2==0 and "Steppe_Tree_Pine" or "Steppe_Tree_Broadleaf";scale=.43
   elseif t.terrain=="Mountains" then name="Steppe_Rock";scale=.83
   elseif t.terrain=="Hills" and idx<4 then name="Steppe_Rock";scale=.29 end
  end
  if name then
   local pos=t.terrain=="Mountains" and p+Vector3.new(0,a.height,0)
    or p+Vector3.new(-1.65+(idx%3)*.27,a.height,-2.02)
   local prop=Art.place("Environment",name,CFrame.new(pos)*CFrame.Angles(0,idx*.57,0),scale)
   for _,piece in ipairs(prop:GetDescendants()) do
    if piece:IsA("BasePart") and piece.Name:lower():find("turf") then piece:Destroy() end
   end
   prop.Parent=props
  elseif t.terrain=="Water" and idx<4 then
   local glint=part(props,"River ripple",Vector3.new(1.3+idx*.28,.025,.085),
    CFrame.new(p+Vector3.new(.55,a.height+.025,-.85+idx*.42))*CFrame.Angles(0,.14,0),topColor:Lerp(P.snow,.30))
   glint.CastShadow=false
  end
 end
 root.Parent=workspace
end
function R:surface(t)
 return B.position(t.q,t.r)+Vector3.new(0,C.Terrain[t.terrain].height,0)
end
function R:unitPose(s,u,tileId)
 local t=s.tiles[tileId]
 local offset=t.city and garrisonOffset or Vector3.zero
 local heading=t.city and math.pi/6 or math.pi/2
 return CFrame.new(self:surface(t)+offset+Vector3.new(0,.16,0))*CFrame.Angles(0,u.faction~="rus" and heading or -heading,0)
end
function R:animate(m,u,s,route,strike)
 local key=u.id
 local version=(self.motion[key] or 0)+1
 self.motion[key]=version
 local motion=self.motion
 task.spawn(function()
  local function tweenTo(target,duration)
   if motion[key]~=version or not m.Parent then return false end
   local cf=Instance.new("CFrameValue");cf.Value=m:GetPivot()
   local conn=cf.Changed:Connect(function(value)
    if m.Parent and motion[key]==version then m:PivotTo(value) end
   end)
   local tween=Tween:Create(cf,TweenInfo.new(duration,Enum.EasingStyle.Sine),{Value=target})
   tween:Play();tween.Completed:Wait()
   conn:Disconnect();cf:Destroy()
   return motion[key]==version and m.Parent~=nil
  end
  for _,dest in ipairs(route or {}) do
   if not tweenTo(self:unitPose(s,u,dest),.11) then return end
  end
  if strike and strike.from==u.tile and s.tiles[strike.tile] then
   local home=self:unitPose(s,u,u.tile)
   local target=self:surface(s.tiles[strike.tile])
   local offset=target-home.Position;offset=Vector3.new(offset.X,0,offset.Z)
   if offset.Magnitude>.01 and tweenTo(home+offset.Unit*(u.kind=="archer" and .21 or .66),.12) then
    tweenTo(home,.14)
   end
  end
 end)
end
function R:ownerOverlay(s,t)
 local owner=t.owner
 local p=self:surface(t);local draw={};local pattern=owner
 if owner~="neutral" then
  local adjacent=B.neighbors(s,t)
  for i,axis in ipairs(axes) do
   local axisV=Vector3.new(axis[1],0,axis[2])
   local adjacentOwner="edge"
   for _,n in ipairs(adjacent) do
    local offset=B.position(n.q,n.r)-B.position(t.q,t.r)
    if offset.Unit:Dot(axisV)>.998 then adjacentOwner=n.owner;break end
   end
   if adjacentOwner~=owner then draw[i]=axisV;pattern..=tostring(i) end
  end
 end
 if pattern==self.stamp[t.id] then return end
 self.stamp[t.id]=pattern
 if self.bands[t.id] then self.bands[t.id]:Destroy();self.bands[t.id]=nil end
 if owner=="neutral" then return end
 local tint=C.Factions[owner].color
 local f=folder(self.borderRoot,t.id);self.bands[t.id]=f
 for _,v in pairs(draw) do
  local mid=p+v*C.HexRadius*.822+Vector3.new(0,.039,0)
  local segment=part(f,"Border",Vector3.new(C.HexRadius*.94,.055,.125),CFrame.lookAt(mid,mid+v),tint)
  segment.CastShadow=false
 end
end
function R:update(s)
 local routes,strikes={},{}
 for _,event in ipairs(s.events) do
  if event.kind=="move" then
   local route=routes[event.unit] or {}
   for _,id in ipairs(event.route) do table.insert(route,id) end
   routes[event.unit]=route
  elseif event.kind=="attack" then strikes[event.unit]=event end
 end
 for _,id in ipairs(s.order) do
  local t=s.tiles[id];local part=self.tiles[id]
  part:SetAttribute("Owner",t.owner);part:SetAttribute("City",t.city);part:SetAttribute("Unit",t.unit)
  self:ownerOverlay(s,t)
 end
 for id,m in pairs(self.units) do
  if not s.units[id] then m:Destroy();self.units[id]=nil;self.motion[id]=nil end
 end
 for _,id in ipairs(s.unitOrder) do
  local u=s.units[id]
  if u then
   local m=self.units[id]
   if not m then
    local cf=self:unitPose(s,u,u.tile)
    if u.faction~="rus" then m=Art.place("Units",C.Units[u.kind].asset,cf,C.AssetScale) else m=rusUnit(u.kind);m:ScaleTo(1.24);m:PivotTo(cf) end
    local mounted=u.faction~="rus" and C.Units[u.kind].mounted
    local tint=C.Factions[u.faction].color
    disc(m,"Army token rim",cf.Position-Vector3.new(0,.075,0),mounted and 2.74 or 2.12,.15,P.ink)
    disc(m,"Army faction plate",cf.Position-Vector3.new(0,.014,0),mounted and 2.52 or 1.9,.07,tint)
    selectionBounds(m,cf*CFrame.new(0,1.24,0),Vector3.new(2.05,2.7,mounted and 3.05 or 2.05))
    if u.faction~="rus" and u.faction~="mongol" then
     local tint=C.Factions[u.faction].color
     for _,p in ipairs(m:GetDescendants()) do
      if p:IsA("BasePart") and (p.Name:find("deel") or p.Name:find("sash") or p.Name:find("saddlecloth")) then
       p.Color=p.Color:Lerp(tint,.73)
      end
     end
    end
    m.Name=id;m.Parent=self.unitRoot;self.units[id]=m
    local anchor=m["Selection bounds"]
    local gui=label(anchor,C.Units[u.kind].name,C.Palette.snow)
    gui.Name="Health";gui.MaxDistance=80
    gui.StudsOffsetWorldSpace=Vector3.new(0,mounted and 1.55 or 1.15,0);gui.Size=UDim2.fromOffset(56,16)
    local hp=gui:FindFirstChildWhichIsA("TextLabel")
    hp.Name="HP";hp.TextSize=10
    local bar=Instance.new("Frame");bar.Name="Bar";bar.BorderSizePixel=0;bar.BackgroundColor3=C.Factions[u.faction].color
    bar.Size=UDim2.fromScale(1,.16);bar.Position=UDim2.fromScale(0,.84);bar.Parent=hp
   elseif routes[id] or strikes[id] then self:animate(m,u,s,routes[id],strikes[id]) end
   m:SetAttribute("TileId",u.tile);m:SetAttribute("Faction",u.faction)
   m["Selection bounds"]:SetAttribute("TileId",u.tile)
   m:SetAttribute("HP",u.hp);m:SetAttribute("MaxHP",u.maxHp);m:SetAttribute("Kind",u.kind)
   local hp=m:FindFirstChild("Health",true).HP;hp.Text=unitBadge[u.kind].."  "..u.hp.."/"..u.maxHp
   hp.Bar.Size=UDim2.fromScale(u.hp/u.maxHp,.16)
  end
 end
 for _,id in ipairs(s.cityOrder) do
  local c=s.cities[id];local t=s.tiles[c.tile]
  local mark=c.owner..tostring(c.buildings.fortress)..tostring(c.buildings.farm)..tostring(c.buildings.lumber)
  if not self.cities[id] or self.cities[id].mark~=mark then
   if self.cities[id] then self.cities[id].model:Destroy() end
   local surface=self:surface(t)
   local base=CFrame.new(surface+cityOffset+Vector3.new(0,.48,0))
   local city
   if c.owner=="rus" then
    city=Art.rusSettlement(c.capital);city:ScaleTo(c.capital and 1.12 or 1.04);city:PivotTo(base)
    if c.buildings.fortress then
     for _,side in ipairs({-1,1}) do
      part(city,"Palisade",Vector3.new(.22,1.4,3.45),base*CFrame.new(side*1.95,.7,0),C.Palette.wood,Enum.Material.Wood)
     end
    end
   elseif c.capital and (c.owner=="byzantine" or c.owner=="seljuk" or c.owner=="khwarazm") then
    city=Art.stoneKeep(c.owner);city:PivotTo(base)
   else
    local name=c.buildings.fortress and "Mongol_Fortress" or c.capital and "Mongol_CapitalYurt" or "Mongol_Yurt"
    city=Art.place("Buildings",name,base,c.buildings.fortress and .44 or c.capital and .70 or .63)
   end
   if c.owner~="rus" and c.owner~="mongol" and c.owner~="neutral" then
    local tint=C.Factions[c.owner].color
    part(city,"Standard",Vector3.new(.085,2.9,.085),base*CFrame.new(-1.58,1.48,.78),C.Palette.wood,Enum.Material.Wood)
    part(city,"Civilization banner",Vector3.new(.68,.66,.09),base*CFrame.new(-1.25,2.4,.78),tint,Enum.Material.Fabric)
   end
   local bounds,size=city:GetBoundingBox()
   local footprint=math.max(size.X,size.Z)
   local maxFootprint=c.capital and 4.48 or 4.10
   if footprint>maxFootprint then
    city:ScaleTo(city:GetScale()*maxFootprint/footprint)
    bounds,size=city:GetBoundingBox()
   end
   local tint=c.owner=="neutral" and P.snow or C.Factions[c.owner].color
   local padSize=c.buildings.fortress and 4.30 or c.capital and 4.00 or 3.55
   local padDepth=c.buildings.fortress and 3.42 or 3.0
   part(city,"Settlement foundation",Vector3.new(padSize,.34,padDepth),
    base*CFrame.new(0,-.31,0),P.steel:Lerp(P.wood,.32))
   part(city,"Settlement frontage",Vector3.new(padSize,.17,.19),
    base*CFrame.new(0,-.12,padDepth/2-.10),tint)
   if c.buildings.fortress then
    for _,x in ipairs({-1,1}) do
     part(city,"Fortified gate pier",Vector3.new(.34,.85,.38),
      base*CFrame.new(x*1.94,.34,padDepth/2-.22),P.wood:Lerp(P.snow,.27))
    end
   end
   selectionBounds(city,bounds,size):SetAttribute("TileId",c.tile)
   city.Name=id;city.Parent=self.cityRoot
   local flagParent=part(city,"City marker",Vector3.new(.2,.2,.2),
    CFrame.new(base.Position.X,bounds.Position.Y+size.Y/2+.42,base.Position.Z),P.steel)
   flagParent.Transparency=1
   local nameplate=label(flagParent,(c.capital and "◆ " or "")..c.name,tint)
   nameplate.StudsOffsetWorldSpace=Vector3.zero
   nameplate.MaxDistance=c.capital and 145 or 96
   nameplate.Size=UDim2.fromOffset(c.capital and 114 or 96,19)
   if c.buildings.farm then
    local farm=surface+C.ConstructionSlots.farm.offset
    part(city,"Farm plot",Vector3.new(1.42,.16,1.32),CFrame.new(farm+Vector3.new(0,.08,0)),P.wood)
    for i=-1,1 do
     part(city,"Crop row",Vector3.new(.24,.19,1.02),CFrame.new(farm+Vector3.new(i*.36,.24,0)),P.steppe:Lerp(P.snow,.32))
    end
   end
   if c.buildings.lumber then
    local yard=surface+C.ConstructionSlots.lumber.offset
    part(city,"Timber yard",Vector3.new(1.44,.11,1.08),CFrame.new(yard+Vector3.new(0,.055,0)),P.wood)
    for i=-1,1 do
     local log=part(city,"Cut timber",Vector3.new(1.20,.29,.29),
      CFrame.new(yard+Vector3.new(0,.25,i*.30)),P.wood:Lerp(P.snow,.42))
     log.Shape=Enum.PartType.Cylinder
    end
   end
   self.cities[id]={model=city,mark=mark}
  end
 end
end
return R
