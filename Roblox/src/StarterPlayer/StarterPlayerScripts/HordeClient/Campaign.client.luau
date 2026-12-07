local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local Run=game:GetService("RunService")
local Tween=game:GetService("TweenService")
local Shared=game.ReplicatedStorage:WaitForChild("HordeShared")
local C=require(Shared.Config)
local skirmish=Shared:GetAttribute("FrontierSkirmish")==true
local B=require(Shared.Board)
local Economy=require(Shared.Economy)
local Combat=require(Shared.Combat)
local S=require(script.Parent.UISkin)
local Camera=require(script.Parent.CameraController)
local remote=Shared.Remotes:WaitForChild("Command")
local player=Players.LocalPlayer
local gui=Instance.new("ScreenGui")
gui.Name="HordeUI";gui.ResetOnSpawn=false;gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
gui.Parent=player:WaitForChild("PlayerGui")
local state,mode,save,inc=nil,"menu",false,nil
local selected,tileId,cityId
local pendingBuild
local legal,paths={},{}
local viewport,hover
local busy=false
local size=12
local setupFaction="mongol"
local seedText=""
local message="The eastern frontier awaits."
local openMenu,openGame,redraw,request,openPause,openResult
local activeLayers={}
local visuals=Instance.new("Folder");visuals.Name="HordeSelectionLocal";visuals.Parent=workspace
local effects=Instance.new("Folder");effects.Name="HordeEffectsLocal";effects.Parent=workspace
local fieldLabels={}
local function clear()
 for _,p in ipairs(activeLayers) do p:Destroy() end
 activeLayers={}
end
local function keep(p) table.insert(activeLayers,p);return p end
local function header(p,n,text,sz,pos)
 return S.label(p,n,text,sz,pos,{font=Enum.Font.GothamBold,size=18,color=S.Gold})
end
local banner
local function note(t)
 message=t or message
 if banner and banner.Parent then banner.Text=message end
end
local function tilePart(id)
 local world=workspace:FindFirstChild("HordeWorld")
 return world and world:FindFirstChild("Tiles") and world.Tiles:FindFirstChild(id)
end
local function slotAt(tile,kind)
 local slot=C.ConstructionSlots[kind]
 local surface=tile.Position+Vector3.new(0,tile.Size.Y/2,0)
 return surface+slot.offset,slot
end
local function worldText(anchor,text,color,offset,duration)
 local label=S.label(gui,"Field feedback",text,UDim2.fromOffset(180,26),UDim2.new(),{
  size=13,color=color,font=Enum.Font.GothamBold,
 })
 label.AnchorPoint=Vector2.new(.5,.5);label.ZIndex=2;label.Visible=false
 label.TextXAlignment=Enum.TextXAlignment.Center
 label.BackgroundColor3=S.Ink;label.BackgroundTransparency=.12;S.round(label,6)
 fieldLabels[label]={anchor=anchor,offset=offset,started=os.clock(),duration=duration}
end
Run.RenderStepped:Connect(function()
 for label,entry in pairs(fieldLabels) do
  local elapsed=os.clock()-entry.started
  if not entry.anchor.Parent or (entry.duration and elapsed>=entry.duration) then
   fieldLabels[label]=nil;label:Destroy()
  else
   local rise=entry.duration and elapsed/entry.duration*1.1 or 0
   local camera=workspace.CurrentCamera
   local point,visible=camera:WorldToScreenPoint(entry.anchor.Position+entry.offset+Vector3.new(0,rise,0))
   local width=camera.ViewportSize.X
   local boardEdge=width-math.clamp(width*.29,178,300)-12
   label.Position=UDim2.fromOffset(point.X,point.Y)
   label.Visible=mode=="game" and visible and point.Y>75 and point.X>=45 and point.X+90<boardEdge
  end
 end
end)
local function marker(parent,position,size,color)
 local part=Instance.new("Part")
 part.Name="Field marker";part.Anchored=true;part.CanCollide=false;part.CanTouch=false
 part.CanQuery=false;part.CastShadow=false;part.Material=Enum.Material.Neon
 part.Size=size;part.Position=position;part.Color=color;part.Transparency=.46;part.Parent=parent
 return part
