-- Independent street encounter. Shared source mesh, separate combat/save state.
local M={stats={draws=0,culled=0,paletteMisses=0}}
local lighting=require('lighting593')
local paletteCaches=setmetatable({},{__mode='k'})
local function paletteCache(palette)
 local c=paletteCaches[palette];local changed=not c or c.count~=#palette
 if not changed then for i=2,#palette do if c.values[i]~=palette[i]then changed=true;break end end end
 if changed then
  c={count=#palette,values={},r={},g={},b={},nearest={}};paletteCaches[palette]=c
  for i=2,#palette do local q=palette[i];c.values[i]=q;c.r[i],c.g[i],c.b[i]=q&31,(q>>5)&31,(q>>10)&31 end
 end
 return c
end
function M.create(sx,sy,variant,options)
local options=options or {}
local D=require('enemy_data155')
local scale=1.65/1.8
local sourceColors={}
for i,c in ipairs(D.palette)do
 if options.clothes and(i==2 or i==6 or i==8 or i==9 or i==10 or i==12 or i==13)then local r,g,b=c&31,(c>>5)&31,(c>>10)&31;c=math.floor(r*.95)|(math.floor(g*.60)<<5)|(math.floor(b*.68)<<10)end
 sourceColors[i]=c
end
local soundPrefix='mulher'
local clips={walk=D.clips.run,idle=D.clips.idle,attack=D.clips.attack,hit=D.clips.idle,dead=D.clips.death}

local E={x=sx,y=sy,hp=3,maxHp=3,state='walk',time=0,angle=math.pi,motion=0,enabled=true}
local life=require('survival158')
local verts,faces,pool,tris={},{},{},{}
local slots={205,206,207,208,209,210,211,212,213,214,215,219,220,221,222,223}
for i=1,D.vertices do verts[i]={0,0,0}end
for i=1,#D.triangles,7 do local a,b,c,d,e,f,k=D.triangles:byte(i,i+6);tris[#tris+1]={a+b*256+1,c+d*256+1,e+f*256+1,k};pool[#pool+1]={}end
local current,currentName
local function pose()
 local name=(E.state=='fallen'or E.state=='rise')and 'dead'or(E.state=='walk'and not E.awake and 'idle'or E.state)
 return clips[name]or clips.idle
end
local function state(name)E.state=name;E.time=0;pose()end
function E.bind(session)
 if E.session~=session then E.session=session;E.x,E.y=sx,sy;E.hp=3;E.state=options.fallen and 'fallen'or 'walk';E.awake=false;E.time=0;E.motion=0;E.angle=math.pi;E.connected=false;E.cooldown=0;E.path=nil;E.navTTL=0;E.navReady=false;current,currentName=nil,nil end
end
function E.blocks(x,y)return E.hp>0 and (x-E.x)^2+(y-E.y)^2<.42^2 end
function E.hit(x,y,angle,equipped,canWalk)
 if E.hp<=0 or not E.awake then return false end
 local dx,dy=E.x-x,E.y-y;local dist=math.sqrt(dx*dx+dy*dy);local reach=equipped=='crowbar'and 1.5 or 1.1
 if dist>reach or(dx*math.sin(angle)-dy*math.cos(angle))/math.max(.001,dist)<.4 then return false end
 for i=1,3 do if not canWalk(x+dx*i/4,y+dy*i/4)then return false end end
 E.awake=true
 E.hp=math.max(0,math.floor(E.hp*10+.5)-(equipped=='crowbar'and 12 or 8))/10
 require('sound626').emit(soundPrefix..(E.hp==0 and '_morte'or '_dor'));state(E.hp==0 and 'dead'or 'hit');E.cooldown=.65;return true
end
function E.tick(dt,x,y,paused,canWalk)
 if paused then return end
 require('sound626').presence('street747_'..sx..':'..sy,E.awake and E.state=='walk',(x-E.x)^2+(y-E.y)^2<49,dt,soundPrefix)
 if not E.awake then return end
 dt=math.min(.1,math.max(0,dt));E.time=E.time+dt*(E.state=='rise'and 1.6 or E.state=='attack'and 1.35 or E.state=='hit'and 1.5 or 1);E.cooldown=math.max(0,(E.cooldown or 0)-dt)
 if E.state=='dead'then E.time=math.min(clips.dead.duration,E.time);return end
 local clip=pose()
 if E.state=='rise'or E.state=='hit'then if E.time>=(E.state=='rise'and 2 or(E.state=='hit' and .45 or clip.duration))then state('walk')end;return end
 local dx,dy=x-E.x,y-E.y;local distance=math.sqrt(dx*dx+dy*dy)
 if E.state=='attack'then
  local contact=clip.hitTime or clip.duration*.42
  if not E.connected and E.time>=contact then
   E.connected=true
   if distance<.95 and(dx*math.sin(E.angle)-dy*math.cos(E.angle))/math.max(.001,distance)>.55 then
    local clear=true;for i=1,3 do if not canWalk(E.x+dx*i/4,E.y+dy*i/4)then clear=false end end
    if clear then life.damage()end
   end
  end
  if E.time>=clip.duration then state('walk');E.cooldown=.8 end
  return
 end
 -- Alert persists over the connected outdoor world; interiors pause the encounter.
 E.angle=math.atan(dx,-dy)
 if distance<.86 and E.cooldown<=0 then E.connected=false;state('attack');require('sound626').emit(soundPrefix..'_ataque');return end
 if distance<=.68 then return end
 if E.navigate then local tx,ty=E.navigate(x,y,canWalk);dx,dy=tx-E.x,ty-E.y;distance=math.sqrt(dx*dx+dy*dy);if distance<.001 then return end;E.angle=math.atan(dx,-dy)end
 local amount=math.min((variant==1 and 1.55 or 1.4)*dt,math.max(0,distance-(E.path and (options.turnMargin or .02) or .72)));local n=math.max(1,math.ceil(amount/.04));local ax,ay=dx/distance*amount/n,dy/distance*amount/n
 for i=1,n do
  local nx,ny=E.x+ax,E.y+ay
  if canWalk(nx,ny)then E.x,E.y=nx,ny;E.motion=E.motion+amount/n/1.53
  elseif canWalk(nx,E.y)then E.x=nx;E.motion=E.motion+math.abs(ax)/1.53
  elseif canWalk(E.x,ny)then E.y=ny;E.motion=E.motion+math.abs(ay)/1.53 end
 end
end
local function far(a,b)return a[4]>b[4]end
-- Conservative animated bounds: culling never removes a mesh touching the viewport.
function E.inView(m)
 local radius=wrapped and 1.20 or 2.20;local floor=0
 local left,right,top,bottom,behind=true,true,true,true,true;local crossesNear=false
 for dx=-1,1,2 do for dy=-1,1,2 do for iz=0,1 do
  local x,y,z=E.x+dx*radius,E.y+dy*radius,floor+(iz==0 and -.15 or 2.20)
  local r=m[4];local w=r[1]*x+r[2]*y+r[3]*z+r[4]
  if w>.15 then
   behind=false;r=m[1];local qx=r[1]*x+r[2]*y+r[3]*z+r[4];r=m[2];local qy=r[1]*x+r[2]*y+r[3]*z+r[4]
   if qx>=-w*1.10 then left=false end;if qx<=w*1.10 then right=false end
   if qy>=-w*1.10 then bottom=false end;if qy<=w*1.10 then top=false end
  else crossesNear=true end
 end end end
 if behind then return false end
 return crossesNear or not(left or right or top or bottom)
end
function E.draw(ui,m,visible,palette,nativeSlots)
 if not E.enabled then return end
 if not E.inView(m)then M.stats.culled=M.stats.culled+1;return end
 M.stats.draws=M.stats.draws+1
 local colors=paletteCache(palette);local room,lx,ly='rua',E.x,E.y
 if options.room then room=options.room elseif E.x>4.8 and E.x<21.6 and E.y> -3.8 and E.y<17.7 then room,lx,ly='c39_quintal',11.95-E.y,E.x-2.41 end
 for i,c in ipairs(sourceColors)do
  c=lighting.color(c,room,lx,ly)
  local nearest=colors.nearest[c]
  if not nearest then
   M.stats.paletteMisses=M.stats.paletteMisses+1
   local r,g,b=c&31,(c>>5)&31,(c>>10)&31;local best=1e9;nearest=2
   for j=2,colors.count do local d=(colors.r[j]-r)^2+(colors.g[j]-g)^2+(colors.b[j]-b)^2;if d<best then best=d;nearest=j end end
   colors.nearest[c]=nearest
  end
  slots[i]=nativeSlots[nearest]
 end
 local floorHeight=0
 local clip=pose();local phase
 if E.state=='fallen'then phase=clip.count-1
 elseif E.state=='rise'then phase=(clip.count-1)*(1-math.min(1,E.time/2))
 elseif E.state=='sleep'then phase=0
 elseif E.state=='dead'then phase=math.min(clip.count-1,E.time*clip.fps)
 elseif E.state=='walk'then phase=not E.awake and 0 or ((E.motion or 0)%1)*(clip.count-1)
 elseif E.state=='hit' then phase=0
 else phase=math.min(clip.count-1,E.time*clip.fps)end;local f=math.floor(phase);local n=math.min(f+1,clip.count-1);local blend=phase-f;local sn,cs=math.sin(E.angle),math.cos(E.angle);local r1,r2,r4=m[1],m[2],m[4]
 for i=0,D.vertices-1 do
  local p=i*3+f*D.vertices*3+1;local q=i*3+n*D.vertices*3+1;local a,b,c=clip.data:byte(p,p+2);local d,e,g=clip.data:byte(q,q+2)
  local ax=clip.low[1]+(a+(d-a)*blend)/255*clip.span[1];local z=clip.low[2]+(b+(e-b)*blend)/255*clip.span[2];local az=clip.low[3]+(c+(g-c)*blend)/255*clip.span[3]
  ax,z,az=ax*scale,z*scale+floorHeight,az*scale
  if E.state=='hit' then az=az+.15*math.sin(math.pi*math.min(1,E.time/.45))*math.max(0,z-.45)end
  local wx,wy=E.x+ax*cs-az*sn,E.y+ax*sn+az*cs;local depth=r4[1]*wx+r4[2]*wy+r4[3]*z+r4[4];local v=verts[i+1];v[1],v[2],v[3]=math.floor(((r1[1]*wx+r1[2]*wy+r1[3]*z+r1[4])/depth+1)*240+.5),math.floor((1-(r2[1]*wx+r2[2]*wy+r2[3]*z+r2[4])/depth)*135+.5),depth
 end
 for i=#faces,1,-1 do faces[i]=nil end
 for i,t in ipairs(tris)do local a,b,c=verts[t[1]],verts[t[2]],verts[t[3]]
  if a[3]>.2 and b[3]>.2 and c[3]>.2 and(b[1]-a[1])*(c[2]-a[2])-(b[2]-a[2])*(c[1]-a[1])<0 and visible(a,b,c)then local v=pool[i];v[1],v[2],v[3],v[4],v[5]=a,b,c,a[3]+b[3]+c[3],slots[t[4]+1];faces[#faces+1]=v end
 end
 table.sort(faces,far);for _,f in ipairs(faces)do ui.trisfill(f[1][1],f[1][2],f[2][1],f[2][2],f[3][1],f[3][2],f[5])end
end
E.model='original';E.fallen=options.fallen or false;E.clothes=options.clothes or false
return E
end
return M
