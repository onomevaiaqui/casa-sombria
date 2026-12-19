local M={enemies={},stats={searches=0,visited=0,budgetDeferrals=0}}
local nodesPerEnemy=40
local factory=require('street_enemy744')
M.enemies={factory.create(-2.34467,21.53315,2,{clothes=true,fallen=false}),factory.create(12.43976,11.11241,2,{clothes=false,fallen=true})}
M.enemies[1].encounterId747=1;M.enemies[2].encounterId747=5
local restoredSpawns755={{-2.34467,21.53315},{4.23342,15.34584},{2.01902,-.35040}}
local zones={{{-4.493942946463463, 23.161391168425165}, {0.0, 25.180409013937734}, {2.0841474534323305, 24.333724110980853}, {3.451869219747297, 21.468021362511397}, {3.2564803959880164, 17.039208023967696}, {1.9538882375928097, 13.587338804220398}, {-0.5210368633580826, 11.503191350788068}, {-3.97290608310538, 11.503191350788068}, {-6.122183144457471, 13.522209196300636}, {-6.773479223655074, 17.039208023967696}, {-6.447831184056272, 20.881854891233555}}, {{3.2564803959880164, 19.253614693239548}, {6.05705353653771, 19.383873909079067}, {7.880682558290999, 17.75563371108506}, {6.968868047414355, 13.717598020059917}, {6.382701576136512, 11.698580174547349}, {3.0610915722287353, 10.721636055750942}, {-0.6512960791976032, 11.112413703269507}, {-2.4749251009508924, 12.805783509183275}, {-2.605184316790413, 14.238634883418001}, {-0.9118145108766446, 16.648430376449134}, {1.432851374234727, 18.341800182362903}}, {{-1.8887586296730494, 1.864009378663539}, {0.4559072554383223, 2.2547870261821004}, {4.363683730623942, 1.603490946984497}, {4.624202162302983, 0.1706395727497707}, {3.126221180148496, -1.3924710173244783}, {0.5861664712778429, -1.7832486648430397}, {-1.7584994138335288, -0.7411749381268748}, {-2.4097954930311323, 0.23576918066953212}}, {{15.370587469063437, -2.7601927836394466}, {15.370587469063437, 0.9521948677868934}, {16.34753158785984, 2.0593982024228197}, {20.906604142243065, 2.2547870261821004}, {21.62302982936043, -0.22013807476879066}, {21.297381789761626, -2.564803959880166}}}
local props={{-5.1,19.6,1.6,3.95,-.38},{3.3,23,2.10,4.7,1.03}}
function M.staticBlocked(x,y)
 for _,b in ipairs(props)do local dx,dy=x-b[1],y-b[2];local sn,cs=math.sin(b[5]),math.cos(b[5]);local u,v=dx*cs+dy*sn,-dx*sn+dy*cs;local a=math.max(0,math.abs(u)-b[3]/2);local c=math.max(0,math.abs(v)-b[4]/2);if a*a+c*c<.30^2 then return true end end
 return false
end
function M.bind(session)
 if M.session~=session then M.session=session;M.lastX=nil;M.lastY=nil else return end
 local save=require('save680')
 for _,id in ipairs({2,3,4})do save.trackEnemy('street747_'..id,nil);save.pending['street747_'..id]=nil end
 for i,e in ipairs(M.enemies)do e.bind(session);local id=e.encounterId747;local name='street747_'..id;save.trackEnemy(name,e);e.layout754=nil;save.applyEnemy(name,e);if id<=3 and e.layout754 and not e.awake and e.hp>0 then e.x,e.y=restoredSpawns755[id][1],restoredSpawns755[id][2]end;e.layout754=nil;e.path=nil;e.search=nil;e.navReady=false;e.navTTL=0;e.navStagger=i*.045;e.geometry753=nil end
end
function M.blocks(x,y)for _,e in ipairs(M.enemies)do if e.blocks(x,y)then return true end end;return false end
function M.target(x,y,other)
 local best=other;local dist=other and other.hp>0 and other.state~='sleep'and(other.x-x)^2+(other.y-y)^2 or 1e9
 for _,e in ipairs(M.enemies)do local d=(e.x-x)^2+(e.y-y)^2;if e.hp>0 and e.awake and d<dist then best=e;dist=d end end
 return best
