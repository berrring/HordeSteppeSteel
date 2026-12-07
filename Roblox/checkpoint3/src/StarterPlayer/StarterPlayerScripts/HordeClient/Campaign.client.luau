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
local Atlas=require(script.Parent.AtlasUI)
local Front=require(script.Parent.FrontEndUI)
local Camera=require(script.Parent.CameraController)
local Scenery=require(script.Parent.Scenery)
local remote=Shared.Remotes:WaitForChild("Command")
local player=Players.LocalPlayer
game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Chat,false)
local gui=Instance.new("ScreenGui")
gui.Name="HordeUI";gui.ResetOnSpawn=false;gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
gui.Parent=player:WaitForChild("PlayerGui")
local backdrop=Instance.new("ScreenGui")
backdrop.Name="HordeFrontBackdrop"
backdrop.ScreenInsets=Enum.ScreenInsets.None
backdrop.DisplayOrder=-1
backdrop.ResetOnSpawn=false
backdrop.Parent=gui.Parent
S.frame(backdrop,"Canvas",UDim2.fromScale(1,1),nil,S.Ink)
local state,mode,save,inc=nil,"menu",false,nil
local selected,tileId,cityId
local pendingBuild
local groupSelection={}
local cityTab
local tutorialStep=0
local view
local dockHeight=0
local tutorialCopy={
 "Select a gold army on the map, or tap Next.",
 "Choose a teal tile to move your army.",
 "End the turn and watch the Rus respond.",
 "You’re ready. Use a river crossing and capture Novgorod.",
}
local legal,paths={},{}
local hover
local busy=false
local size=12
local setupFaction="mongol"
local seedText=""
local message="The eastern frontier awaits."
local openMenu,openGame,redraw,request,openPause,openResult
local activeLayers={}
local visuals=Instance.new("Folder");visuals.Name="HordeSelectionLocal";visuals.Parent=workspace
local cursors=Instance.new("Folder");cursors.Name="HordeHoverLocal";cursors.Parent=workspace
local overlays,usedOverlays,overlayPool={},{},{}
local attackTiles={}
local previewLabel
local effects=Instance.new("Folder");effects.Name="HordeEffectsLocal";effects.Parent=workspace
local fieldLabels={}
local function clear()
 for _,p in ipairs(activeLayers) do p:Destroy() end
 activeLayers={}
end
local function keep(p) table.insert(activeLayers,p);return p end
local banner
local function note(t)
 message=t or message
 if mode=="game" and view then Atlas.status(view,message)
 elseif banner and banner.Parent then banner.Text=message end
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
 return label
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
   local boardBottom=gui.AbsoluteSize.Y-dockHeight-42
   label.Position=UDim2.fromOffset(point.X,point.Y)
   label.Visible=mode=="game" and visible and point.Y>52 and point.Y<boardBottom and point.X>=80 and point.X+80<width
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
local function clearPreviewLabel()
 if not previewLabel then return end
 fieldLabels[previewLabel]=nil
 previewLabel:Destroy()
 previewLabel=nil
end
local function resetOverlays()
 for key,p in pairs(overlays) do
  p.Parent=nil
  table.insert(overlayPool,p)
  overlays[key]=nil
 end
 cursors:ClearAllChildren()
 clearPreviewLabel()
 table.clear(attackTiles)
end
local function hexOverlay(id,col,alpha,offset,role)
 local t=tilePart(id)
 if not t then return end
 local key=role..":"..id
 local p=overlays[key]
 usedOverlays[key]=true
 if not p then
  p=table.remove(overlayPool)
  if not p then
   p=Instance.new("Part")
   p.Anchored=true
   p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth
   p.Shape=Enum.PartType.Cylinder;p.Material=Enum.Material.Neon
   p.CanQuery=false;p.CanTouch=false;p.CanCollide=false;p.CastShadow=false
  end
  p.Name="Preview "..id
  p.Size=Vector3.new(.039,t.Size.X*.79,t.Size.X*.79)
  p.CFrame=(t.CFrame+Vector3.new(0,t.Size.Y/2+offset,0))*CFrame.Angles(0,0,math.pi/2)
  p.Color=col;p.Transparency=alpha
  p.Parent=visuals
  overlays[key]=p
 end
 return p
end
local function attackTarget(u,t)
 local target=t and t.unit and state.units[t.unit]
 if u and not cityId and u.faction==state.playerFaction and not u.attacked and target
    and target.faction~=u.faction and B.distance(state.tiles[u.tile],t)<=C.Units[u.kind].range then
  return target
 end
