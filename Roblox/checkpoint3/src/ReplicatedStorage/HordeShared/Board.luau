local C=require(game.ReplicatedStorage.HordeShared.Config)
local B={}
function B.key(q,r) return q..":"..r end
function B.position(q,r)
 return C.FieldOrigin+Vector3.new((q+(r%2)*.5)*math.sqrt(3)*C.HexRadius,0,r*1.5*C.HexRadius)
end
local function axial(q,r) return q-math.floor(r/2),r end
function B.distance(a,b)
 local aq,ar=axial(a.q,a.r)
 local bq,br=axial(b.q,b.r)
 local q,r=aq-bq,ar-br
 return math.max(math.abs(q),math.abs(r),math.abs(q+r))
end
function B.neighbors(s,t)
 local q,r=axial(t.q,t.r)
 local list={}
 for _,d in ipairs({{1,0},{1,-1},{0,-1},{-1,0},{-1,1},{0,1}}) do
  local ar=r+d[2]
  local b=s.tiles[B.key(q+d[1]+math.floor(ar/2),ar)]
  if b then table.insert(list,b) end
 end
 return list
end
function B.moveRange(s,unit,occupancy)
 local best={[unit.tile]=0}
 local previous={}
 local open={{id=unit.tile,cost=0}}
 while #open>0 do
  local p=table.remove(open,1)
  if p.cost==best[p.id] then
   for _,t in ipairs(B.neighbors(s,s.tiles[p.id])) do
    local cost=C.Terrain[t.terrain].move+p.cost
    local occupied=occupancy and occupancy[t.id]
    if occupied==nil then occupied=t.unit end
    if cost<=unit.mp and not occupied and (not best[t.id] or cost<best[t.id]) then
     best[t.id]=cost;previous[t.id]=p.id
     table.insert(open,{id=t.id,cost=cost})
    end
   end
  end
 end
 best[unit.tile]=nil
 return best,previous
end
function B.groupMoves(s,units,goal)
 local queue={goal}
 local distance={[goal.id]=0}
 local index=1
 while index<=#queue do
  local tile=queue[index]
  index+=1
  for _,nextTile in ipairs(B.neighbors(s,tile)) do
   if distance[nextTile.id]==nil and C.Terrain[nextTile.terrain].move<99 then
    distance[nextTile.id]=distance[tile.id]+1
    table.insert(queue,nextTile)
   end
  end
 end
 local occupied,moves={},{}
 for _,u in ipairs(units) do
  if u.mp<=0 then continue end
  local originDistance=distance[u.tile] or math.huge
  local range=B.moveRange(s,u,occupied)
  local best
  local bestDistance,bestCost=originDistance,math.huge
  for id,cost in pairs(range) do
   local d=distance[id]
   if d and d<originDistance and (d<bestDistance or d==bestDistance and
     (cost<bestCost or cost==bestCost and id<best)) then
    best,bestDistance,bestCost=id,d,cost
   end
  end
  if best then
   occupied[u.tile]=false
   occupied[best]=true
   table.insert(moves,{unit=u.id,tile=best})
  end
 end
 return moves
end
function B.generate(n,seed,profile)
 profile=profile or C.MapProfiles[C.PrimaryMap]
 assert(profile.sizes[n],"Unsupported map size")
 local rng=Random.new(seed)
 local s={size=n,seed=seed,tiles={},order={},cities={},cityOrder={}}
 local mid=math.floor(n/2)
 local riverProfile=profile.rivers
 local northFord=riverProfile.fordFromNorth
 local southFord=n-riverProfile.fordFromSouth
 local function terrain(q,r)
  local x=rng:NextNumber()
  local river=mid+math.floor(math.sin(r*riverProfile.frequency)*riverProfile.amplitude)
  if q==river then
   if r==mid then return "Bridge" end
   if r==northFord or r==southFord then return "Ford" end
   return "Water"
  end
  if r==mid or r==northFord or r==southFord then
   return x<.52 and "Plains" or "Steppe"
  end
  if x<.075 and (r<mid-2 or r>mid+2) then return "Mountains" end
  if x<.25+(q>mid and .15 or 0) then return "Forest" end
  if x<.48 then return "Hills" end
  if x<.64 then return "Plains" end
  return "Steppe"
 end
 for r=0,n-1 do
  for q=0,n-1 do
   local id=B.key(q,r)
   local t={id=id,q=q,r=r,terrain=terrain(q,r),owner="neutral"}
   s.tiles[id]=t;table.insert(s.order,id)
  end
 end
 local rows={middle=mid,south=southFord}
 for _,site in ipairs(profile.settlements) do
  local q=site.fromCenter and mid+site.column or (site.column<0 and n+site.column or site.column)
  local tile=assert(s.tiles[B.key(q,rows[site.row])],"Invalid settlement coordinate")
  local owner=site.role and profile[site.role] or "neutral"
  local name=site.name or C.Civilizations[owner].capital
  tile.terrain=site.terrain;tile.city=site.id
  s.cities[site.id]={id=site.id,name=name,tile=tile.id,owner=owner,capital=site.role~=nil,
   level=1,population=site.role and 2 or 1,buildings={}}
  table.insert(s.cityOrder,site.id)
 end
 return s
end
return B
