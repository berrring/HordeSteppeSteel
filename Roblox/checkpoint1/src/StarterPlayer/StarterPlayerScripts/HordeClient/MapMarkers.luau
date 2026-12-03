local Run=game:GetService("RunService")
local Core=game:GetService("GuiService")
local S=require(script.Parent.UISkin)
local M={}
local names={archer="HA",light="LC",heavy="HC",spear="SP",infantry="IN"}
function M.new(playerGui)
 local root=Instance.new("ScreenGui");root.Name="HordeMapMarkers";root.ScreenInsets=Enum.ScreenInsets.None
 root.ResetOnSpawn=false;root.DisplayOrder=3;root.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;root.Parent=playerGui
 local entries={}
 local api={}
 function api.clear()
  table.clear(entries)
  root:ClearAllChildren()
 end
 local function marker(n,text,tile,delta,w,h,tint,active,pick,z)
  local q=S.button(root,n,text,UDim2.fromOffset(w,h),nil,pick,{size=z==2 and 10 or 11,primary=active,truncate=true})
  q.Visible=false;q.ZIndex=z;q.AnchorPoint=Vector2.new(.5,.5);q.BackgroundTransparency=active and 0 or .11
  local border=q:FindFirstChildWhichIsA("UIStroke")
  border.Color=tint;border.Thickness=1.2;border.Transparency=.25
  local line=S.block(root,"Marker leader",UDim2.fromOffset(0,1),nil,tint)
  line.AnchorPoint=Vector2.new(.5,.5);line.BackgroundTransparency=.28;line.Visible=false
  table.insert(entries,{leader=line,tile=tile,offset=delta,button=q,width=w,height=h,priority=z})
 end
 function api.draw(state,selected,onPick,compact)
  api.clear()
  local world=workspace:FindFirstChild("HordeWorld")
  local tiles=world and world:FindFirstChild("Tiles")
  if not tiles then return end
  for _,id in ipairs(state.order) do
   local province=state.tiles[id]
   local tile=tiles:FindFirstChild(id)
   if tile and tile:IsA("BasePart") then
    local tint=province.owner=="mongol" and S.C.brass or province.owner=="rus" and S.C.red or S.C.dim
    local name=province.name
    marker("Province_"..id,name,tile,Vector3.new(-.65,3.25,-1),math.clamp(#name*5+13,37,94),19,tint,false,
     function() onPick(id,true) end,2)
   end
  end
  for _,id in ipairs(state.unitOrder) do
   local u=state.units[id]
   local tile=u and tiles:FindFirstChild(u.tile)
   if tile and tile:IsA("BasePart") then
    local t=state.tiles[u.tile]
    marker("Army_"..id,string.format("%s  %d",names[u.kind],u.hp),tile,t.city and Vector3.new(1.95,1.52,2.32) or Vector3.new(.98,1.38,1.02),
     compact and 39 or 45,18,u.faction=="mongol" and S.C.brass or S.C.red,selected==id,function() onPick(u.tile,false) end,3)
   end
  end
  table.sort(entries,function(a,b) return a.priority>b.priority end)
 end
 local positions={}
 local offsets={Vector2.zero,Vector2.new(0,-23),Vector2.new(0,23),Vector2.new(-36,0),Vector2.new(36,0),
  Vector2.new(-36,-23),Vector2.new(36,-23),Vector2.new(-36,23),Vector2.new(36,23),
  Vector2.new(-64,0),Vector2.new(64,0),Vector2.new(0,-46),Vector2.new(0,46),Vector2.new(-55,46),Vector2.new(55,46),
  Vector2.new(-72,23),Vector2.new(72,23),Vector2.new(-72,-23),Vector2.new(72,-23),
  Vector2.new(-70,46),Vector2.new(70,46),Vector2.new(-35,64),Vector2.new(35,64),Vector2.new(0,68)}
 Run:BindToRenderStep("HordeTacticalMarkers",Enum.RenderPriority.Camera.Value+2,function()
  if #entries==0 then return end
  local camera=workspace.CurrentCamera
  if not camera then return end
  local t,b=Core:GetGuiInset()
  local vp=camera.ViewportSize
  table.clear(positions)
  for _,entry in ipairs(entries) do
   local p,inside=camera:WorldToViewportPoint(entry.tile.Position+entry.offset)
   local placed=false
   entry.leader.Visible=false
   if entry.tile.Parent and inside then
    local minY=math.min(vp.Y*.32,t.Y+112)
    for _,offset in ipairs(offsets) do
     local x=math.clamp(p.X+offset.X,entry.width/2+4,math.max(entry.width/2+4,vp.X-entry.width/2-4))
     local y=p.Y+offset.Y
     local clear=y>=minY and y<=vp.Y-b.Y-42
     if clear then
      for _,used in ipairs(positions) do
       if math.abs(x-used.x)<(entry.width+used.w)/2+3 and math.abs(y-used.y)<(entry.height+used.h)/2+3 then
        clear=false
        break
       end
      end
     end
     if clear then
      entry.button.Position=UDim2.fromOffset(x,y)
      local dx,dy=x-p.X,y-p.Y
      local distance=math.sqrt(dx*dx+dy*dy)
      if distance>entry.height then
       entry.leader.Position=UDim2.fromOffset((p.X+x)/2,(p.Y+y)/2)
       entry.leader.Size=UDim2.fromOffset(distance,1)
       entry.leader.Rotation=math.deg(math.atan2(dy,dx))
       entry.leader.Visible=true
      end
      table.insert(positions,{x=x,y=y,w=entry.width,h=entry.height})
      placed=true
      break
     end
    end
   end
   entry.button.Visible=placed
  end
 end)
 return api
end
return M