end
local function renderHover(pathEnd)
 debug.profilebegin("Horde/Hover preview")
 clearPreviewLabel()
 for key in pairs(usedOverlays) do if key:sub(1,5)=="path:" then usedOverlays[key]=nil end end
 local target=attackTiles[pathEnd]
 for _,record in pairs(attackTiles) do
  record.part.Transparency=record==target and .24 or .48
 end
 if target then
  local result=Combat.calculate(state,state.units[selected],target.unit)
  previewLabel=worldText(target.part,"Attack  •  "..result.damage.." damage",Color3.fromHex("FFAB92"),Vector3.new(0,3.6,0))
 end
 if pathEnd and legal[pathEnd] then
  local from=pathEnd
  while from and legal[from] do hexOverlay(from,Color3.fromHex("A8EFBD"),.68,.061,"path");from=paths[from] end
 end
 for key,p in pairs(overlays) do
  if not usedOverlays[key] then p.Parent=nil;table.insert(overlayPool,p);overlays[key]=nil end
 end
 debug.profileend()
end
local function renderHighlights(pathEnd)
 table.clear(usedOverlays)
 table.clear(attackTiles)
 cursors:ClearAllChildren()
 if not state or mode~="game" then resetOverlays();return end
 if pendingBuild then
  local tile=tilePart(tileId)
  if tile then
   local position,slot=slotAt(tile,pendingBuild)
   hexOverlay(tileId,S.Gold,.77,.045,"build")
   local ghost=marker(cursors,position+Vector3.new(0,slot.size.Y/2,0),slot.size,S.Gold)
   local border=Instance.new("SelectionBox")
   border.Adornee=ghost;border.Color3=S.Gold;border.LineThickness=.045;border.Parent=ghost
   renderHover(nil)
   previewLabel=worldText(ghost,C.Buildings[pendingBuild].name.." preview",S.Gold,Vector3.new(0,2.4,0))
   return
  end
  renderHover(nil)
  return
 end
 if tileId then hexOverlay(tileId,S.Gold,.48,.041,"selected") end
 for id in pairs(groupSelection) do
  local member=state.units[id]
  if member and id~=selected then hexOverlay(member.tile,S.Gold,.73,.043,"group") end
 end
 for id in pairs(legal) do hexOverlay(id,Color3.fromHex("77C9AB"),.76,.033,"move") end
 if selected then
  local u=state.units[selected]
  if u then
   for id,other in pairs(state.units) do
    if attackTarget(u,state.tiles[other.tile]) then
     local target=hexOverlay(other.tile,Color3.fromHex("DC6755"),.48,.046,"attack")
     if target then attackTiles[other.tile]={part=target,unit=other} end
    end
   end
  end
 end
 renderHover(pathEnd)
end
local rayWorld,rayFilter
local function worldTile(point)
 local w=workspace:FindFirstChild("HordeWorld")
 local f=w and w:FindFirstChild("Tiles")
 if not f then return end
 local cursor=point or UIS:GetMouseLocation()
 local ray=workspace.CurrentCamera:ViewportPointToRay(cursor.X,cursor.Y)
 if rayWorld~=w then
  rayWorld=w;rayFilter=RaycastParams.new()
  rayFilter.FilterType=Enum.RaycastFilterType.Include
  rayFilter.FilterDescendantsInstances={f,w:FindFirstChild("Armies"),w:FindFirstChild("Settlements")}
 end
 local hit=workspace:Raycast(ray.Origin,ray.Direction*2500,rayFilter)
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
     local origin=tilePart(e.from)
     if origin and e.result.range>1 then
      local start=origin.Position+Vector3.new(0,origin.Size.Y/2+2.2,0)
      local finish=position+Vector3.new(0,1.2,0)
      local trail=marker(effects,start,Vector3.new(.11,.11,.74),S.Gold)
      trail.CFrame=CFrame.lookAt(start,finish);trail.Transparency=.05
      Tween:Create(trail,TweenInfo.new(.24,Enum.EasingStyle.Linear),{Position=finish}):Play()
      task.delay(.25,function() trail:Destroy() end)
     end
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
  resetOverlays()
  table.clear(groupSelection)
  tutorialStep=action=="start" and 1 or 0
  pendingBuild=nil;cityTab=nil;selected=nil;cityId=state.playerCapital;tileId=state.cities[cityId].tile
  Camera.configure(state.size,B.position(state.tiles[tileId].q,state.tiles[tileId].r))
  openGame()
 elseif mode=="game" and state then
  if selected and not state.units[selected] then selected=nil end
  for id in pairs(groupSelection) do if not state.units[id] then groupSelection[id]=nil end end
  if selected and r.ok and not cityId then tileId=state.units[selected].tile end
  if r.ok and action=="move" and tutorialStep==2 then tutorialStep=3 end
  if r.ok and action=="end" and tutorialStep>0 then tutorialStep=tutorialStep==3 and 4 or 0 end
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
openMenu=function(setup,restoring)
 if not restoring then message="" end
 hover=nil
 mode=setup and "setup" or "menu"
 backdrop.Enabled=true
 Camera.pause(true)
 resetOverlays()
 clear()
 local bg
 bg,banner=Front.menu(gui,{
  setup=setup,save=save,skirmish=skirmish,faction=setupFaction,size=size,seed=seedText,
  newGame=function() setupFaction="mongol";seedText="";openMenu(true) end,
  continue=function() request("continue") end,
  factionChanged=function(id) setupFaction=id;openMenu(true) end,
  sizeChanged=function(n)
   size=n
   local scroll=bg["Campaign Setup"].Options.CanvasPosition
   openMenu(true)
   gui.FrontEnd["Campaign Setup"].Options.CanvasPosition=scroll
  end,
  seedChanged=function(value) seedText=value end,
  start=function(seed) request("start",{size=size,faction=setupFaction,seed=seed}) end,
  back=function() openMenu(false) end,
 })
 keep(bg)
 if message~="" then banner.Text=message end