end
local function hexOverlay(id,col,alpha,offset)
 local t=tilePart(id)
 if not t then return end
 local p=Instance.new("Part")
 p.Name="Preview "..id;p.Anchored=true
 p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth
 p.Shape=Enum.PartType.Cylinder
 p.Size=Vector3.new(.039,t.Size.X*.79,t.Size.X*.79)
 p.CFrame=(t.CFrame+Vector3.new(0,t.Size.Y/2+offset,0))*CFrame.Angles(0,0,math.pi/2)
 p.Color=col;p.Material=Enum.Material.Neon;p.Transparency=alpha
 p.CanQuery=false;p.CanTouch=false;p.CanCollide=false;p.CastShadow=false
 p.Parent=visuals
 return p
end
local function attackTarget(u,t)
 local target=t and t.unit and state.units[t.unit]
 if u and not cityId and u.faction==state.playerFaction and not u.attacked and target
    and target.faction~=u.faction and B.distance(state.tiles[u.tile],t)<=C.Units[u.kind].range then
  return target
 end
end
local function renderHighlights(pathEnd)
 visuals:ClearAllChildren()
 if not state or mode~="game" then return end
 if pendingBuild then
  local tile=tilePart(tileId)
  if tile then
   local position,slot=slotAt(tile,pendingBuild)
   hexOverlay(tileId,S.Gold,.77,.045)
   local ghost=marker(visuals,position+Vector3.new(0,slot.size.Y/2,0),slot.size,S.Gold)
   local border=Instance.new("SelectionBox")
   border.Adornee=ghost;border.Color3=S.Gold;border.LineThickness=.045;border.Parent=ghost
   worldText(ghost,C.Buildings[pendingBuild].name.." preview",S.Gold,Vector3.new(0,2.4,0))
  end
  return
 end
 if tileId then hexOverlay(tileId,S.Gold,.48,.041) end
 for id in pairs(legal) do hexOverlay(id,Color3.fromHex("77C9AB"),.76,.033) end
 if selected then
  local u=state.units[selected]
  if u then
   for id,other in pairs(state.units) do
    if attackTarget(u,state.tiles[other.tile]) then
     local hovered=pathEnd==other.tile
     local target=hexOverlay(other.tile,Color3.fromHex("DC6755"),hovered and .24 or .48,.046)
     if hovered and target then
      local result=Combat.calculate(state,u,other)
      worldText(target,"Attack  •  "..result.damage.." damage",Color3.fromHex("FFAB92"),Vector3.new(0,3.6,0))
     end
    end
   end
  end
 end
 if pathEnd and legal[pathEnd] then
  local from=pathEnd
  while from and legal[from] do hexOverlay(from,Color3.fromHex("A8EFBD"),.68,.061);from=paths[from] end
 end
end
local function worldTile(point)
 local w=workspace:FindFirstChild("HordeWorld")
 local f=w and w:FindFirstChild("Tiles")
 if not f then return end
 local cursor=point or UIS:GetMouseLocation()
 local ray=workspace.CurrentCamera:ViewportPointToRay(cursor.X,cursor.Y)
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={f,w:FindFirstChild("Armies"),w:FindFirstChild("Settlements")}
 local hit=workspace:Raycast(ray.Origin,ray.Direction*2500,params)
 if hit then
  local parent=hit.Instance.Parent
  local group=parent and parent.Parent
  local picked=group and (group.Name=="Armies" or group.Name=="Settlements") and parent.Name
  return hit.Instance:GetAttribute("TileId"),picked,group and group.Name
 end
end
local function focus(id)
 if not state or not id then return end
 local t=state.tiles[id]
 if t then Camera.focus(B.position(t.q,t.r)) end
