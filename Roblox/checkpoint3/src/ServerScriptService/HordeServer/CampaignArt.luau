local C = require(game.ReplicatedStorage.HordeShared.Config)
local kit = game.ServerStorage:WaitForChild("FrontierMeshes")
local A = {}

function A.mesh(name, pose, scale)
 local template = assert(kit:FindFirstChild(name), "Missing imported mesh "..name)
 local mesh = template:Clone()
 mesh.Size *= scale or 1
 mesh.CFrame = pose * CFrame.new(0,mesh.Size.Y/2,0)
 mesh.Anchored = true
 mesh.CanCollide = false
 mesh.CanTouch = false
 mesh.CanQuery = false
 mesh.Color = Color3.new(1,1,1)
 return mesh
end

function A.group(name, pose, scale)
 local model = Instance.new("Model")
 model.Name = name
 model.WorldPivot = pose
 local mesh = A.mesh(name,pose,scale)
 mesh.Parent = model
 return model,mesh
end
return A
