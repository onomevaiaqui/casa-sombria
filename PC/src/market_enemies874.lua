local M={enemies={}}
local market=require('market350')
local factory=require('street_enemy744')
local save=require('save680')
-- Activation rectangles, pursuit bounds and turns around the produce islands.
local zones={
 {-.25,17.7,1.57,{{-1,16.9,3.7,19.1}}, {-1,16.65,4.55,19},
  {{.45,17.05},{.45,18.65},{2.65,18.65},{2.65,17.05},{4.4,17.05},{4.4,18.65}}},
 {7.6,18.3,-1.57,{{4.8,17.8,8.3,19.1},{8.3,18.4,10.5,19.1}}, {4.6,16.55,10.5,19},
  {{5.25,18.65},{7.5,18.65},{7.5,17.05},{5.25,17.05}}},
 {-.25,13,0,{{-1,11.4,.3,14.5},{.3,12.65,4.4,13.5}}, {-1,9.6,4.6,16.5},
  {{0,11.35},{0,15.05},{.32,13.30},{1.5,13.30},{3.58,13.30},{3.5,13.30},{3.2,15.05}}},
 {4.3,4.2,2.1,{{3.5,3.5,6.4,6.55},{6.4,4.3,10.5,6.55}}, {3.6,3.48,10.5,6.48},
  {{4.4,5.3},{6,5.3},{8.8,5.3}}}
}
local function inside(b,x,y)return x>=b[1] and y>=b[2] and x<=b[3] and y<=b[4] end
local function clear(ax,ay,bx,by,walk)
 local n=math.ceil(math.max(math.abs(bx-ax),math.abs(by-ay))/.08)
 for i=1,n-1 do
  if not walk(ax+(bx-ax)*i/n,ay+(by-ay)*i/n)then return false end
 end
 return true
end
-- Cache only links between fixed corners. Moving endpoints always use live collision.
local function navigator(e,zone)
 local points,links=zone[6],nil
 local function sees(a,b)return clear(a[1],a[2],b[1],b[2],e.walk)end
 return function(x,y)
  e.path=nil
  if clear(e.x,e.y,x,y,e.walk)then return x,y end
  if not links then
   links={}
   for i,a in ipairs(points)do
    links[i]={}
    for j,b in ipairs(points)do
     if i~=j and e.walk(b[1],b[2]) and sees(a,b)then table.insert(links[i],j)end
    end
   end
  end
  local q,seen={},{}
  for i,a in ipairs(points)do
   if e.walk(a[1],a[2]) and sees({e.x,e.y},a)then q[#q+1]=i;seen[i]=i end
  end
  local k=1
  while k<=#q do
   local i=q[k];k=k+1
   if sees(points[i],{x,y})then
    local p=points[seen[i]];e.path=true;return p[1],p[2]
   end
   for _,j in ipairs(links[i])do if not seen[j]then seen[j]=seen[i];q[#q+1]=j end end
  end
  return e.x,e.y
 end
end
local order={}
for i,z in ipairs(zones)do
 local e=factory.create(z[1],z[2],2,{clothes=true,turnMargin=0,room='market'})
 e.walk=function(x,y)return inside(z[5],x,y) and (i~=4 or market.room(x,y)=='estoque') and market.walkable(x,y)end
 e.navigate=navigator(e,z)
 M.enemies[i]=e;order[i]=e
end
function M.bind(session)
 if M.session==session then return end
 M.session=session
 for i,e in ipairs(M.enemies)do
  e.bind(session);e.angle=zones[i][3]
  save.applyEnemy('kennedy874_'..i,e)
 end
end
function M.capture(session,out)
 M.bind(session)
 for i,e in ipairs(M.enemies)do out['kennedy874_'..i]=save.primitives(e) end
end
function M.tick(dt,x,y,paused)
 if paused then return end
 for i,e in ipairs(M.enemies)do
  if not e.awake then
   for _,r in ipairs(zones[i][4])do if inside(r,x,y) and e.walk(x,y)then e.awake=true;break end end
  end
  if e.awake then
   if e.hp<=0 or e.walk(x,y)then e.tick(dt,x,y,false,e.walk)
   elseif e.state=='attack'then e.state='walk';e.time=0;e.cooldown=.45 end
  end
 end
end
function M.blocks(x,y)
 for _,e in ipairs(M.enemies)do if e.blocks(x,y)then return true end end
 return false
end
function M.target(x,y)
 for _,e in ipairs(M.enemies)do
  if e.hp>0 and e.awake and market.room(x,y)==market.room(e.x,e.y)
   and (e.walk(x,y) or (x-e.x)^2+(y-e.y)^2<1.51^2)
   and clear(x,y,e.x,e.y,market.walkable)then return e end
 end
end
function M.hit(x,y,a,eq)
 local e=M.target(x,y)
 return e and e.hit(x,y,a,eq,market.walkable)
end
function M.draw(ui,m,visible,palette,slots,x,y,front)
 local r=m[4];local d=r[1]*x+r[2]*y
 if not front then
  for _,e in ipairs(order)do e.drawDepth=r[1]*e.x+r[2]*e.y end
  table.sort(order,function(a,b)return a.drawDepth>b.drawDepth end)
 end
 for _,e in ipairs(order)do
  if (e.drawDepth<=d)==front then e.draw(ui,m,visible,palette,slots)end
 end
end
return M


