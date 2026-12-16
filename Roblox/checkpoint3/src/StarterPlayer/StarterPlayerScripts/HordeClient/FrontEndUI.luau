local C=require(game.ReplicatedStorage.HordeShared.Config)
local S=require(script.Parent.UISkin)
local Audio=require(script.Parent.CampaignAudio)
local Portrait=require(script.Parent.Portrait)
local Stage=require(script.Parent.FeatureStage)
local Front={}
local BOLD=Enum.Font.GothamBold

local function label(parent,name,copy,size,position,px,color,font)
 return S.label(parent,name,copy,size,position,{size=px,color=color,font=font,wrap=true})
end
local function rule(parent,position,size)
 local f=S.frame(parent,"Rule",size,position,S.Line)
 f.BackgroundTransparency=.24
end
function Front.background(gui,name)
 local bg=S.frame(gui,name,UDim2.fromScale(1,1),nil,S.Ink)
 local gradient=Instance.new("UIGradient")
 gradient.Color=ColorSequence.new(Color3.fromHex("142020"),Color3.fromHex("404530"))
 gradient.Rotation=22
 gradient.Parent=bg
 return bg
end
local function stagePanel(parent,scene,size,position)
 local art=S.frame(parent,"Eastern Frontier",size,position,Color3.new(1,1,1))
 art.ClipsDescendants=true
 S.round(art,10)
 S.stroke(art,scene=="defeat" and S.Danger or S.Gold,.64)
 local gradient=Instance.new("UIGradient")
 gradient.Color=scene=="defeat" and ColorSequence.new(Color3.fromHex("664D47"),Color3.fromHex("273439"))
  or ColorSequence.new(Color3.fromHex("728477"),Color3.fromHex("C39763"))
 gradient.Rotation=84
 gradient.Parent=art
 local sun=S.frame(art,"Horizon light",UDim2.fromScale(.27,.27),UDim2.fromScale(.56,.16),
  scene=="defeat" and Color3.fromHex("D19B82") or Color3.fromHex("FBDDA6"))
 sun.BackgroundTransparency=.20
 S.round(sun,100)
 local disc=Instance.new("UIAspectRatioConstraint")
 disc.Parent=sun
 Stage.mount(art,scene)
 return art
end
function Front.panel(bg,name,w,h)
 local p=S.frame(bg,name,UDim2.new(1,-22,1,-18),UDim2.fromScale(.5,.5),S.Panel)
 p.AnchorPoint=Vector2.new(.5,.5)
 local max=Instance.new("UISizeConstraint")
 max.MaxSize=Vector2.new(w,h)
 max.Parent=p
 S.round(p,14)
 S.stroke(p)
 return p
end
local function limit(label,min,max)
 label.TextScaled=true
 local cap=Instance.new("UITextSizeConstraint")
 cap.MinTextSize=min
 cap.MaxTextSize=max
 cap.Parent=label
end
local function textScroller(p,name,footer,height)
 local body=Instance.new("ScrollingFrame")
 body.Name=name
 body.BackgroundTransparency=1
 body.BorderSizePixel=0
 body.ScrollBarThickness=4
 body.ScrollBarImageColor3=S.Gold
 body.ScrollingDirection=Enum.ScrollingDirection.Y
 body.CanvasSize=UDim2.fromOffset(0,height)
 body.Size=UDim2.new(1,-6,1,-footer)
 body.Parent=p
 return body