end
local function flash(events)
 local shown={}
 for i=#(events or {}),1,-1 do
  local e=events[i]
  if not shown[e.tile] and (e.kind=="attack" or e.kind=="capture" or e.kind=="recruit" or e.kind=="build") then
   local t=tilePart(e.tile)
   if t then
    shown[e.tile]=true
    local position=t.Position+Vector3.new(0,t.Size.Y/2,0)
    local color,text=S.Gold,"Settlement captured"
    if e.kind=="attack" then
     color=Color3.fromHex("FFAB92")
     text="−"..e.damage.." HP"..(e.defeated and "  •  Defeated" or e.result.retreated and "  •  Retreat" or "")
    elseif e.kind=="build" then
     position=slotAt(t,e.building)
     text=C.Buildings[e.building].name.." completed"
    elseif e.kind=="recruit" then
     local u=state.units[e.unit]
     text=u and C.Units[u.kind].name.." recruited" or "Unit recruited"
    end
    local pulse=marker(effects,position+Vector3.new(0,.11,0),Vector3.new(.06,1.6,1.6),color)
    pulse.Shape=Enum.PartType.Cylinder;pulse.CFrame*=CFrame.Angles(0,0,math.pi/2)
    worldText(pulse,text,color,Vector3.new(0,3.4,0),2.1)
    Tween:Create(pulse,TweenInfo.new(.65,Enum.EasingStyle.Quad),{Size=Vector3.new(.06,4.3,4.3),Transparency=1}):Play()
    task.delay(2.15,function() pulse:Destroy() end)
   end
  end
 end
end
request=function(action,data)
 if busy then return end
 busy=true
 data=data or {};data.action=action
 if state and action~="start" and action~="continue" and action~="status" then
  data.matchId=state.matchId;data.turn=state.turn
 end
 if action=="end" then note("Rus is taking its turn…") end
 local ok,r=pcall(function() return remote:InvokeServer(data) end)
 busy=false
 if not ok or not r then note("Server unavailable. Try again.");return false end
 state=r.state;save=r.hasSave;inc=r.income
 if r.message then note(r.message) end
 if state and state.result and action~="status" then openResult();return r.ok end
 if r.ok and (action=="start" or action=="continue") then
  pendingBuild=nil;selected=nil;cityId="sarai";tileId=state.cities.sarai.tile
  Camera.configure(state.size,B.position(state.tiles[tileId].q,state.tiles[tileId].r))
  openGame()
 elseif mode=="game" and state then
  if selected and not state.units[selected] then selected=nil end
  if selected and r.ok and not cityId then tileId=state.units[selected].tile end
  redraw()
  if r.ok then
   if action=="recruit" or action=="attack" then
    for _,event in ipairs(state.events) do
     if event.kind==action then focus(event.tile);break end
    end
   end
   flash(state.events)
  end
 elseif mode=="pause" and action=="save" and r.ok then
  openPause()
 end
 return r.ok
end
local function background(name)
 local bg=keep(S.frame(gui,name,UDim2.fromScale(1,1),UDim2.new(),S.Ink))
 local blend=Instance.new("UIGradient")
 blend.Color=ColorSequence.new(Color3.fromHex("182639"),Color3.fromHex("536841"));blend.Rotation=32;blend.Parent=bg
 return bg
end
local function card(parent,name,w,h)
 local c=S.frame(parent,name,UDim2.new(.93,0,.91,0),UDim2.fromScale(.5,.5),S.Panel)
 c.AnchorPoint=Vector2.new(.5,.5)
 local max=Instance.new("UISizeConstraint");max.MaxSize=Vector2.new(w,h);max.MinSize=Vector2.new(310,240);max.Parent=c
 S.round(c,14);S.stroke(c,S.Gold,.62)
 return c