end
function M.hit(x,y,a,equipped,walk)
 local list={table.unpack(M.enemies)};table.sort(list,function(a,b)return(a.x-x)^2+(a.y-y)^2<(b.x-x)^2+(b.y-y)^2 end)
 for _,e in ipairs(list)do if e.hit(x,y,a,equipped,walk)then return true end end;return false
end
-- A small local navigation grid lets pursuit go around vehicles instead of pushing into them.
local function route(e,tx,ty,walk)
 local clear=true;local count=math.max(1,math.ceil(math.sqrt((tx-e.x)^2+(ty-e.y)^2)/.2))
 for i=1,count do if not walk(e.x+(tx-e.x)*i/count,e.y+(ty-e.y)*i/count)then clear=false;break end end
 if clear then e.path=nil;e.search=nil;e.navReady=false;return tx,ty end
 -- Retain the frontier between frames. Never serialize it or share it across sessions.
 local job=e.search
 if job and (job.boards~=M.session.c39_boards675_open or (job.x-e.x)^2+(job.y-e.y)^2>.25) then
  job=nil;e.search=nil;e.navReady=false
 end
 local shifted=(tx-(e.navX or tx))^2+(ty-(e.navY or ty))^2>1
 if job or not e.navReady or (e.navTTL or 0)<=0 or (shifted and (e.navTTL or 0)<.55) then
  if not job then
   M.stats.searches=M.stats.searches+1
   job={cells={},edges={},x=e.x,y=e.y,boards=M.session.c39_boards675_open}
   e.search=job;e.navX,e.navY=tx,ty
  end
  local function index(x,y)return y*61+x+1 end
  local function grid(x,y)return math.max(0,math.min(60,math.floor((x+8)*2+.5))),math.max(0,math.min(106,math.floor((y+27)*2+.5)))end
  -- A collision result is constant during one search; avoid querying it for every edge.
  local groundWalk=walk;local cellCache=job.cells;local edgeCache754=job.edges
  local function edge754(x,y,nx,ny)
   local key=((y+ny)*121+x+nx+1)*2+((nx-x)*(ny-y)>0 and 1 or 0);local clear=edgeCache754[key]
   if clear==nil then clear=true;for t=.25,.75,.25 do if not groundWalk((x+(nx-x)*t)*.5-8,(y+(ny-y)*t)*.5-27)then clear=false;break end end;edgeCache754[key]=clear end
   return clear
  end
  walk=function(wx,wy)
   local ix,iy=grid(wx,wy);local key=index(ix,iy);local cached=cellCache[key]
   if cached==nil then cached=not not groundWalk(wx,wy);cellCache[key]=cached end
   return cached
  end
  -- Unit-cost diagonal moves use Chebyshev distance. Integer priorities
  -- allow buckets instead of sorting the entire frontier at each step.
  local function push(x,y,cost,from)
   local key=index(x,y)
   local priority=cost+math.max(math.abs(job.gx-x),math.abs(job.gy-y))
   local bucket=job.queue[priority] or {}
   job.queue[priority]=bucket
   bucket[#bucket+1]={x,y,cost}
   job.parent[key]=from
   job.cost[key]=cost
   job.pending=job.pending+1
   job.next=math.min(job.next,priority)
  end
  if not job.queue then
   local sx,sy=grid(e.x,e.y)
   local gx,gy=grid(tx,ty)
   if not walk(gx*.5-8,gy*.5-27) then
    local best=math.huge
    local cx,cy=gx,gy
    for ax=math.max(0,cx-2),math.min(60,cx+2) do
     for ay=math.max(0,cy-2),math.min(106,cy+2) do
      local d=(ax*.5-8-tx)^2+(ay*.5-27-ty)^2
      if d<best and walk(ax*.5-8,ay*.5-27) then best,gx,gy=d,ax,ay end
     end
    end
   end
   job.start,job.goal=index(sx,sy),index(gx,gy)
   job.gx,job.gy=gx,gy
   job.queue,job.parent,job.cost={},{},{}
   job.next,job.pending=math.huge,0
   push(sx,sy,0,0)
  end
  local start,goal,parent,found=job.start,job.goal,job.parent,nil
  for step=1,nodesPerEnemy do
   if job.pending==0 then break end
   while not job.queue[job.next] or #job.queue[job.next]==0 do job.next=job.next+1 end
   local q=table.remove(job.queue[job.next])
   job.pending=job.pending-1
   M.stats.visited=M.stats.visited+1
   local x,y,cost=q[1],q[2],q[3]
   local at=index(x,y)
   if at==goal then found=at;break end
   if cost==job.cost[at] then
    for ox=-1,1 do for oy=-1,1 do
     local nx,ny=x+ox,y+oy
     if nx>=0 and nx<=60 and ny>=0 and ny<=106
      and cost+1<(job.cost[index(nx,ny)] or math.huge)
      and walk(nx*.5-8,ny*.5-27) and edge754(x,y,nx,ny)
      and (ox==0 or oy==0 or (walk(nx*.5-8,y*.5-27) and walk(x*.5-8,ny*.5-27))) then
      push(nx,ny,cost+1,at)
     end
    end end
   end
  end
  if not found and job.pending>0 then
   M.stats.budgetDeferrals=M.stats.budgetDeferrals+1
   return e.x,e.y
  end
  e.search=nil;e.path=nil;e.navReady=true;e.navTTL=.8+(e.navStagger or 0)
  if found then local rev={};while found~=start and parent[found]do local n=found-1;rev[#rev+1]={(n%61)*.5-8,math.floor(n/61)*.5-27};found=parent[found]end;e.path={};for i=#rev,1,-1 do e.path[#e.path+1]=rev[i]end end
 end
 if e.path then while #e.path>0 and(e.path[1][1]-e.x)^2+(e.path[1][2]-e.y)^2<.18^2 do table.remove(e.path,1)end;if e.path[1]then return e.path[1][1],e.path[1][2]end end
 return tx,ty
end
local function inPolygon(x,y,p)
 local inside=false;local j=#p
 for i=1,#p do local a,b=p[i],p[j];if(a[2]>y)~=(b[2]>y)and x<(b[1]-a[1])*(y-a[2])/(b[2]-a[2])+a[1]then inside=not inside end;j=i end
 return inside
end
function M.zone(i,x,y)return zones[i]and inPolygon(x,y,zones[i])or false end
function M.tick(dt,x,y,paused,walk)
 if paused then return end
 local barriers=require('road_barriers753')
 for _,e in ipairs(M.enemies)do if not e.geometry753 then
  if barriers.blocked(e.x,e.y)then
   local found=false
   for radius=.10,2.0,.10 do
    for j=0,47 do local a=j*math.pi/24;local wx,wy=e.x+math.cos(a)*radius,e.y+math.sin(a)*radius
     if walk(wx,wy)then e.x,e.y=wx,wy;e.path=nil;e.navReady=false;e.navTTL=0;found=true;break end
    end
    if found then break end
   end
  end
  e.geometry753=true
 end end
 for i,e in ipairs(M.enemies)do
  if not e.awake and e.hp>0 then
   local id=e.encounterId747;local activate=id<=4 and M.zone(id,x,y)
   if id==5 and M.lastY and M.lastY<13.4 and y>=13.4 then local t=(13.4-M.lastY)/(y-M.lastY);local crossX=M.lastX+(x-M.lastX)*t;activate=crossX>=18.1 and crossX<=21.75 end
   if activate then e.awake=true;if e.fallen then e.state='rise';e.time=0 end end
  end
  e.navTTL=(e.navTTL or 0)-dt;e.navigate=function(tx,ty,walk)return route(e,tx,ty,walk)end
  e.tick(dt,x,y,false,function(nx,ny)
   if not walk(nx,ny)then return false end
   for _,o in ipairs(M.enemies)do if o~=e and o.hp>0 and o.state~='fallen'and(nx-o.x)^2+(ny-o.y)^2<.72^2 then return false end end
   return true
  end)
 end
 M.lastX,M.lastY=x,y
end
local drawOrder={}
for i,e in ipairs(M.enemies)do drawOrder[i]={enemy=e,depth=0}end
local function farActor(a,b)return a.depth>b.depth end
function M.draw(ui,m,visible,palette,slots,x,y,front)
 local r=m[4];local pd=r[1]*x+r[2]*y+r[4]
 if not front then
  for _,item in ipairs(drawOrder)do local e=item.enemy;item.depth=r[1]*e.x+r[2]*e.y+r[4]end
  table.sort(drawOrder,farActor)
 end
 for _,item in ipairs(drawOrder)do if(item.depth<=pd)==front then item.enemy.draw(ui,m,visible,palette,slots)end end
end
return M
