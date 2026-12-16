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
local Audio=require(script.Parent.CampaignAudio)
local Atlas=require(script.Parent.AtlasUI)
local Front=require(script.Parent.FrontEndUI)
local Camera=require(script.Parent.CameraController)
local Scenery=require(script.Parent.Scenery)
local remote=Shared.Remotes:WaitForChild("Command")
local combatCue=Shared.Remotes:WaitForChild("CombatCue")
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
local pendingBuild,pendingAttack
local attackColor=Color3.fromHex("FF9D81")
local threatTile=Color3.fromHex("C35848")
local moveColor=Color3.fromHex("83CCC1")
local occupiedColor=Color3.fromHex("B59D70")
local unavailableColor=Color3.fromHex("73868E")
local hexMask=game.ReplicatedStorage.FrontierDetails:WaitForChild("HexMask")
local groupSelection={}
local cityTab
local tutorialStep=0
local combatHintSeen=false
local view
local dockHeight=0
local tutorialCopy={
 "Capture Novgorod. Start by selecting a gold army.",
 "Move onto a teal hex. Group all advances several armies together.",
 "Open Build in Sarai. Farms grow food and population; building is optional.",
 "End your turn to collect income and see the Rus respond.",
}
local legal,paths={},{}
local hover
local busy=false
local animationSpeed="Normal"
local followingArmy
local finishBuild,finishAttack
local size=12
local setupFaction="mongol"
local seedText=""
local message="The eastern frontier awaits."
local openMenu,openGame,redraw,request,openPause,openResult,openAudio
local activeLayers={}
local visuals=Instance.new("Folder");visuals.Name="HordeSelectionLocal";visuals.Parent=workspace
local outline=Instance.new("Highlight")
outline.Name="Active army outline"
outline.FillTransparency=.91
outline.FillColor=S.Gold
outline.OutlineTransparency=.08
outline.OutlineColor=S.Gold
outline.DepthMode=Enum.HighlightDepthMode.Occluded
outline.Enabled=false
outline.Parent=visuals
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
 if mode=="game" and view then Atlas.status(view,message,true)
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
 outline.Enabled=false
 outline.Adornee=nil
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
   p=hexMask:Clone()
   p.Anchored=true
   p.Material=Enum.Material.SmoothPlastic
   p.CanQuery=false;p.CanTouch=false;p.CanCollide=false;p.CastShadow=false
  end
  p.Name=role.." "..id
  local scale=role=="selected" and .95 or role=="move" and .94 or role=="path" and .93 or .90
  p.Size=Vector3.new(t.Size.X*scale,.025,t.Size.Z*scale)
  p.CFrame=t.CFrame+Vector3.new(0,t.Size.Y/2+offset,0)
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
local function groupMembers()
 local members={}
 if not selected or not groupSelection[selected] or not state.units[selected] then return members end
 table.insert(members,state.units[selected])
 for _,id in ipairs(state.unitOrder) do
  if id~=selected and groupSelection[id] and state.units[id] then
   table.insert(members,state.units[id])
  end
 end
 return members
end
local function groupGoal(t)
 return t and not t.unit and C.Terrain[t.terrain].move<99
