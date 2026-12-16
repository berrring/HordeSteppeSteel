local Tween=game:GetService("TweenService")
local C=require(game.ReplicatedStorage.HordeShared.Config)
local S=require(script.Parent.UISkin)
local Portrait=require(script.Parent.Portrait)
local Atlas={}
local bold=Enum.Font.GothamBold

local function plate(parent,name,size,position)
 local frame=S.frame(parent,name,size,position,S.Panel)
 frame.Active=true
 S.round(frame,10)
 S.stroke(frame)
 return frame
end

local function caption(parent,name,copy,size,position,sizePx,color)
 return S.label(parent,name,copy,size,position,{font=bold,size=sizePx or 11,color=color or S.Muted,wrap=true})
end

local function title(parent,name,copy,size,position)
 return S.label(parent,name,copy,size,position,{font=Enum.Font.Garamond,size=23,wrap=true})
end

local function help(button,copy,below)
 button:SetAttribute("Help",copy)
 local tooltip
 local function hide()
  if tooltip then tooltip:Destroy();tooltip=nil end
 end
 button.MouseEnter:Connect(function()
  hide()
  local gui=button:FindFirstAncestorWhichIsA("ScreenGui")
  if not gui then return end
  local size=gui.AbsoluteSize
  local pos=button.AbsolutePosition
  local width=math.min(238,size.X-16)
  local x=math.clamp(pos.X+button.AbsoluteSize.X*.5-width*.5,8,math.max(8,size.X-width-8))
  local y=below and pos.Y+button.AbsoluteSize.Y+5 or pos.Y-48
  tooltip=plate(gui,"Tooltip",UDim2.fromOffset(width,42),UDim2.fromOffset(x,math.max(0,y)))
  tooltip.Active=false
  tooltip.ZIndex=12
  local text=S.label(tooltip,"Help",copy,UDim2.new(1,-16,1,0),UDim2.fromOffset(8,0),{size=12,wrap=true})
  text.ZIndex=13
 end)
 button.MouseLeave:Connect(hide)
 button.Activated:Connect(hide)
 button.Destroying:Connect(hide)
end

local function button(parent,name,copy,size,position,callback,enabled,accent,tip)
 local b=S.button(parent,name,copy,size,position,callback,enabled,accent)
 if tip then help(b,tip,false) end
 return b
end

function Atlas.open(gui)
 local view={}
 view.top=plate(gui,"HordeHUD",UDim2.new(1,-16,0,41),UDim2.fromOffset(8,4))
 view.tutorial=plate(gui,"FieldGuide",UDim2.fromOffset(380,51),UDim2.fromOffset(8,51))
 view.dock=plate(gui,"CampaignContext",UDim2.new(1,-16,0,127),UDim2.new(.5,0,1,-7))
 view.dock.AnchorPoint=Vector2.new(.5,1)
 local limit=Instance.new("UISizeConstraint")
 limit.MaxSize=Vector2.new(704,166)
 limit.Parent=view.dock
 view.detail=S.frame(view.dock,"Details",UDim2.new(1,-12,1,-52),UDim2.fromOffset(6,5),S.Panel)
 view.commands=S.frame(view.dock,"CommandStrip",UDim2.new(1,-12,0,40),UDim2.new(0,6,1,-45),S.Panel)
 view.feed=plate(gui,"CampaignFeed",UDim2.new(1,-44,0,27),UDim2.new(.5,0,1,-123))
 view.feed.AnchorPoint=Vector2.new(.5,1)
 view.feed.BackgroundTransparency=.07
 view.feed.Active=false
 local feedLimit=Instance.new("UISizeConstraint")
 feedLimit.MaxSize=Vector2.new(526,27)
 feedLimit.Parent=view.feed
 local banner=caption(view.feed,"Message","",UDim2.new(1,-18,1,0),UDim2.fromOffset(9,0),11,S.Text)
 banner.TextXAlignment=Enum.TextXAlignment.Center
 view.banner=banner
 view.layers={view.top,view.tutorial,view.dock,view.feed}
 return view
end

function Atlas.layout(view,gui,shelf)
 local width,height=gui.AbsoluteSize.X,gui.AbsoluteSize.Y
 local cramped=height<440
 local dockHeight=shelf and 151 or (cramped and 104 or 110)
 view.dock.Size=UDim2.new(1,-16,0,dockHeight)
 view.feed.Position=UDim2.new(.5,0,1,-dockHeight-10)
 view.tutorial.Size=UDim2.fromOffset(math.min(width-16,400),cramped and 46 or 50)
 return dockHeight+7
end

function Atlas.status(view,copy,refresh)
 if not refresh and view.lastStatus==copy then return end
 view.lastStatus=copy
 view.statusToken=(view.statusToken or 0)+1
 local token=view.statusToken
 view.banner.Text=copy
 view.feed.Visible=copy~=""
 if copy~="" then
  task.delay(4.6,function()
   if view.feed.Parent and token==view.statusToken then view.feed.Visible=false end
  end)
 end
