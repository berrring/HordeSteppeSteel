-- Run once in Studio Edit after packing the World Visuals place, then save.
-- The place ships the resulting hex; clients only clone it from a pool.
local storage=game:GetService("ReplicatedStorage")
local details=storage:WaitForChild("FrontierDetails")
local kit=game:GetService("ServerStorage"):WaitForChild("FrontierMeshes")

if not details:FindFirstChild("Hills") then
 kit.Hills:Clone().Parent=details
end
if not details:FindFirstChild("HexMask") then
 local function strip(angle)
  local part=Instance.new("Part")
  part.Size=Vector3.new(math.sqrt(3),.1,4)
  part.CFrame=CFrame.Angles(0,math.rad(angle),0)
  return part
 end
 local a,b,c=strip(0),strip(60),strip(-60)
 local geometry=game:GetService("GeometryService")
 local options={
  CollisionFidelity=Enum.CollisionFidelity.Box,SplitApart=false,
 }
 local diagonal=assert(geometry:IntersectAsync(a,{b},options)[1])
 local surfaces=geometry:IntersectAsync(diagonal,{c},options)
 diagonal:Destroy()
 a:Destroy();b:Destroy();c:Destroy()
 local hex=assert(surfaces[1],"Could not create a hex mask")
 assert(#surfaces==1 and hex:IsA("PartOperation"))
 assert(math.abs(hex.Size.Z-2)<.02 and math.abs(hex.Size.X-math.sqrt(3))<.02,"Generated mask is not a regular hex")
 hex.Name="HexMask"
 hex.UsePartColor=true
 hex.Anchored=true
 hex.CanCollide=false;hex.CanTouch=false;hex.CanQuery=false;hex.CastShadow=false
 hex.Parent=details
end
game:GetService("ChangeHistoryService"):SetWaypoint("Prepared world visuals templates")
return details.HexMask.Size