end
local function renderHover(pathEnd)
 debug.profilebegin("Horde/Hover preview")
 clearPreviewLabel()
 for key in pairs(usedOverlays) do if key:sub(1,5)=="path:" then usedOverlays[key]=nil end end
 local target=attackTiles[pathEnd]
 for _,record in pairs(attackTiles) do
  record.part.Transparency=record==target and .38 or .63
 end
 if target then
  local result=Combat.calculate(state,state.units[selected],target.unit)
  local outcome=result.defeated and "Rout" or result.retreated and "Retreat" or result.retreatBlocked and "Retreat blocked" or "Holds"
  previewLabel=worldText(target.part,("−%d HP  ·  %s"):format(result.damage,outcome),
   attackColor,Vector3.new(0,3.6,0))
 end
 if not target and pathEnd and groupGoal(state.tiles[pathEnd]) and not cityId and not pendingAttack and not pendingBuild then
  local members=groupMembers()
  if #members>1 then
   local orders=B.groupMoves(state,members,state.tiles[pathEnd])
   for _,move in ipairs(orders) do hexOverlay(move.tile,S.Teal,.48,.061,"path") end
   if #orders>0 then
    local markerPart=hexOverlay(pathEnd,S.Gold,.54,.058,"path")
    if markerPart then previewLabel=worldText(markerPart,("%d armies advance"):format(#orders),S.Gold,Vector3.new(0,2,0)) end
   end
  elseif legal[pathEnd] then
   local from=pathEnd
   while from and legal[from] do hexOverlay(from,S.Teal,.48,.061,"path");from=paths[from] end
  end
 end
 if pathEnd and selected and not cityId and not target and pathEnd~=tileId
  and not legal[pathEnd] and not usedOverlays["path:"..pathEnd] and not pendingBuild and not pendingAttack then
  local hovered=state.tiles[pathEnd]
  if hovered then
   local occupied=hovered.unit~=nil
   hexOverlay(pathEnd,occupied and occupiedColor or unavailableColor,occupied and .69 or .84,.065,"path")
  end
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
   local ghost=game.ReplicatedStorage.FrontierPortraits[slot.asset]:Clone()
   ghost.Name="Build preview"
   ghost.Size*=slot.scale
   ghost.CFrame=CFrame.new(position+Vector3.new(0,ghost.Size.Y/2,0))*CFrame.Angles(0,slot.yaw,0)
   ghost.Anchored=true;ghost.CanCollide=false;ghost.CanTouch=false;ghost.CanQuery=false
   ghost.CastShadow=false;ghost.Transparency=.38;ghost.Parent=cursors
   local border=Instance.new("Highlight")
   border.Adornee=ghost;border.FillColor=S.Gold;border.OutlineColor=S.Gold
   border.FillTransparency=.65;border.OutlineTransparency=.12
   border.DepthMode=Enum.HighlightDepthMode.Occluded;border.Parent=ghost
   if pendingBuild=="market" then
    local city=state.cities[cityId]
    local asset=city.owner=="mongol" and "Ger" or C.Civilizations[city.owner].city
    local pavilion=game.ReplicatedStorage.FrontierPortraits[asset]:Clone()
    pavilion.Size*=.42
    pavilion.CFrame=CFrame.new(position)*CFrame.Angles(0,slot.yaw,0)
     *CFrame.new(-.22,.02+pavilion.Size.Y/2,.16)
    pavilion.Anchored=true;pavilion.CanCollide=false;pavilion.CanTouch=false;pavilion.CanQuery=false
    pavilion.CastShadow=false;pavilion.Transparency=.38;pavilion.Parent=ghost
   end
   renderHover(nil)
   return
  end
  renderHover(nil)
  return
 end
 if tileId then hexOverlay(tileId,S.Gold,.62,.049,"selected") end
 local world=workspace:FindFirstChild("HordeWorld")
 local armies=world and world:FindFirstChild("Armies")
 local active=not cityId and selected and armies and armies:FindFirstChild(selected)
 outline.Adornee=active or nil
 outline.Enabled=active~=nil and active~=false
 if pendingAttack then
  local target=state.units[pendingAttack]
  if target then
   local mark=hexOverlay(target.tile,threatTile,.35,.063,"target")
   renderHover(nil)
   if mark then previewLabel=worldText(mark,"Attack target",attackColor,Vector3.new(0,3.4,0)) end
   return
  end
 end
 for id in pairs(groupSelection) do
  local member=state.units[id]
  if member and id~=selected then hexOverlay(member.tile,S.Gold,.73,.043,"group") end
 end
 for id in pairs(legal) do hexOverlay(id,moveColor,.73,.033,"move") end
 if selected then
  local u=state.units[selected]
  if u then
   for id,other in pairs(state.units) do
    if attackTarget(u,state.tiles[other.tile]) then
     local target=hexOverlay(other.tile,threatTile,.63,.046,"attack")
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
local function pulseAt(position,color,copy)
 local pulse=marker(effects,position+Vector3.new(0,.11,0),Vector3.new(.06,1.4,1.4),color)
 pulse.Shape=Enum.PartType.Cylinder;pulse.CFrame*=CFrame.Angles(0,0,math.pi/2)
 if copy then worldText(pulse,copy,color,Vector3.new(0,2.8,0),.95) end
 local speed=C.AnimationSpeed[animationSpeed]
 if speed>0 then
  Tween:Create(pulse,TweenInfo.new(.48*speed,Enum.EasingStyle.Quad),{Size=Vector3.new(.06,3.8,3.8),Transparency=1}):Play()
 else
  pulse.Transparency=.25
  task.delay(.2,function() if pulse.Parent then pulse.Transparency=1 end end)
 end
 task.delay(copy and 1 or .32,function() pulse:Destroy() end)
end
local function surface(part)
 return part.Position+Vector3.new(0,part.Size.Y*.5,0)
end

local function gains(values,before)
 local changes={}
 for _,key in ipairs(C.ResourceOrder) do
  local amount=(values[key] or 0)-(before and before[key] or 0)
  if amount~=0 then table.insert(changes,("%+d %s"):format(amount,S.Resource[key].name:lower())) end
 end
 return table.concat(changes," · ")
end
local function buildingBenefit(kind,city)
 local def=C.Buildings[kind]
 if not def.income then return ("+%d defense"):format(def.defense) end
 local production=table.clone(def.income)
 if city and def.terrain then production[def.terrain]+=Economy.terrainProduction(state,city)[def.terrain] end
 return gains(production).." / turn"
end
local function flashTerritory(previous)
 local gained=0
 for _,id in ipairs(state.order) do
  if state.tiles[id].owner~=state.playerFaction or previous.tiles[id].owner==state.playerFaction then continue end
  gained+=1
  if gained>8 then continue end
  local tile=tilePart(id)
  if not tile then continue end
  local glow=marker(effects,surface(tile)+Vector3.new(0,.075,0),Vector3.new(.045,tile.Size.X*.82,tile.Size.X*.82),S.Gold)
  glow.Shape=Enum.PartType.Cylinder
  glow.CFrame*=CFrame.Angles(0,0,math.pi/2)
  glow.Material=Enum.Material.SmoothPlastic
  glow.Transparency=.53
  local duration=.54*C.AnimationSpeed[animationSpeed]
  if duration>0 then Tween:Create(glow,TweenInfo.new(duration),{Transparency=1}):Play() end
  task.delay(math.max(duration,.18),function() glow:Destroy() end)
 end
 return gained
end
local function flash(events,previous,action)
 local shown={}
 local count=0
 for i=#events,1,-1 do
  if count>=6 then break end
  local e=events[i]
  local id=e.kind=="move" and e.route[#e.route] or e.tile
  local part=id and not shown[id] and tilePart(id)
  if not part then continue end
  local position,color,copy=surface(part),S.Gold
  if e.kind=="capture" then
   copy="Settlement captured"
  elseif e.kind=="move" and (action=="move" or action=="moveGroup") then
   local claimed=previous and previous.tiles[id].owner~=state.tiles[id].owner
   color=claimed and S.Gold or S.Teal
   if claimed and count==0 then copy="Territory secured" end
  elseif e.kind=="build" and action=="build" then
   position=slotAt(part,e.building)
   copy=buildingBenefit(e.building,state.cities[state.tiles[id].city])
  elseif e.kind=="develop" and (action=="develop" or action=="end") then
   copy="Developed · "..C.SettlementLevels[e.level].name
  elseif e.kind=="trade" and action=="trade" then
   color=S.Teal
   copy=gains(e.gain)
  elseif e.kind=="recruit" and action=="recruit" then
   local u=state.units[e.unit]
   color=S.Teal
   copy=u and C.Units[u.kind].name.." rallied" or "Army rallied"
  else
   continue
  end
  shown[id]=true
  count+=1
  pulseAt(position,color,copy)
 end
end

local attackStyle={
 archer={color=S.Gold,spread=.42,count=3,weight=.07,length=.74},
 light={color=Color3.fromHex("F5D39E"),spread=.38,count=2,weight=.09,length=1.25},
 heavy={color=Color3.fromHex("F4A46E"),spread=.52,count=5,weight=.16,length=1.08},
 spear={color=Color3.fromHex("B0E4E1"),spread=.36,count=3,weight=.07,length=1.42},
 infantry={color=Color3.fromHex("F5EDD5"),spread=.57,count=3,weight=.11,length=.84},
}
local retreatColor=Color3.fromHex("EBC889")
local function combatStroke(from,to,style,lifetime)
 local delta=to-from
 if delta.Magnitude<.01 then return end
 local streak=marker(effects,from,Vector3.new(style.weight,style.weight,style.length),style.color)
 streak.Name="Combat streak"
 streak.CFrame=CFrame.lookAt(from,to)
 streak.Transparency=.08
 Tween:Create(streak,TweenInfo.new(lifetime,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{
  Position=to,Transparency=1,
 }):Play()
 task.delay(lifetime,function() streak:Destroy() end)
end
combatCue.OnClientEvent:Connect(function(matchId,event,windup,playback,enemy)
 if mode~="game" or not state or state.matchId~=matchId then return end
 local startTile,endTile=tilePart(event.from),tilePart(event.tile)
 if not startTile or not endTile then return end
 local origin,target=surface(startTile),surface(endTile)
 local style=attackStyle[event.result.attackerKind] or attackStyle.infantry
 local toward=Vector3.new(target.X-origin.X,0,target.Z-origin.Z).Unit
 local across=Vector3.new(toward.Z,0,-toward.X)
 if playback>0 and not enemy then Camera.encounter(origin,target,windup+.32) end
 if playback>0 and event.result.range>1 and not enemy then
  local travel=.19*playback
  task.delay(math.max(0,windup-travel),function()
   if mode~="game" or not state or state.matchId~=matchId then return end
   local start=origin+Vector3.new(0,2,0)
   local finish=target+Vector3.new(0,1.15,0)
   Audio.cue("bow")
   for index=-1,1 do
    combatStroke(start+across*index*.48,finish+across*index*.26,style,travel)
   end
  end)
 end
 task.delay(windup,function()
  if mode~="game" or not state or state.matchId~=matchId then return end
  Audio.cue("impact")
  local outcome=event.defeated and "ROUTED" or event.result.retreated and "RETREAT"
   or event.result.retreatBlocked and "RETREAT BLOCKED"
  local color=event.defeated and attackColor or (event.result.retreated and retreatColor or style.color)
  local anchor=marker(effects,target,Vector3.new(.06,.06,.06),color)
  anchor.Name="Combat impact";anchor.Transparency=1
  local label=worldText(anchor,("−%d HP%s"):format(event.damage,outcome and "  ·  "..outcome or ""),
   color,Vector3.new(0,3.35,0),.98)
  label.TextSize=outcome and 15 or 18
  label.Size=UDim2.fromOffset(190,29)
  task.delay(1,function() anchor:Destroy() end)
  if playback>0 then
   local center=target+Vector3.new(0,1.12,0)
   for i=1,(enemy and math.min(2,style.count) or style.count) do
    local offset=(i-(style.count+1)*.5)*style.spread
    local side=across*offset
    local destination=center+side+toward*(event.result.attackerKind=="spear" and 1.40 or .56)
     +Vector3.new(0,.32+.16*i,0)
    combatStroke(center+side*.36-toward*.63,destination,style,.24*playback+.07)
   end
   if event.result.retreated then
    local retreatTile=tilePart(event.result.retreatTo)
    if retreatTile then
     local destination=surface(retreatTile)+Vector3.new(0,.63,0)
     combatStroke(center,destination,{weight=.13,length=.91,color=retreatColor},.35*playback+.07)
    end
   end
  end
 end)
end)

request=function(action,data)
 if busy then return end
 busy=true
 data=data or {};data.action=action;data.speed=animationSpeed
 local previous,previousIncome=state,inc
 if state and action~="start" and action~="continue" and action~="status" then
  data.matchId=state.matchId;data.turn=state.turn
 end
 if action=="end" then
  resetOverlays()
  note("Rus is taking its turn…")
  local endButton=view and view.commands:FindFirstChild("EndTurn")
  if endButton then endButton.Text="Rus turn…" end
 end
 local ok,r=pcall(function() return remote:InvokeServer(data) end)
 busy=false
 if not ok or not r then note("Server unavailable. Try again.");redraw();return false end
 state=r.state;save=r.hasSave;inc=r.income
 if r.message then note(r.message) end
 if state and state.result and action~="status" then openResult();return r.ok end
 if r.ok and (action=="start" or action=="continue") then
  resetOverlays()
  table.clear(groupSelection)
  tutorialStep=action=="start" and 1 or 0
  combatHintSeen=false
  pendingBuild=nil;pendingAttack=nil;cityTab=nil;selected=nil;cityId=state.playerCapital;tileId=state.cities[cityId].tile
  Camera.configure(state.size,B.position(state.tiles[tileId].q,state.tiles[tileId].r))
  openGame()
 elseif mode=="game" and state then
  if selected and not state.units[selected] then selected=nil end
  for id in pairs(groupSelection) do if not state.units[id] then groupSelection[id]=nil end end
  if selected and r.ok and not cityId then tileId=state.units[selected].tile end
  local movement=action=="move" or action=="moveGroup"
  if r.ok and previous and (movement or action=="build" or action=="develop") then
   local claimed=movement and flashTerritory(previous) or 0
   Audio.cue(action=="build" and "build" or action=="develop" and "develop"
    or claimed>0 and "claim" or action=="moveGroup" and "march" or "move")
   local delta=inc and previousIncome and gains(inc,previousIncome) or ""
   local changes={}
   if claimed>0 then table.insert(changes,("+%d %s"):format(claimed,claimed==1 and "holding" or "holdings")) end
   if delta~="" then table.insert(changes,delta.." / turn") end
   if action=="build" and data.kind=="fortress" then table.insert(changes,buildingBenefit(data.kind)) end
   if #changes>0 then note(message.."  "..table.concat(changes," · ")) end
  end
  if r.ok and movement and tutorialStep==2 then tutorialStep=3 end
  if r.ok and (movement or action=="attack" or action=="end") then followingArmy(action=="end") end
  if r.ok and action=="end" and tutorialStep==4 then
   tutorialStep=0
   note(message.."  Cross the river and capture Novgorod.")
  end
  redraw()
  if r.ok then
   if action=="trade" then Audio.cue("trade") end
   if action=="recruit" then
    Audio.cue("recruit")
    for _,event in ipairs(state.events) do
     if event.kind==action then focus(event.tile);break end
    end
   end
   if action=="end" then
    Audio.cue("turn")
   end
   flash(state.events,previous,action)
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
 Audio.scene("menu")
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
  audio=function() openAudio(false) end,
 })
 keep(bg)
 if message~="" then banner.Text=message end
end
local function selectArmy(u)
 if selected~=u.id and not busy then Audio.cue("select") end
 pendingBuild=nil;pendingAttack=nil;cityTab=nil;cityId=nil;tileId=u.tile;selected=u.id
 if tutorialStep==1 and u.faction==state.playerFaction then tutorialStep=2 end
end
local function countGroup()
 local count=0
 for _ in pairs(groupSelection) do count+=1 end
 return count
end
local function hasOrder(u)
 if not u or u.faction~=state.playerFaction then return false end
 if u.mp>0 and next((B.moveRange(state,u))) then return true end
 if u.attacked then return false end
 for _,other in pairs(state.units) do
  if other.faction~=u.faction and B.distance(state.tiles[u.tile],state.tiles[other.tile])<=C.Units[u.kind].range then return true end
 end
 return false
end
local function readyArmy(inGroup)
 local roster=state.unitOrder
 local start=table.find(roster,selected) or 0
 for n=1,#roster do
  local id=roster[(start+n-1)%#roster+1]
  if (not inGroup or groupSelection[id]) and hasOrder(state.units[id]) then return state.units[id] end
 end
end
local function selectAll()
 table.clear(groupSelection)
 for _,id in ipairs(state.unitOrder) do
  local u=state.units[id]
  if u and u.faction==state.playerFaction then groupSelection[id]=true end
 end
 local u=hasOrder(state.units[selected]) and state.units[selected] or readyArmy(true)
 if not u then
  for _,id in ipairs(state.unitOrder) do
   if groupSelection[id] then u=state.units[id];break end
  end
 end
 if u then selectArmy(u);focus(tileId) end
 note(("Selected %d armies. Choose a land hex to advance together."):format(countGroup()))
 redraw()
end
local function nextArmy()
 local u=readyArmy(next(groupSelection)~=nil) or readyArmy(false)
 if u then selectArmy(u);focus(tileId);redraw()
 else note("No armies have orders remaining this turn.") end
end
followingArmy=function(newTurn)
 if cityId or not newTurn and hasOrder(state.units[selected]) then return end
 local u=readyArmy(next(groupSelection)~=nil) or readyArmy(false)
 if u then
  if not groupSelection[u.id] then table.clear(groupSelection) end
  selectArmy(u)
 end
end
local function order(name,text,run,enabled,explanation,accent)
 return {name=name,text=text,run=function() if not busy then run() end end,enabled=enabled,help=explanation,accent=accent}
end

local function unitPanel(t,u)
 local d=C.Units[u.kind]
 local friendly=u.faction==state.playerFaction
 local actions={}
 if friendly then
  table.insert(actions,order("ToggleArmy",groupSelection[u.id] and "Remove" or "Add to group",function()
   groupSelection[u.id]=not groupSelection[u.id] and true or nil
   note(groupSelection[u.id] and "Army added. Select another friendly army to add it." or "Army removed from the group.")
   redraw()
  end,true,"Group movement advances selected armies toward one hex. Attacks use the active army."))
 end
 if t.city then
  table.insert(actions,order("CityDetails","Settlement",function()
   cityId=t.city
   redraw()
  end,true,"Inspect "..state.cities[t.city].name.."."))
 end
 Atlas.detail(view,{
  name=d.name,asset=C.Civilizations[u.faction].units[u.kind],
  status=(friendly and ("%d move left"):format(u.mp) or "Enemy army").." · "
   ..(not u.attacked and "Attack ready" or u.mp>0 and "Move ready" or "Spent"),
  stats=string.format("HP %d/%d  ·  ATK %d  ·  DEF %d  ·  Range %d",u.hp,u.maxHp,d.attack,d.defense,d.range),
  hp=u.hp/u.maxHp,color=friendly and S.Teal or S.Danger,
 },actions)
end

finishAttack=function()
 if not pendingAttack or not selected then return end
 local target=pendingAttack
 pendingAttack=nil
 request("attack",{unit=selected,target=target})
end
finishBuild=function()
 if not pendingBuild or not cityId then return end
 local kind=pendingBuild
 pendingBuild=nil
 request("build",{city=cityId,kind=kind})
end
local function attackPanel(u,target)
 local r=Combat.calculate(state,u,target)
 local result=r.defeated and "Routed" or r.retreated and "Will retreat" or r.retreatBlocked and "Retreat blocked" or "Holds position"
 local modifiers=r.counterBonus>0 and " · Spear bonus" or r.cityDefense+r.terrainDefense>0 and " · Cover" or ""
 Atlas.detail(view,{
  name=C.Units[target.kind].name,asset=C.Civilizations[target.faction].units[target.kind],
  status="ATTACK TARGET · "..C.Factions[target.faction].name,color=attackColor,
  stats=("%d damage · %d/%d HP left\n%s%s"):format(r.damage,r.hpAfter,target.maxHp,result,modifiers),
  hp=r.hpAfter/target.maxHp,
 },{
  order("ConfirmAttack","Attack",finishAttack,true,"Confirm attack (Enter).",true),
  order("CancelAttack","Cancel",function() pendingAttack=nil;redraw() end),
 })
end

local function showCityTab(tab)
 cityTab=tab
 if tab=="build" and tutorialStep==3 then
  tutorialStep=4
  note("Check a building’s cost and income, or end your turn.")
 end
 redraw()
end

local function cityPanel(c,t)
 local profile=C.Civilizations[c.owner]
 local friendly=c.owner==state.playerFaction
 local asset=profile and (c.capital and profile.capitalArt or profile.city) or "Hamlet"
 if pendingBuild then
  local kind=pendingBuild
  local d=C.Buildings[kind]
  local slot=C.ConstructionSlots[kind]
  Atlas.detail(view,{
   name=d.name,asset=slot.asset,
   status=c.name.." · "..slot.label,stats=buildingBenefit(kind,c).."\nCost: "..S.costHelp(d.cost),
  },{
   order("ConfirmBuild","Build",finishBuild,true,"Confirm construction at the marked slot (Enter).",true),
   order("CancelBuild","Cancel",function() pendingBuild=nil;redraw() end,true,"Close the placement preview."),
  })
  return
 end
 if friendly and (cityTab=="economy" or cityTab=="market") then
  local options={}
  local market=cityTab=="market"
  local level=Economy.level(c)
  local nextLevel=C.SettlementLevels[level+1]
  if nextLevel and not market then
   local allowed,reason=Economy.canDevelop(state,state.playerFaction,c.id)
   local benefit=gains(nextLevel.income,C.SettlementLevels[level].income).." / turn"
   local requirement=("%d population · %d economic buildings"):format(nextLevel.population,nextLevel.buildings)
   local entry=order("DevelopCity","Develop to "..nextLevel.name,function()
    request("develop",{city=c.id})
   end,allowed,reason or requirement)
   entry.asset=asset
   entry.cost=S.cost(nextLevel.cost)
   entry.summary=benefit
   entry.reason=reason and (reason.." "..benefit) or benefit
   table.insert(options,entry)
  end
  if not market and not nextLevel then
   local entry=order("MaxDevelopment","City complete",function() end,false,"This settlement has reached the highest tier.")
   entry.cost=("Population %d/%d"):format(Economy.population(c),C.SettlementLevels[level].cap)
   entry.summary="Production is included in next turn’s income."
   table.insert(options,entry)
  end
  local online=Economy.silkRoad(state,state.playerFaction)
  local route=order("SilkRoad","Silk Road",function() end,false)
  route.cost=online and "+3 gold / turn" or "Route inactive"
  route.summary=online and "Silk Road Ford is trading." or "Build a Market at Silk Road Ford and another owned settlement."
  route.help=route.summary
  table.insert(options,route)
  if market and c.buildings.market then
   for _,deal in ipairs(C.TradeOrders) do
    local definition=C.TradeDeals[deal]
    local allowed,reason=Economy.canTrade(state,state.playerFaction,c.id,deal)
    local entry=order(deal,definition.name,function()
     request("trade",{city=c.id,deal=deal})
    end,allowed,reason or "One exchange per faction per turn.")
    entry.cost=S.cost(definition.cost)
    entry.summary="Receive "..gains(definition.gain)
    entry.reason=reason or entry.summary
    table.insert(options,entry)
   end
  elseif market then
   local entry=order("MarketLocked","Market exchange",function() end,false,"Build a Market at Town level.")
   entry.cost="Town required"
   entry.summary="Swap 4 resources for 2."
   table.insert(options,entry)
  end
  Atlas.shelf(view,c.name,options,
   order("DevelopTab","Develop",function() showCityTab("economy") end,true,nil,not market),
   order("MarketTab","Market",function() showCityTab("market") end,true,nil,market),
   order("CloseShelf","Close",function() showCityTab(nil) end))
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
    summary=buildingBenefit(kind,c)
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
   entry.asset=building and C.ConstructionSlots[kind].asset or profile.units[kind]
   entry.cost=building and c.buildings[kind] and "Built" or S.cost(d.cost)
   entry.summary=summary
   entry.reason=building and c.buildings[kind] and summary or reason
   table.insert(options,entry)
  end
  Atlas.shelf(view,c.name,options,
   order("RecruitTab","Recruit",function() showCityTab("recruit") end,true,nil,not building),
   order("BuildTab","Build",function() showCityTab("build") end,true,nil,building),
   order("CloseShelf","Close",function() showCityTab(nil) end))
  return
 end
 local income=Economy.cityIncome(state,c)
 local level=C.SettlementLevels[Economy.level(c)]
 local specialties=Economy.specializations(c)
 local actions={}
 if friendly then
  table.insert(actions,order("Recruit","Recruit",function() showCityTab("recruit") end))
  table.insert(actions,order("Build","Build",function() showCityTab("build") end))
  table.insert(actions,order("Economy","Economy",function() showCityTab("economy") end))
 end
 if t.unit and state.units[t.unit] then
  table.insert(actions,order("SelectGarrison","Garrison",function()
   selectArmy(state.units[t.unit]);redraw()
  end,true,"Inspect "..C.Units[state.units[t.unit].kind].name.."."))
 end
 Atlas.detail(view,{
  name=c.name,asset=asset,
  status=level.name.." · Pop "..Economy.population(c).."/"..level.cap
   ..(profile and (" (+"..Economy.growth(c).."/turn)") or " · Neutral"),
  stats=profile and ("%d gold · %d food · %d timber / turn\n%s · Defense +%d"):format(
   income.gold,income.food,income.wood,#specialties>0 and table.concat(specialties,", ") or "Open economy",Combat.cityDefense(c))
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
 local guideAction
 if tutorialStep==1 then guideAction=order("GuideArmy","Army",nextArmy)
 elseif tutorialStep==3 then
  guideAction=order("GuideBuild","Sarai",function()
   if pendingBuild or pendingAttack then return end
   cityId=state.playerCapital;tileId=state.cities[cityId].tile;selected=nil
   focus(tileId);showCityTab("build")
  end)
 end
 Atlas.guide(view,tutorialStep,tutorialCopy[tutorialStep],function() tutorialStep=0;redraw() end,guideAction)
 local blocked=(pendingAttack or pendingBuild) and "Confirm or cancel the current preview first."
 local groupCount=countGroup()
 Atlas.commands(view,state.turn,{
  order("NextArmy","Next army",nextArmy,not blocked,blocked or "Cycle to an army with orders remaining (Tab)."),
  order("SelectAll",groupCount>0 and ("Clear group ("..groupCount..")") or "Group all",function()
   if groupCount>0 then table.clear(groupSelection);redraw() else selectAll() end
  end,not blocked,blocked or "Select friendly armies and click a land tile to advance together."),
  order("Focus","Focus",function() focus(tileId) end,tileId~=nil,"Center the camera on the selection (F)."),
  order("EndTurn","End turn",function() request("end") end,not blocked,blocked or "Finish your orders and let the Rus take their turn."),
 })
 local t=tileId and state.tiles[tileId]
 local u=selected and state.units[selected]
 local target=pendingAttack and state.units[pendingAttack]
 if u and target then attackPanel(u,target)
 elseif cityId and state.cities[cityId] then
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
 if u and u.faction==state.playerFaction and not cityId and not pendingAttack then
  legal,paths=B.moveRange(state,u)
  for _,member in ipairs(groupMembers()) do
   if member~=u then
    for id,cost in pairs(B.moveRange(state,member)) do legal[id]=legal[id] or cost end
   end
  end
 end
 renderHighlights(hover)
 if tutorialStep==0 and not combatHintSeen and next(attackTiles) then
  combatHintSeen=true
  note("Coral hexes mark attack targets. Hover or tap to preview damage and retreat.")
 end
end
openGame=function()
 mode="game";Camera.pause(false);clear()
 Audio.scene("field")
 backdrop.Enabled=false
 view=Atlas.open(gui)
 for _,p in ipairs(view.layers) do keep(p) end
 banner=view.banner
 redraw()
 Atlas.enter(view.dock)
 task.delay(.35,function() if mode=="game" then renderHighlights() end end)
end
openPause=function()
 if busy then return end
 pendingBuild=nil
 pendingAttack=nil
 cityTab=nil
 mode="pause";Camera.pause(true);resetOverlays();clear()
 Audio.scene("pause")
 backdrop.Enabled=true
 local bg
 bg,banner=Front.dialog(gui,"Pause","Paused","Campaign paused",message,{
  {"Resume","Resume campaign",openGame,true},
  {"Audio","Audio settings",function() openAudio(true) end,true},
  {"AnimationSpeed","Animation speed · "..animationSpeed,function()
   animationSpeed=({Normal="Fast",Fast="Instant",Instant="Normal"})[animationSpeed]
   openPause()
  end,true},
  {"Save","Save session checkpoint",function() request("save") end,true},
  {"Restore","Restore session checkpoint",function() request("continue") end,save},
  {"MainMenu","Main menu",function() openMenu(false) end,true},
 })
 keep(bg)
end
openAudio=function(fromPause)
 mode="audio"
 clear()
 keep(Front.audio(gui,fromPause and openPause or function() openMenu(false) end))
end
openResult=function()
 mode="result";Camera.pause(true);resetOverlays();clear()
 backdrop.Enabled=true
 local win=state.result==state.playerFaction
 Audio.scene("result")
 Audio.outcome(win)
 local fallen=state.cities[win and state.enemyCapital or state.playerCapital].name
 local heading=(win and "Victory" or "Defeat").." · "..fallen.." falls"
 local stats=string.format("Turn %d  ·  Routed %d  ·  Captured %d  ·  Recruited %d",state.turn,
  state.stats.kills[state.playerFaction],state.stats.captures[state.playerFaction],state.stats.recruits[state.playerFaction])
 local bg
 bg,banner=Front.dialog(gui,"Result","Campaign Result",heading,stats,{
  {"Restart","Restart same map",function() request("start",{size=state.size,faction=state.playerFaction,seed=state.seed}) end,true},
  {"NewGame","Return to main menu",function() openMenu(false) end,true},
 },win and "victory" or "defeat")
 keep(bg)
end
local function mapSelect(id,picked,group,mouse)
 if pendingAttack then
  local target=state.units[pendingAttack]
  if target and target.tile==id then finishAttack() end
  return
 end
 if pendingBuild then
  if id==tileId then finishBuild() end
  return
 end
 local t=state.tiles[id]
 if not t then return end
 cityTab=nil
 local u=selected and state.units[selected]
 if u and u.faction==state.playerFaction and not cityId and id~=u.tile then
  local target=t.unit and state.units[t.unit]
  if attackTarget(u,t) and group~="Settlements" then
   pendingAttack=target.id
   if mouse and hover==id then finishAttack() else redraw() end
   return
  elseif group~="Settlements" and groupGoal(t) then
   local members=groupMembers()
   if #members>1 then
    local ids={}
    for _,member in ipairs(members) do table.insert(ids,member.id) end
    request("moveGroup",{units=ids,tile=id})
    return
   elseif legal[id] then request("move",{unit=u.id,tile=id});return end
  end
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
  if pendingBuild or pendingAttack then pendingBuild=nil;pendingAttack=nil;redraw();return end
  if mode=="game" then openPause() elseif mode=="pause" then openGame() end
  return
 end
 if processed or mode~="game" or busy or not state then return end
 if inp.KeyCode==Enum.KeyCode.Tab and not pendingBuild and not pendingAttack then nextArmy();return end
 if inp.KeyCode==Enum.KeyCode.F then focus(tileId);return end
 if inp.KeyCode==Enum.KeyCode.Return then
  if pendingBuild then finishBuild() elseif pendingAttack then finishAttack() end
  return
 end
 if inp.UserInputType==Enum.UserInputType.MouseButton1 then
  local id,picked,group=worldTile()
  if id then mapSelect(id,picked,group,true) end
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
 if mode~="game" or pendingBuild or pendingAttack or busy or not UIS.MouseEnabled then return end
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
  if next(groupSelection) or legal[old] or legal[id] or attackTiles[old] or attackTiles[id] then renderHover(id) end
 end
end)
Camera.start()
Scenery.start()
Audio.init()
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
