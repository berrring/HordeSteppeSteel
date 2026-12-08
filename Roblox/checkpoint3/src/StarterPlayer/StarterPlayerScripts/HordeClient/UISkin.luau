local C=require(game.ReplicatedStorage.HordeShared.Config)
local Tween=game:GetService("TweenService")
local Audio=require(script.Parent.CampaignAudio)
local S={}
S.Text=Color3.fromHex("FFF1D8")
S.Gold=Color3.fromHex("F1CA78")
S.Muted=Color3.fromHex("C7C0B0")
S.Ink=Color3.fromHex("151D1C")
S.Panel=Color3.fromHex("212C29")
S.Tile=Color3.fromHex("35413A")
S.Line=Color3.fromHex("827255")
S.Teal=Color3.fromHex("A4D9BD")
S.Danger=Color3.fromHex("F2AD98")
S.Resource={
 gold={name="Gold",abbreviation="g",color=S.Gold,help="Gold pays for recruitment and construction."},
 food={name="Food",abbreviation="f",color=Color3.fromHex("C5DA9D"),help="Food is spent when you recruit armies."},
 wood={name="Timber",abbreviation="t",color=Color3.fromHex("E3B099"),help="Timber pays for structures and heavy cavalry."},
}
function S.round(p,n)
 local r=Instance.new("UICorner");r.CornerRadius=UDim.new(0,n or 8);r.Parent=p
end
function S.stroke(p,color,transparency)
 local a=Instance.new("UIStroke");a.Color=color or S.Line;a.Transparency=transparency or .24;a.Thickness=1;a.Parent=p
 a.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
 return a
end
function S.frame(p,n,size,pos,bg)
 local f=Instance.new("Frame");f.Name=n;f.Size=size;f.Position=pos or UDim2.new()
 f.BackgroundColor3=bg or S.Panel;f.BorderSizePixel=0;f.Parent=p
 return f
end
function S.label(p,n,text,size,pos,style)
 local l=Instance.new("TextLabel");l.Name=n;l.Text=text;l.Size=size;l.Position=pos or UDim2.new()
 l.BackgroundTransparency=1;l.TextXAlignment=Enum.TextXAlignment.Left
 l.Font=style and style.font or Enum.Font.Gotham
 l.TextColor3=style and style.color or S.Text
 l.TextSize=style and style.size or 15
 l.TextWrapped=style and style.wrap or false
 l.Parent=p;return l
end
function S.button(p,n,text,size,pos,callback,enabled,accent)
 local active=enabled~=false
 local t=Instance.new("TextButton");t.Name=n;t.Text=text;t.Size=size;t.Position=pos or UDim2.new()
 t.Font=Enum.Font.GothamBold;t.TextSize=13;t.TextColor3=active and (accent and S.Ink or S.Text) or S.Muted
 t.TextWrapped=true;t.AutoButtonColor=false;t.Active=true;t.Selectable=active
 local color=active and (accent and S.Gold or S.Tile) or S.Panel
 t.BackgroundColor3=color
 t.BorderSizePixel=0;t.Parent=p;S.round(t,8)
 S.stroke(t,accent and S.Gold or S.Line,.36)
 if active then
  t.Activated:Connect(function()
   Audio.cue("ui")
   callback()
  end)
  local transition
  local function tint(amount)
   if transition then transition:Cancel() end
   transition=Tween:Create(t,TweenInfo.new(.12),{BackgroundColor3=color:Lerp(Color3.new(1,1,1),amount)})
   transition:Play()
  end
  t.MouseEnter:Connect(function() tint(.14) end)
  t.MouseLeave:Connect(function() tint(0) end)
 end
 return t
end
function S.list(p,pad)
 local a=Instance.new("UIListLayout");a.Padding=UDim.new(0,pad or 5);a.SortOrder=Enum.SortOrder.LayoutOrder;a.Parent=p;return a
end
function S.resourceIcon(parent,key,position)
 local icon=S.frame(parent,"Icon",UDim2.fromOffset(12,12),position)
 icon.BackgroundTransparency=1
 local color=S.Resource[key].color
 local function shape(x,y,w,h,rotation)
  local f=S.frame(icon,"Mark",UDim2.fromOffset(w,h),UDim2.fromOffset(x,y),color)
  f.Rotation=rotation
  S.round(f,1)
 end
 if key=="gold" then
  shape(3,2,8,8,45)
 elseif key=="food" then
  shape(5,1,2,10,11)
  shape(3,2,3,5,-38)
  shape(7,3,3,4,42)
  shape(2,6,3,4,-32)
 else
  shape(3,2,8,3,-18)
  shape(1,7,9,3,-18)
 end
end
function S.cost(cost)
 local s={}
 for _,key in ipairs(C.ResourceOrder) do
  if cost[key] then table.insert(s,cost[key]..S.Resource[key].abbreviation) end
 end
 return table.concat(s,"  ·  ")
end
function S.costHelp(cost)
 local s={}
 for _,key in ipairs(C.ResourceOrder) do
  if cost[key] then table.insert(s,cost[key].." "..S.Resource[key].name:lower()) end
 end
 return table.concat(s,", ")
end
return S