end
openMenu=function(setup)
 message="";hover=nil
 mode=setup and "setup" or "menu";Camera.pause(true);visuals:ClearAllChildren();clear()
 local bg=background("FrontEnd")
 local panel=card(bg,"Campaign Setup",setup and 720 or 565,setup and (skirmish and 540 or 390) or 395)
 local footer=panel
 if setup then
  local body=Instance.new("ScrollingFrame");body.Name="Options";body.Size=UDim2.new(1,0,1,-59)
  body.BackgroundTransparency=1;body.BorderSizePixel=0;body.ScrollBarThickness=4
  body.CanvasSize=UDim2.fromOffset(0,skirmish and 422 or 300);body.Parent=panel;panel=body
 end
 local mapOffset=skirmish and 120 or 0
 local pad=22
 local hero=header(panel,"Brand","HORDE  /  STEPPE & STEEL",UDim2.new(1,-2*pad,0,35),UDim2.fromOffset(pad,18))
 hero.TextSize=setup and 25 or 28
 hero.TextScaled=true
 local titleLimit=Instance.new("UITextSizeConstraint");titleLimit.MaxTextSize=28;titleLimit.Parent=hero
 S.label(panel,"Subtitle",setup and "CAMPAIGN SETUP" or (skirmish and "FRONTIER SKIRMISH" or "THE EASTERN FRONTIER"),UDim2.new(1,-2*pad,0,28),UDim2.fromOffset(pad,55),{size=13,color=S.Muted})
 if not setup then
  S.label(panel,"Introduction","Lead your civilization, claim the river crossings, and take Novgorod in an original turn-based campaign.",UDim2.new(1,-2*pad,0,57),UDim2.fromOffset(pad,86),{size=16,color=S.Text,wrap=true})
  S.button(panel,"NewGame","New campaign",UDim2.new(1,-2*pad,0,45),UDim2.fromOffset(pad,159),function() setupFaction="mongol";seedText="";openMenu(true) end,true,true)
  S.button(panel,"Continue","Continue checkpoint",UDim2.new(1,-2*pad,0,42),UDim2.fromOffset(pad,214),function() request("continue") end,save)
  S.label(panel,"CheckpointNote","Checkpoints remain available in the current server session.",UDim2.new(1,-2*pad,0,38),UDim2.fromOffset(pad,260),{size=13,color=S.Muted,wrap=true})
  banner=S.label(panel,"Message",message,UDim2.new(1,-2*pad,0,44),UDim2.fromOffset(pad,310),{size=13,color=S.Gold,wrap=true})
  return
 end
 for i,id in ipairs(skirmish and C.FactionOrder or {"mongol","rus"}) do
  local fact=C.Factions[id]
  local x=(i-1)%2;local y=math.floor((i-1)/2)
  local pick=S.frame(panel,"Faction "..id,UDim2.new(.5,-29,0,64),UDim2.new(x*.5,x==0 and pad or 7,0,88+y*68),id==setupFaction and S.Tile or Color3.fromHex("273746"))
  S.round(pick,7)
  if id==setupFaction then S.stroke(pick,S.Gold,.25) end
  local stripe=S.frame(pick,"Faction accent",UDim2.fromOffset(4,39),UDim2.fromOffset(2,12),fact.color);S.round(stripe,2)
  S.label(pick,"Civilization",fact.name,UDim2.new(1,-24,0,23),UDim2.fromOffset(12,3),{font=Enum.Font.GothamBold,size=14,color=id==setupFaction and S.Gold or S.Text})
  S.label(pick,"Status",id=="rus" and "AI opponent" or id==setupFaction and "Selected" or "Playable",UDim2.new(1,-24,0,16),UDim2.fromOffset(12,24),{size=11,color=S.Muted})
  local profile=C.SkirmishFactions[id]
  local description=skirmish and profile and table.concat({C.Units[profile.units[1]].name,C.Units[profile.units[2]].name,C.Units[profile.units[3]].name},", ") or fact.description
  S.label(pick,"Description",description,UDim2.new(1,-26,0,24),UDim2.fromOffset(12,38),{size=11,color=S.Text,wrap=true})
  if id~="rus" then
   local choose=Instance.new("TextButton");choose.Name="Select";choose.BackgroundTransparency=1;choose.Text="";choose.Size=UDim2.fromScale(1,1);choose.Parent=pick
   choose.Activated:Connect(function() setupFaction=id;openMenu(true) end)
  end
 end
 S.label(panel,"MapSize","MAP SIZE",UDim2.fromOffset(106,27),UDim2.fromOffset(pad,184+mapOffset),{size=13,color=S.Muted})
 for i,n in ipairs({12,14,16}) do
  S.button(panel,"Map"..n,n.." × "..n,UDim2.new(.211,-13,0,34),UDim2.new((i-1)*.217, pad,0,215+mapOffset),function() size=n;openMenu(true) end,true,size==n)
 end
 local seed=Instance.new("TextBox");seed.Name="Seed";seed.PlaceholderText="Random seed";seed.Text=seedText;seed.ClearTextOnFocus=false
 seed.Font=Enum.Font.Gotham;seed.TextSize=13;seed.TextColor3=S.Text;seed.PlaceholderColor3=S.Muted;seed.BackgroundColor3=S.Ink
 seed.Size=UDim2.new(.32,-24,0,34);seed.Position=UDim2.new(.675,0,0,215+mapOffset);seed.Parent=panel;S.round(seed,6)
 seed:GetPropertyChangedSignal("Text"):Connect(function() seedText=seed.Text end)
 S.button(footer,"Back","Back",UDim2.new(.30,-pad,0,42),UDim2.new(0,pad,1,-51),function() openMenu(false) end)
 S.button(footer,"Start","Start campaign",UDim2.new(.67,-pad,0,42),UDim2.new(.31,0,1,-51),function()
  request("start",{size=size,faction=setupFaction,seed=tonumber(seed.Text)})
 end,true,true)
 banner=S.label(panel,"Message",message,UDim2.new(1,-2*pad,0,35),UDim2.fromOffset(pad,256+mapOffset),{size=13,color=S.Gold,wrap=true})
