local C=require(game.ReplicatedStorage.HordeShared.Config)
local B=require(game.ReplicatedStorage.HordeShared.Board)
local Combat={}
function Combat.cityDefense(city)
 if not city then return 0 end
 local profile=C.Civilizations[city.owner]
 local perks=profile and profile.perks
 return (city.capital and 2 or 1)+(perks and perks.cityDefense or 0)+(city.buildings.fortress and C.Buildings.fortress.defense or 0)
end
-- Pure calculation: previews and AI never mutate campaign state.
function Combat.calculate(s,u,target)
 local def,td=C.Units[u.kind],C.Units[target.kind]
 local tile=s.tiles[target.tile]
 local terrainDefense=C.Terrain[tile.terrain].def
 local cityDefense=Combat.cityDefense(tile.city and s.cities[tile.city])
 local bonus=u.kind=="spear" and td.mounted and 4 or 0
 local damage=math.min(target.hp,math.max(2,def.attack+bonus-math.floor((td.defense+terrainDefense+cityDefense)*.57)))
 local hp=target.hp-damage
 local result={attackerKind=u.kind,defenderKind=target.kind,damage=damage,hpBefore=target.hp,hpAfter=hp,
  defeated=hp==0,losses=hp==0 and 1 or 0,terrainDefense=terrainDefense,cityDefense=cityDefense,
  counterBonus=bonus,retreated=false,retreatBlocked=false,range=def.range}
 if hp>0 and hp<=target.maxHp*.3 then
  local origin=s.tiles[u.tile]
  local distance=B.distance(origin,tile)
  local best
  for _,n in ipairs(B.neighbors(s,tile)) do
   if not n.unit and n.owner==target.faction and C.Terrain[n.terrain].move<99 and B.distance(origin,n)>distance then
    if not best or n.id<best.id then best=n end
   end
  end
  if best then result.retreated=true;result.retreatFrom=tile.id;result.retreatTo=best.id
  else result.retreatBlocked=true end
 end
 return result
end
function Combat.describe(result)
 return C.Units[result.attackerKind].name.." → "..C.Units[result.defenderKind].name..": "..result.damage.." damage; "..
  result.losses.." unit lost; "..(result.retreated and "retreated to "..result.retreatTo or result.retreatBlocked and "retreat blocked" or result.defeated and "defeated" or "held position")..
  (result.counterBonus>0 and "; +"..result.counterBonus.." anti-cavalry" or "").."."
end
return Combat