end
local function selectArmy(u)
 pendingBuild=nil;cityTab=nil;cityId=nil;tileId=u.tile;selected=u.id
 if tutorialStep==1 and u.faction==state.playerFaction then tutorialStep=2 end
end
local function countGroup()
 local count=0
 for _ in pairs(groupSelection) do count+=1 end
 return count
end
local function selectAll()
 table.clear(groupSelection)
 for _,id in ipairs(state.unitOrder) do
  local u=state.units[id]
  if u and u.faction==state.playerFaction then groupSelection[id]=true end
 end
 if not groupSelection[selected] then
  for _,id in ipairs(state.unitOrder) do
   if groupSelection[id] then selectArmy(state.units[id]);focus(tileId);break end
  end
 end
 redraw()
end
local function nextArmy()
 local order=state.unitOrder
 local start=table.find(order,selected) or 0
 for n=1,#order do
  local u=state.units[order[(start+n-1)%#order+1]]
  local inGroup=next(groupSelection)==nil or (u and groupSelection[u.id])
  if inGroup and u and u.faction==state.playerFaction and (u.mp>0 or not u.attacked) then
   selectArmy(u);focus(u.tile);redraw()
   return
  end
 end
 note("No armies have orders remaining this turn.")
end
local function order(name,text,run,enabled,explanation,accent)
 return {name=name,text=text,run=run,enabled=enabled,help=explanation,accent=accent}
end

local function unitPanel(t,u)
 local d=C.Units[u.kind]
 local friendly=u.faction==state.playerFaction
 local actions={}
 if friendly then
  table.insert(actions,order("ToggleArmy",groupSelection[u.id] and "Remove" or "Group +",function()
   groupSelection[u.id]=not groupSelection[u.id] and true or nil
   redraw()
  end,true,"Toggle this army in the selection group. Orders still apply to the active army."))
 end
 if t.city then
  table.insert(actions,order("CityDetails","Settlement",function()
   cityId=t.city
   redraw()
  end,true,"Inspect "..state.cities[t.city].name.."."))
 end
 Atlas.detail(view,{
  name=d.name,asset=C.Civilizations[u.faction].units[u.kind],
  status=C.Factions[u.faction].name.." · "..(u.attacked and "Attack spent" or "Attack ready"),
  stats=string.format("HP %d/%d  ·  Move %d\nAtk %d  ·  Def %d  ·  Range %d",u.hp,u.maxHp,u.mp,d.attack,d.defense,d.range),
  hp=u.hp/u.maxHp,color=friendly and S.Teal or S.Danger,
 },actions)
end

local function showCityTab(tab)
 cityTab=tab
 redraw()
end

local function cityPanel(c,t)
 local profile=C.Civilizations[c.owner]
 local friendly=c.owner==state.playerFaction
 local asset=c.buildings.fortress and "Palisade" or (profile and (c.capital and profile.capitalArt or profile.city) or "Hamlet")
 if pendingBuild then
  local kind=pendingBuild
  local d=C.Buildings[kind]
  local slot=C.ConstructionSlots[kind]
  Atlas.detail(view,{
   name=d.name,asset=kind=="fortress" and "Palisade" or kind=="farm" and "Farm" or "Lumber",
   status=c.name.." · "..slot.label,stats=S.costHelp(d.cost).."\nGold marker shows the build slot.",
  },{
   order("ConfirmBuild","Build",function()
    if busy or pendingBuild~=kind then return end
    pendingBuild=nil
    request("build",{city=c.id,kind=kind})
    redraw()
   end,true,"Confirm construction at the marked slot.",true),
   order("CancelBuild","Cancel",function() pendingBuild=nil;redraw() end,true,"Close the placement preview."),
  })
  return
 end
 if friendly and cityTab then
  local building=cityTab=="build"
  local definitions=building and C.Buildings or C.Units
  local options={}
  local list=building and C.BuildingOrder or profile.recruit or C.UnitOrder
  for _,kind in ipairs(list) do
   local d=definitions[kind]
   local allowed,reason=Economy.eligible(state,state.playerFaction,c.id,kind,cityTab)
   local summary
   if building then
    summary=({farm="+4 food / turn",lumber="+4 timber / turn",fortress="+2 defense"})[kind]
   else
    summary=string.format("%d HP · %d ATK · %d range",d.hp,d.attack,d.range)
   end
   local entry=order((building and "Build_" or "Recruit_")..kind,d.name,function()
    if building then
     pendingBuild=kind
     focus(c.tile)
     redraw()
    else
     request("recruit",{city=c.id,kind=kind})
    end
   end,allowed,reason or S.costHelp(d.cost)..". "..summary)
   entry.asset=building and ({farm="Farm",lumber="Lumber",fortress="Palisade"})[kind] or profile.units[kind]
   entry.cost=S.cost(d.cost)
   entry.summary=summary
   entry.reason=reason
   table.insert(options,entry)
  end
  Atlas.shelf(view,c.name,options,
   order("RecruitTab","Recruit",function() showCityTab("recruit") end,true,nil,not building),
   order("BuildTab","Build",function() showCityTab("build") end,true,nil,building),
   order("CloseShelf","Close",function() showCityTab(nil) end))
  return
 end
 local gold=profile and (c.capital and 6 or 4) or 0
 local food=profile and (4+(c.buildings.farm and 4 or 0)) or 0
 local wood=profile and (3+(c.buildings.lumber and 4 or 0)) or 0
 local actions={}
 if friendly then
  table.insert(actions,order("Recruit","Recruit",function() showCityTab("recruit") end))
  table.insert(actions,order("Build","Build",function() showCityTab("build") end))
 end
 if t.unit and state.units[t.unit] then
  table.insert(actions,order("SelectGarrison","Garrison",function()
   selectArmy(state.units[t.unit]);redraw()
  end,true,"Inspect "..C.Units[state.units[t.unit].kind].name.."."))
 end
 Atlas.detail(view,{
  name=c.name,asset=asset,
  status=(c.capital and "Capital" or "Settlement").." · "..(profile and C.Factions[c.owner].name or "Neutral"),
  stats=profile and ("%d gold · %d food · %d timber\nDefense +%d"):format(gold,food,wood,Combat.cityDefense(c))
   or "Move onto this tile to claim it.",
 },actions)
end

redraw=function()
 if mode~="game" or not state or not view then return end
 local shelf=cityTab~=nil and pendingBuild==nil
 dockHeight=Atlas.layout(view,gui,shelf)
 Camera.setDockHeight(dockHeight)
 local holdings=0
 for _,t in pairs(state.tiles) do if t.owner==state.playerFaction then holdings+=1 end end
 Atlas.top(view,state,inc,holdings,openPause)
 Atlas.guide(view,tutorialStep,tutorialCopy[tutorialStep],function() tutorialStep=0;redraw() end)
 local blocked=pendingBuild and "Confirm or cancel the construction preview first."
 local groupCount=countGroup()
 Atlas.commands(view,state.turn,{
  order("NextArmy","Next army",nextArmy,not blocked,blocked or "Cycle to an army with orders remaining (Tab)."),
  order("SelectAll",groupCount>0 and ("Clear ("..groupCount..")") or "Select all",function()
   if groupCount>0 then table.clear(groupSelection);redraw() else selectAll() end
  end,not blocked,blocked or "Group friendly armies. Use Next army to cycle."),
  order("Focus","Focus",function() focus(tileId) end,tileId~=nil,"Center the camera on the selection (F)."),
  order("EndTurn","End turn",function() request("end") end,not blocked,blocked or "Finish your orders and let the Rus take their turn."),
 })
 local t=tileId and state.tiles[tileId]
 local u=selected and state.units[selected]
 if cityId and state.cities[cityId] then
  local c=state.cities[cityId]
  cityPanel(c,state.tiles[c.tile])
 elseif u and t then unitPanel(t,u)
 elseif t then
  local inf=C.Terrain[t.terrain]
  Atlas.detail(view,{
   name=t.terrain,mark="◇",status=t.owner=="neutral" and "Neutral territory" or C.Factions[t.owner].name,
   stats=(inf.move<99 and ("Move cost "..inf.move) or "Impassable").."  ·  Defense +"..inf.def
    ..(inf.resource and ("\nYield: "..S.Resource[inf.resource].name) or ""),
  },{})
 else
  Atlas.detail(view,{name="Field orders",mark="◇",status="THE EASTERN FRONTIER",stats="Select an army or settlement to issue orders."},{})
 end
 Atlas.status(view,message)
 legal,paths={},{}
 if u and u.faction==state.playerFaction and not cityId then legal,paths=B.moveRange(state,u) end
 renderHighlights(hover)
end
openGame=function()
 mode="game";Camera.pause(false);clear()
 backdrop.Enabled=false
 view=Atlas.open(gui)
 for _,p in ipairs(view.layers) do keep(p) end
 banner=view.banner
 redraw()
 Atlas.enter(view.dock)
 task.delay(.35,function() if mode=="game" then renderHighlights() end end)
end
openPause=function()
 pendingBuild=nil
 cityTab=nil
 mode="pause";Camera.pause(true);resetOverlays();clear()
 backdrop.Enabled=true
 local bg
 bg,banner=Front.dialog(gui,"Pause","Paused","Campaign paused",message,{
  {"Resume","Resume campaign",openGame,true},
  {"Save","Save session checkpoint",function() request("save") end,true},
  {"Restore","Restore session checkpoint",function() request("continue") end,save},
  {"MainMenu","Main menu",function() openMenu(false) end,true},
 })
 keep(bg)
end
openResult=function()
 mode="result";Camera.pause(true);resetOverlays();clear()
 backdrop.Enabled=true
 local win=state.result==state.playerFaction
 local fallen=state.cities[win and state.enemyCapital or state.playerCapital].name
 local heading=(win and "Victory" or "Defeat").." · "..fallen.." falls"
 local stats=string.format("Turn %d  ·  Routed %d  ·  Captured %d  ·  Recruited %d",state.turn,
  state.stats.kills[state.playerFaction],state.stats.captures[state.playerFaction],state.stats.recruits[state.playerFaction])
 local bg
 bg,banner=Front.dialog(gui,"Result","Campaign Result",heading,stats,{
  {"Restart","Restart same map",function() request("start",{size=state.size,faction=state.playerFaction,seed=state.seed}) end,true},
  {"NewGame","Return to main menu",function() openMenu(false) end,true},
 })
 keep(bg)
end
local function mapSelect(id,picked,group)
 if pendingBuild then return end
 local t=state.tiles[id]
 if not t then return end
 cityTab=nil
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
 if selected and tutorialStep==1 and state.units[selected].faction==state.playerFaction then tutorialStep=2 end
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
local hoverCursor,hoverCamera
Run.Heartbeat:Connect(function(dt)
 if mode~="game" or pendingBuild or not UIS.MouseEnabled then return end
 elapsed+=dt
 if elapsed<.09 then return end
 elapsed=0
 local cursor=UIS:GetMouseLocation()
 local camera=workspace.CurrentCamera.CFrame
 if hoverCursor==cursor and hoverCamera==camera then return end
 hoverCursor,hoverCamera=cursor,camera
 local id=worldTile(cursor)
 if id~=hover then
  local old=hover
  hover=id
  if legal[old] or legal[id] or attackTiles[old] or attackTiles[id] then renderHover(id) end
 end
end)
Camera.start()
Scenery.start()
local layoutMode
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
 if mode=="game" then
  redraw()
 elseif mode=="menu" or mode=="setup" then
  local current=(gui.AbsoluteSize.X<550 and 1 or 0)+(gui.AbsoluteSize.Y<375 and 2 or 0)
  if layoutMode~=current then layoutMode=current;openMenu(mode=="setup",true) end
 end
end)
request("status")
openMenu(false)