end

function Atlas.top(view,state,income,holdings,onPause)
 local top=view.top
 local track=top.AbsoluteSize.X
 local narrow=track<425
 local bank=state.resources[state.playerFaction]
 local signature={state.turn,holdings,narrow and 1 or 0}
 for _,key in ipairs(C.ResourceOrder) do
  table.insert(signature,bank[key])
  table.insert(signature,income and income[key] or 0)
 end
 local key=table.concat(signature,":")
 if view.topKey==key then return end
 view.topKey=key
 for _,child in ipairs(top:GetChildren()) do if child:IsA("GuiObject") then child:Destroy() end end
 local badgeWidth=narrow and 50 or 82
 caption(top,"Turn","TURN "..state.turn,UDim2.fromOffset(badgeWidth,22),UDim2.fromOffset(9,3),12,S.Gold)
 caption(top,"Holdings",holdings..(narrow and " tiles" or " holdings"),UDim2.fromOffset(badgeWidth,17),UDim2.fromOffset(9,24),10)
 local band=S.frame(top,"Resources",UDim2.new(1,-badgeWidth-73,1,-10),UDim2.fromOffset(badgeWidth+7,5),S.Panel)
 for i,key in ipairs(C.ResourceOrder) do
  local info=S.Resource[key]
  local amount=bank[key]
  local plus=income and ("+"..income[key]) or ""
  local chip=S.button(band,key,"",UDim2.new(1/3,-4,1,0),UDim2.fromScale((i-1)/3,0),function() end)
  local l=caption(chip,"Amount",amount.."  "..plus,UDim2.new(1,-2,0,17),UDim2.fromOffset(1,0),narrow and 11 or 13,info.color)
  l.TextXAlignment=Enum.TextXAlignment.Center
  local line=S.frame(chip,"ResourceLabel",UDim2.fromOffset(key=="wood" and 49 or 39,13),UDim2.new(.5,0,0,17))
  line.AnchorPoint=Vector2.new(.5,0)
  line.BackgroundTransparency=1
  S.resourceIcon(line,key,UDim2.fromOffset(0,1))
  caption(line,"Resource",info.name,UDim2.new(1,-13,1,0),UDim2.fromOffset(13,0),10)
  help(chip,info.help.." The + value is projected income next turn.",true)
  chip.Activated:Connect(function()
   Atlas.status(view,info.help.." The + value is projected income next turn.",true)
  end)
 end
 button(top,"Menu","Menu",UDim2.fromOffset(55,33),UDim2.new(1,-61,0,4),onPause,nil,nil,"Objective: capture Novgorod. Open campaign options.")
end

function Atlas.guide(view,step,copy,skip,action)
 local tutorial=view.tutorial
 if view.guideStep==step then return end
 view.guideStep=step
 for _,child in ipairs(tutorial:GetChildren()) do if child:IsA("GuiObject") then child:Destroy() end end
 tutorial.Visible=step>0
 if step==0 then return end
 local reserved=action and 126 or 55
 caption(tutorial,"Step","FIELD GUIDE  "..step.."/4",UDim2.new(1,-reserved,0,14),UDim2.fromOffset(8,2),10,S.Gold)
 S.label(tutorial,"Instruction",copy,UDim2.new(1,-reserved,1,-17),UDim2.fromOffset(8,15),{size=11,wrap=true})
 if action then
  button(tutorial,"GuideAction",action.text,UDim2.fromOffset(68,35),UDim2.new(1,-117,.5,-17),action.run,true,true).TextSize=11
 end
 button(tutorial,"Skip","Skip",UDim2.fromOffset(42,35),UDim2.new(1,-46,.5,-17),skip).TextSize=11
end

function Atlas.commands(view,turn,actions)
 local p=view.commands
 p:ClearAllChildren()
 for i,entry in ipairs(actions) do
  local b=button(p,entry.name,entry.text,UDim2.new(i==4 and .30 or .233,-4,1,0),
   UDim2.fromScale((i-1)*.233,0),entry.run,entry.enabled,i==4,entry.help)
  if entry.enabled==false and entry.help then
   b.Activated:Connect(function() Atlas.status(view,entry.help,true) end)
  end
  if i==4 then b:SetAttribute("Turn",turn) end
 end
end

