local C=require(game.ReplicatedStorage.HordeShared.Config)
local B=require(game.ReplicatedStorage.HordeShared.Board)
local E={}
function E.cityIncome(city)
 local yield={gold=0,food=0,wood=0}
 if city.owner=="neutral" then return yield end
 yield.gold=city.capital and 6 or 4
 yield.food=4
 yield.wood=3
 for _,kind in ipairs(C.BuildingOrder) do
  if city.buildings[kind] then
   for key,value in pairs(C.Buildings[kind].income or {}) do yield[key]+=value end
  end
 end
 return yield
end
function E.afford(s,f,cost)
 for _,key in ipairs(C.ResourceOrder) do
  local missing=(cost[key] or 0)-s.resources[f][key]
  if missing>0 then return false,"Need "..missing.." more "..key.."." end
 end
 return true
end
function E.recruitTile(s,city)
 local t=s.tiles[city.tile]
 if not t.unit then return t end
 for _,v in ipairs(B.neighbors(s,t)) do
  if not v.unit and v.owner==city.owner and C.Terrain[v.terrain].move<99 then return v end
 end
end
function E.eligible(s,f,cityId,kind,operation)
 if s.result then return false,"Campaign has ended." end
 if s.active~=f then return false,"Wait for your turn." end
 local city=s.cities[cityId]
 if not city or city.owner~=f then return false,"Select a friendly city." end
 local definitions=operation=="build" and C.Buildings or operation=="recruit" and C.Units
 local def=definitions and definitions[kind]
 if not def then return false,"Unknown action." end
 if operation=="build" then
  if city.buildings[kind] then return false,"Already built." end
  if city.built==s.turn then return false,"This city already built this turn." end
 else
  local roster=C.Civilizations[f].recruit
  if roster and not table.find(roster,kind) then return false,"This civilization cannot recruit that unit." end
  if city.recruited==s.turn then return false,"This city already recruited this turn." end
  local count=0
  for _,u in pairs(s.units) do if u.faction==f then count+=1 end end
  if count>=C.MaxUnits then return false,"Army limit reached." end
  if not E.recruitTile(s,city) then return false,"Clear a city or adjacent friendly tile." end
 end
 return E.afford(s,f,def.cost)
end
return E