end
function Front.menu(gui,options)
 local bg=Front.background(gui,"FrontEnd")
 local setup=options.setup
 local compact=gui.AbsoluteSize.Y<375
 local p=Front.panel(bg,"Campaign Setup",setup and 720 or 780,setup and (options.skirmish and 475 or 330) or 455)
 local narrow=gui.AbsoluteSize.X<550
 if not setup then
  stagePanel(p,"title",UDim2.new(narrow and .47 or .54,-12,1,-22),
   UDim2.new(narrow and .53 or .46,0,0,11))
  local body=compact and textScroller(p,"MenuContent",6,307) or p
  local left=narrow and .53 or .46
  local top=compact and 15 or 29
  local actions=compact and 138 or 229
  local brand=label(body,"Brand","HORDE",UDim2.new(left,-29,0,compact and 42 or 66),UDim2.fromOffset(15,top+13),49,S.Text,Enum.Font.Garamond)
  limit(brand,19,compact and 42 or 62)
  label(body,"Subtitle","STEPPE & STEEL",UDim2.new(left,-25,0,24),UDim2.fromOffset(17,top+(compact and 51 or 78)),narrow and 12 or 15,S.Gold,BOLD)
  rule(body,UDim2.fromOffset(17,top+(compact and 78 or 110)),UDim2.new(left,-36,0,1))
  local intro=label(body,"Introduction","Lead your armies across the Eastern Frontier and capture Novgorod.",UDim2.new(left,-32,0,compact and 31 or 52),
   UDim2.fromOffset(17,top+(compact and 82 or 117)),compact and 11 or 14,S.Muted)
  intro.TextYAlignment=Enum.TextYAlignment.Top
  S.button(body,"NewGame","New campaign",UDim2.new(left,-30,0,40),UDim2.fromOffset(15,actions),options.newGame,true,true)
  S.button(body,"Continue","Continue checkpoint",UDim2.new(left,-30,0,38),UDim2.fromOffset(15,actions+46),options.continue,options.save)
  local msg=options.save and "Resume your checkpoint in this server session." or "No checkpoint saved in this server session."
  local banner=label(body,"Message",msg,UDim2.new(left,-30,0,34),UDim2.fromOffset(15,actions+88),11,S.Muted)
  S.button(body,"Audio","Audio settings",UDim2.new(left,-30,0,36),UDim2.fromOffset(15,actions+126),options.audio)
  return bg,banner
 end
 local row=compact and 65 or 75
 local ids=options.skirmish and C.FactionOrder or {"mongol","rus"}
 local mapY=66+math.ceil(#ids/2)*(row+4)
 local body=textScroller(p,"Options",52,mapY+108)
 label(body,"Title","The Eastern Frontier",UDim2.new(1,-30,0,35),UDim2.fromOffset(14,6),28,S.Text,Enum.Font.Garamond)
 label(body,"Objective","PLAY THE MONGOL CAMPAIGN  ·  CAPTURE NOVGOROD",UDim2.new(1,-30,0,20),UDim2.fromOffset(14,39),10,S.Gold,BOLD)
 for i,id in ipairs(ids) do
  local fact=C.Factions[id]
  local profile=C.Civilizations[id]
  local chosen=id==options.faction
  local x=(i-1)%2
  local height=66+math.floor((i-1)/2)*(row+4)
  local pick=S.button(body,"Faction "..id,"",UDim2.new(.5,-19,0,row),UDim2.new(x*.5,x==0 and 13 or 6,0,height),
   function() options.factionChanged(id) end,id~="rus",false)
  S.stroke(pick,chosen and S.Gold or fact.color,chosen and .12 or .62)
  local pictureWidth=narrow and 35 or 53
  local align=pictureWidth+12
  Portrait.show(pick,"Architecture",profile.capitalArt,UDim2.new(0,pictureWidth,1,-12),UDim2.fromOffset(5,6))
  label(pick,"Civilization",fact.name,UDim2.new(1,-align-5,0,27),UDim2.fromOffset(align,3),narrow and 11 or 13,S.Text,BOLD)
  label(pick,"Role",id=="rus" and "AI opponent" or chosen and "Selected" or "Playable",UDim2.new(1,-align-5,0,13),UDim2.fromOffset(align,30),10,chosen and S.Gold or S.Muted,BOLD)
  local perks=label(pick,"Perks",fact.description,UDim2.new(1,-align-5,1,-44),UDim2.fromOffset(align,43),narrow and 9 or 10,S.Muted)
  perks.TextYAlignment=Enum.TextYAlignment.Top
 end
 label(body,"MapSize","MAP SIZE",UDim2.new(.58,0,0,18),UDim2.fromOffset(14,mapY+3),11,S.Gold,BOLD)
 label(body,"SeedLabel","MAP SEED  ·  OPTIONAL",UDim2.new(.40,-9,0,18),UDim2.new(.60,0,0,mapY+3),narrow and 9 or 11,S.Gold,BOLD)
 for i,n in ipairs({12,14,16}) do
  S.button(body,"Map"..n,n.." × "..n,UDim2.new(.19,-7,0,36),UDim2.new((i-1)*.19,14,0,mapY+25),
   function() options.sizeChanged(n) end,true,options.size==n)
 end
 local seed=Instance.new("TextBox")
 seed.Name="Seed"
 seed.PlaceholderText="Random seed"
 seed.Text=options.seed
 seed.ClearTextOnFocus=false
 seed.TextSize=13
 seed.Font=Enum.Font.Gotham
 seed.TextColor3=S.Text
 seed.PlaceholderColor3=S.Muted
 seed.BackgroundColor3=S.Ink
 seed.Size=UDim2.new(.40,-13,0,36)
 seed.Position=UDim2.new(.60,0,0,mapY+25)
 seed.Parent=body
 S.round(seed,8)
 S.stroke(seed)
 seed:GetPropertyChangedSignal("Text"):Connect(function() options.seedChanged(seed.Text) end)
 local banner=label(body,"Message","",UDim2.new(1,-30,0,34),UDim2.fromOffset(14,mapY+66),11,S.Gold)
 rule(p,UDim2.new(0,13,1,-51),UDim2.new(1,-26,0,1))
 S.button(p,"Back","Back",UDim2.new(.31,-12,0,38),UDim2.new(0,13,1,-44),options.back)
 S.button(p,"Start","Start campaign",UDim2.new(.69,-15,0,38),UDim2.new(.31,2,1,-44),function()
  options.start(tonumber(seed.Text))
 end,true,true)
 return bg,banner
end

function Front.dialog(gui,name,panelName,heading,copy,actions,scene)
 local bg=Front.background(gui,name)
 local p=Front.panel(bg,panelName,scene and 720 or 432,scene and 375 or 330)
 local body=textScroller(p,"Content",5,100+#actions*47+4)
 if scene then
  body.Size=UDim2.new(.55,-6,1,-5)
  stagePanel(p,scene,UDim2.new(.45,-10,1,-20),UDim2.new(.55,0,0,10))
 end
 label(body,"Title",heading,UDim2.new(1,-30,0,39),UDim2.fromOffset(15,8),scene and 23 or 26,
  scene=="defeat" and S.Danger or scene=="victory" and S.Gold or S.Text,Enum.Font.Garamond)
 local info=label(body,"Message",copy,UDim2.new(1,-30,0,49),UDim2.fromOffset(15,47),12,S.Muted)
 for i,action in ipairs(actions) do
  S.button(body,action[1],action[2],UDim2.new(1,-30,0,40),UDim2.fromOffset(15,98+(i-1)*47),action[3],action[4],i==1)
 end
 return bg,info
end
function Front.audio(gui,onBack)
 local bg=Front.background(gui,"AudioSettings")
 local p=Front.panel(bg,"Mixer",420,284)
 local body=textScroller(p,"Content",6,266)
 label(body,"Title","Audio settings",UDim2.new(1,-30,0,35),UDim2.fromOffset(15,8),26,S.Text,Enum.Font.Garamond)
 for i,bus in ipairs({"Music","Effects"}) do
  local name=bus=="Music" and "Music" or "Effects"
  local available=bus~="Music"
  local y=50+(i-1)*78
  local level=label(body,bus,name,UDim2.new(1,-32,0,23),UDim2.fromOffset(15,y),13,S.Text,BOLD)
  local mute
  local function refresh()
   local volume,muted=Audio.level(bus)
   level.Text=available and ("%s  ·  %d%%"):format(name,math.round(volume*100)) or "Music · No track in this Alpha"
   mute.Text=muted and "Unmute" or "Mute"
  end
  for j,step in ipairs({-.1,.1}) do
   S.button(body,bus..(j==1 and "Down" or "Up"),j==1 and "− 10%" or "+ 10%",
    UDim2.new(.22,-6,0,33),UDim2.new((j-1)*.22,15,0,y+27),function()
    Audio.adjust(bus,step)
    refresh()
   end,available)
  end
  mute=S.button(body,bus.."Mute","Mute",UDim2.new(.56,-22,0,33),UDim2.new(.44,15,0,y+27),function()
   Audio.mute(bus)
   refresh()
  end,available)
  refresh()
 end
 S.button(body,"Back","Back",UDim2.new(1,-32,0,36),UDim2.fromOffset(15,220),onBack,true,true)
 return bg
end
return Front