function Atlas.detail(view,info,actions)
 local p=view.detail
 p:ClearAllChildren()
 Portrait.show(p,"Portrait",info.asset,UDim2.new(0,44,1,-6),UDim2.fromOffset(0,1),info.mark)
 local singleRow=#actions>=2 and p.AbsoluteSize.X>=550
 local actionWidth=#actions>0 and (singleRow and #actions>2 and .43 or .36) or 0
 local name=title(p,"Title",info.name,UDim2.new(1-actionWidth,-51,0,18),UDim2.fromOffset(50,0))
 name.TextScaled=true
 local constraint=Instance.new("UITextSizeConstraint")
 constraint.MinTextSize=10
 constraint.MaxTextSize=20
 constraint.Parent=name
 local line=caption(p,"Status",info.status,UDim2.new(1-actionWidth,-51,0,13),UDim2.fromOffset(50,17),10,info.color or S.Gold)
 line.TextWrapped=false
 line.TextTruncate=Enum.TextTruncate.AtEnd
 local stats=caption(p,"Stats",info.stats,UDim2.new(1-actionWidth,-53,1,-31),UDim2.fromOffset(50,29),11)
 stats.TextYAlignment=Enum.TextYAlignment.Top
 if info.hp then
  local track=S.frame(p,"HealthTrack",UDim2.new(1-actionWidth,-54,0,3),UDim2.new(0,50,1,-3),S.Ink)
  S.round(track,2)
  S.round(S.frame(track,"HealthRemaining",UDim2.fromScale(info.hp,1),nil,info.color or S.Teal),2)
 end
 for i,entry in ipairs(actions) do
  local pair=#actions>=3 and (#actions==4 or i<=2)
  local row=#actions>=3 and math.floor((i-1)/2) or i-1
  local column=pair and ((i-1)%2)*actionWidth/2 or 0
  local rows=(#actions==1 or singleRow) and 1 or 2
  local width=pair and actionWidth/2 or actionWidth
  if singleRow then
   width=actionWidth/#actions
   column=(i-1)*width
   row=0
  end
  local b=button(p,entry.name,entry.text,UDim2.new(width,-4,1/rows,-2),
   UDim2.new(1-actionWidth+column,1,row*.5,0),entry.run,entry.enabled,entry.accent,entry.help)
  b.TextSize=11
  if entry.enabled==false and entry.help then b.Activated:Connect(function() Atlas.status(view,entry.help,true) end) end
 end
end

local function shelfCard(view,parent,entry,width)
 local card=button(parent,entry.name,"",UDim2.new(0,width,1,-6),nil,entry.run,entry.enabled,false)
 local enabled=entry.enabled~=false
 if entry.asset then
  Portrait.show(card,"Portrait",entry.asset,UDim2.fromOffset(34,33),UDim2.fromOffset(5,4))
 end
 local x=entry.asset and 44 or 7
 caption(card,"Name",entry.text,UDim2.new(1,-x-3,0,21),UDim2.fromOffset(x,2),11,enabled and S.Text or S.Muted)
 caption(card,"Cost",entry.cost,UDim2.new(1,-x-3,0,17),UDim2.fromOffset(x,23),11,S.Gold)
 local reason=caption(card,"Availability",entry.reason or entry.summary,UDim2.new(1,-12,1,-41),UDim2.fromOffset(6,40),10,enabled and S.Teal or S.Muted)
 reason.TextYAlignment=Enum.TextYAlignment.Top
 if entry.help then
  -- The tooltip lives outside the clipped scrolling shelf.
  help(card,entry.help,false)
  if not enabled then card.Activated:Connect(function() Atlas.status(view,entry.reason or entry.help,true) end) end
 end
 return card
end

function Atlas.shelf(view,name,options,recruit,build,close)
 local p=view.detail
 p:ClearAllChildren()
 local label=title(p,"Title",name,UDim2.new(.37,-5,0,28),UDim2.fromOffset(3,0))
 label.TextScaled=true
 local cap=Instance.new("UITextSizeConstraint")
 cap.MaxTextSize=21
 cap.MinTextSize=10
 cap.Parent=label
 for i,entry in ipairs({recruit,build,close}) do
  button(p,entry.name,entry.text,UDim2.new(.21,-4,0,28),UDim2.fromScale(.37+(i-1)*.21,0),
   entry.run,true,entry.accent).TextSize=11
 end
 local scroll=Instance.new("ScrollingFrame")
 scroll.Name="Options"
 scroll.BackgroundTransparency=1
 scroll.BorderSizePixel=0
 scroll.Position=UDim2.fromOffset(0,33)
 scroll.Size=UDim2.new(1,0,1,-33)
 scroll.CanvasSize=UDim2.new()
 scroll.AutomaticCanvasSize=Enum.AutomaticSize.X
 scroll.ScrollingDirection=Enum.ScrollingDirection.X
 scroll.ScrollBarThickness=4
 scroll.ScrollBarImageColor3=S.Gold
 scroll.Parent=p
 local layout=S.list(scroll,5)
 layout.FillDirection=Enum.FillDirection.Horizontal
 local width=math.clamp(math.floor((p.AbsoluteSize.X-20)/#options),132,228)
 for _,entry in ipairs(options) do shelfCard(view,scroll,entry,width) end
end

function Atlas.enter(panel)
 local goal=panel.Position
 panel.Position=goal+UDim2.fromOffset(0,5)
 Tween:Create(panel,TweenInfo.new(.18,Enum.EasingStyle.Quad),{Position=goal}):Play()
end
return Atlas