end
local top,context,side,feed,commandStrip
local function selectArmy(u)
 pendingBuild=nil;cityId=nil;tileId=u.tile;selected=u.id
 context.CanvasPosition=Vector2.zero
end
local function nextArmy()
 local order=state.unitOrder
 local start=table.find(order,selected) or 0
 for n=1,#order do
  local u=state.units[order[(start+n-1)%#order+1]]
  if u and u.faction==state.playerFaction and (u.mp>0 or not u.attacked) then
   selectArmy(u);focus(u.tile);redraw()
   return
  end
 end
 note("No armies have orders remaining this turn.")
end
local function unitPanel(scroller,t,u)
 local d=C.Units[u.kind]
 header(scroller,"Title",d.name,UDim2.new(1,-7,0,29))
 S.label(scroller,"Faction",C.Factions[u.faction].name,UDim2.new(1,-7,0,21),nil,{size=13,color=S.Muted})
 local text=string.format("Health  %d / %d\nMove  %d    •    Range  %d\nAttack  %d    •    Defense  %d\n%s",u.hp,u.maxHp,u.mp,d.range,d.attack,d.defense,u.attacked and "Attack spent" or "Attack ready")
 S.label(scroller,"UnitStats",text,UDim2.new(1,-7,0,88),nil,{size=15,wrap=true})
 S.label(scroller,"Hint",u.faction==state.playerFaction and "Teal tiles are reachable. Red tiles contain targets in range." or "Enemy army. Select one of your units to issue orders.",UDim2.new(1,-7,0,58),nil,{size=13,color=S.Muted,wrap=true})
 if t.city then S.button(scroller,"CityDetails","Inspect "..state.cities[t.city].name,UDim2.new(1,-6,0,34),nil,function() cityId=t.city;redraw() end) end
end
local function cityPanel(scroller,c,t)
 header(scroller,"CityName",c.name,UDim2.new(1,-7,0,30))
 S.label(scroller,"Owner",c.owner=="neutral" and "Neutral settlement" or C.Factions[c.owner].name,UDim2.new(1,-7,0,21),nil,{size=13,color=S.Muted})
 local def=Combat.cityDefense(c)
 local gold=c.owner=="neutral" and 0 or c.capital and 6 or 4
 local food=c.owner=="neutral" and 0 or 4+(c.buildings.farm and 4 or 0)
 local wood=c.owner=="neutral" and 0 or 3+(c.buildings.lumber and 4 or 0)
 local garrison=t.unit and C.Units[state.units[t.unit].kind].name or "Open"
 local detail=string.format("City yield: %d gold / %d food / %d wood\nDefense +%d  ·  Garrison: %s",gold,food,wood,def,garrison)
 S.label(scroller,"CityStats",detail,UDim2.new(1,-7,0,54),nil,{size=13,color=S.Text,wrap=true})
 if pendingBuild then
  local kind=pendingBuild
  local d=C.Buildings[kind]
  local slot=C.ConstructionSlots[kind]
  header(scroller,"BuildPreview",d.name,UDim2.new(1,-7,0,26))
  S.label(scroller,"BuildSite",slot.label.."  •  "..c.name.."\n"..S.cost(d.cost),UDim2.new(1,-7,0,46),nil,{size=13,wrap=true})
  S.button(scroller,"ConfirmBuild","Build "..d.name,UDim2.new(1,-5,0,37),nil,function()
   if busy or pendingBuild~=kind then return end
   pendingBuild=nil
   request("build",{city=c.id,kind=kind})
   redraw()
  end,true,true)
  S.button(scroller,"CancelBuild","Cancel preview",UDim2.new(1,-5,0,34),nil,function() pendingBuild=nil;redraw() end)
  return
 end
 if t.unit then
  S.button(scroller,"SelectGarrison","Select "..garrison,UDim2.new(1,-5,0,34),nil,function()
   selectArmy(state.units[t.unit]);redraw()
  end)
 end
 if c.owner==state.playerFaction then
  header(scroller,"RecruitTitle",c.recruited==state.turn and "RECRUITED THIS TURN" or "RECRUIT",UDim2.new(1,-7,0,25)).TextSize=13
  for _,k in ipairs(C.UnitOrder) do
   local d=C.Units[k]
   local enabled,reason=Economy.eligible(state,state.playerFaction,c.id,k,"recruit")
   S.button(scroller,"Recruit_"..k,d.name.."  ·  "..S.cost(d.cost),UDim2.new(1,-5,0,34),nil,function() request("recruit",{city=c.id,kind=k}) end,
   enabled)
   if not enabled then S.label(scroller,"RecruitReason_"..k,reason,UDim2.new(1,-7,0,32),nil,{size=12,color=S.Muted,wrap=true}) end
  end
  header(scroller,"BuildTitle","CONSTRUCT",UDim2.new(1,-7,0,25)).TextSize=13
  for _,k in ipairs(C.BuildingOrder) do
   local d=C.Buildings[k]
   local enabled,reason=Economy.eligible(state,state.playerFaction,c.id,k,"build")
   S.button(scroller,"Build_"..k,d.name.."  ·  "..(c.buildings[k] and "Completed" or S.cost(d.cost)),UDim2.new(1,-5,0,34),nil,function()
    pendingBuild=k;context.CanvasPosition=Vector2.zero;focus(c.tile);redraw()
   end,
   enabled)
   if not enabled then S.label(scroller,"BuildReason_"..k,reason,UDim2.new(1,-7,0,32),nil,{size=12,color=S.Muted,wrap=true}) end
  end
 else
  S.label(scroller,"Conquest","Clear the garrison and move onto the tile to capture it.",UDim2.new(1,-7,0,55),nil,{size=13,color=S.Muted,wrap=true})
 end
end
redraw=function()
 if mode~="game" or not state then return end
 top:ClearAllChildren()
 local terr=0
 for _,t in pairs(state.tiles) do if t.owner==state.playerFaction then terr+=1 end end
 local res=state.resources[state.playerFaction]
 header(top,"Faction",string.upper(C.Factions[state.playerFaction].name),UDim2.new(.35,-5,0,24),UDim2.fromOffset(13,4)).TextSize=14
 S.label(top,"Territory","Turn "..state.turn.."   •   "..terr.." holdings",UDim2.new(.36,-5,0,20),UDim2.fromOffset(13,27),{size=12,color=S.Muted})
 local purse=string.format("Gold  %d     Food  %d     Wood  %d",res.gold,res.food,res.wood)
 if inc then purse=string.format("Gold %d (+%d)    Food %d (+%d)    Wood %d (+%d)",res.gold,inc.gold,res.food,inc.food,res.wood,inc.wood) end
 S.label(top,"Resources",purse,UDim2.new(.54,0,1,0),UDim2.new(.30,0,0,0),{size=14,color=S.Text,wrap=true})
 S.button(top,"Menu","Menu",UDim2.fromOffset(63,34),UDim2.new(1,-72,0,10),openPause)
 commandStrip:ClearAllChildren()
 S.button(commandStrip,"EndTurn","End turn",UDim2.new(1,-10,0,40),UDim2.fromOffset(5,4),function() request("end") end,not pendingBuild,true)
 S.button(commandStrip,"NextArmy","Next army  [Tab]",UDim2.new(.62,-7,0,29),UDim2.fromOffset(5,49),nextArmy,not pendingBuild)
 S.button(commandStrip,"Focus","Focus  [F]",UDim2.new(.38,-7,0,29),UDim2.new(.62,2,0,49),function() focus(tileId) end,tileId~=nil)
 context:ClearAllChildren();S.list(context,6)
 local t=tileId and state.tiles[tileId]
 local u=selected and state.units[selected]
 if cityId and state.cities[cityId] then
  local c=state.cities[cityId];cityPanel(context,c,state.tiles[c.tile])
 elseif u and t then unitPanel(context,t,u)
 elseif t then
  header(context,"Tile",t.terrain,UDim2.new(1,-7,0,30))
  local inf=C.Terrain[t.terrain]
  local detail=(t.owner=="neutral" and "Neutral territory" or C.Factions[t.owner].name).."\n"..(inf.move<99 and ("Movement cost: "..inf.move) or "Impassable")
  if inf.resource then detail..="\nResource: "..inf.resource end
  S.label(context,"TileInfo",detail,UDim2.new(1,-7,0,72),nil,{size=14,wrap=true})
 else
  header(context,"Orders","FIELD ORDERS",UDim2.new(1,-7,0,28))
  S.label(context,"StartHint","Click an army or settlement. Take Novgorod to win. Use labeled fords or the bridge.",UDim2.new(1,-7,0,89),nil,{size=14,wrap=true})
 end
 for i=#state.events,1,-1 do
  local event=state.events[i]
  if event.kind=="attack" and not pendingBuild then
   S.label(context,"CombatReport",event.text,UDim2.new(1,-7,0,72),nil,{size=13,color=S.Gold,wrap=true})
   break
  end
 end
 legal,paths={},{}
 if u and u.faction==state.playerFaction and not cityId then legal,paths=B.moveRange(state,u) end
 renderHighlights(hover)
end
openGame=function()
 mode="game";Camera.pause(false);clear()
 top=keep(S.frame(gui,"HordeHUD",UDim2.new(1,-24,0,56),UDim2.fromOffset(12,9),S.Ink));S.round(top,9)
 side=keep(S.frame(gui,"CampaignContext",UDim2.new(.29,0,1,-88),UDim2.new(1,-12,0,76),S.Ink))
 side.AnchorPoint=Vector2.new(1,0);S.round(side,9)
 local limits=Instance.new("UISizeConstraint");limits.MaxSize=Vector2.new(300,1600);limits.MinSize=Vector2.new(178,0);limits.Parent=side
 context=Instance.new("ScrollingFrame");context.Name="Details";context.Size=UDim2.new(1,-20,1,-107)
 context.Position=UDim2.fromOffset(12,10);context.BackgroundTransparency=1;context.BorderSizePixel=0;context.ScrollBarThickness=4
 context.CanvasSize=UDim2.new();context.AutomaticCanvasSize=Enum.AutomaticSize.Y;context.Parent=side
 commandStrip=S.frame(side,"CommandStrip",UDim2.new(1,-12,0,83),UDim2.new(0,6,1,-88),S.Ink)
 feed=keep(S.frame(gui,"CampaignFeed",UDim2.new(.68,-18,0,54),UDim2.new(0,12,1,-61),S.Ink));S.round(feed,8)
 banner=S.label(feed,"Message",message,UDim2.new(1,-20,0,29),UDim2.fromOffset(10,2),{size=13,color=S.Gold,wrap=true})
 S.label(feed,"Controls","Your color: allied border · Snow: Rus · FORD / BRIDGE: river crossings",UDim2.new(1,-20,0,19),UDim2.fromOffset(10,32),{size=11,color=S.Muted,wrap=true})
 redraw()
 task.delay(.35,function() if mode=="game" then renderHighlights() end end)
end
openPause=function()
 pendingBuild=nil
 mode="pause";Camera.pause(true);visuals:ClearAllChildren();clear()
 local bg=background("Pause")
 local p=card(bg,"Paused",430,365)
 header(p,"Title","CAMPAIGN PAUSED",UDim2.new(1,-40,0,45),UDim2.fromOffset(20,14))
 banner=S.label(p,"Message",message,UDim2.new(1,-40,0,48),UDim2.fromOffset(20,54),{size=14,color=S.Muted,wrap=true})
 for i,a in ipairs({
  {"Resume","Resume campaign",openGame,true},
  {"Save","Save session checkpoint",function() request("save") end,true},
  {"Restore","Restore session checkpoint",function() request("continue") end,save},
  {"MainMenu","Main menu",function() openMenu(false) end,true},
 }) do S.button(p,a[1],a[2],UDim2.new(1,-40,0,43),UDim2.fromOffset(20,109+(i-1)*55),a[3],a[4],i==1) end
end
openResult=function()
 mode="result";Camera.pause(true);visuals:ClearAllChildren();clear()
 local bg=background("Result")
 local p=card(bg,"Campaign Result",480,350)
 local win=state.result==state.playerFaction
 header(p,"Outcome",win and "VICTORY  /  NOVGOROD FALLS" or "DEFEAT  /  "..string.upper(state.cities.sarai.name).." HAS FALLEN",UDim2.new(1,-40,0,61),UDim2.fromOffset(20,14))
 S.label(p,"Stats",string.format("Turns completed: %d\nEnemy armies routed: %d\nSettlements captured: %d\nUnits recruited: %d",state.turn,state.stats.kills[state.playerFaction],state.stats.captures[state.playerFaction],state.stats.recruits[state.playerFaction]),UDim2.new(1,-40,0,111),UDim2.fromOffset(20,80),{size=16,wrap=true})
 S.button(p,"Restart","Restart same map",UDim2.new(1,-40,0,44),UDim2.fromOffset(20,206),function() request("start",{size=state.size,faction=state.playerFaction,seed=state.seed}) end,true,true)
 S.button(p,"NewGame","Return to main menu",UDim2.new(1,-40,0,44),UDim2.fromOffset(20,263),function() openMenu(false) end)
end
local function mapSelect(id,picked,group)
 if pendingBuild then return end
 local t=state.tiles[id]
 if not t then return end
 local u=selected and state.units[selected]
 if u and u.faction==state.playerFaction and not cityId and id~=u.tile then
  local target=t.unit and state.units[t.unit]
  if attackTarget(u,t) and group~="Settlements" then
   request("attack",{unit=u.id,target=target.id});return
  elseif legal[id] and group~="Settlements" then request("move",{unit=u.id,tile=id});return end
 end
 if group=="Armies" and state.units[picked] then
  selectArmy(state.units[picked])
 elseif group=="Settlements" and t.city then
  tileId=id;cityId=t.city;selected=nil
 elseif id==tileId and t.city and not cityId then
  cityId=t.city;selected=nil
 elseif id==tileId and cityId and t.unit then cityId=nil;selected=t.unit
 else
  tileId=id;selected=t.unit;cityId=not t.unit and t.city or nil
 end
 redraw()
end
UIS.InputBegan:Connect(function(inp,processed)
 if UIS:GetFocusedTextBox() then return end
 if (inp.KeyCode==Enum.KeyCode.Escape or inp.KeyCode==Enum.KeyCode.P) and not busy then
  if pendingBuild then pendingBuild=nil;redraw();return end
  if mode=="game" then openPause() elseif mode=="pause" then openGame() end
  return
 end
 if processed or mode~="game" or busy or not state then return end
 if inp.KeyCode==Enum.KeyCode.Tab and not pendingBuild then nextArmy();return end
 if inp.KeyCode==Enum.KeyCode.F then focus(tileId);return end
 if inp.UserInputType==Enum.UserInputType.MouseButton1 then
  local id,picked,group=worldTile()
  if id then mapSelect(id,picked,group) end
 end
end)
UIS.TouchTap:Connect(function(points,processed)
 if processed or busy or mode~="game" or not state then return end
 local id,picked,group=worldTile(points[1])
 if id then mapSelect(id,picked,group) end
end)
local elapsed=0
Run.Heartbeat:Connect(function(dt)
 if mode~="game" or pendingBuild then return end
 elapsed+=dt
 if elapsed<.09 then return end
 elapsed=0
 local id=worldTile()
 if id~=hover then hover=id;renderHighlights(hover) end
end)
Camera.start()
request("status")
openMenu(false)
