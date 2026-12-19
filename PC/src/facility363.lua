local cache=type(package)=='table'and package.loaded or nil
local D=require('facility_data363')
local cinema=require('cinema356')
local M={cameras=D.cameras,palette={},doors={},bits=0,current='loja'}
-- Retire the obsolete overhead-front render with the blue ground strip.
D.cameras[56].rejected368=true;D.cameras[56].active367=false
for i=1,205 do M.palette[i]=0 end
for _,b in ipairs({{5.175,7.53,5.625,8.01},{5.175,6.29,5.625,6.77},{5.875,7.53,6.325,8.01},{5.875,6.29,6.325,6.77},{.07,4.5,1.11,5.54},{1.715,7.0098,2.165,7.3302},{.6602,7.505,1.4198,8.515}})do D.rooms.c39teste.boxes[#D.rooms.c39teste.boxes+1]=b end

local room787=D.rooms.c41sala
if not room787.doorCollider787 then room787.obb409=room787.obb409 or{};room787.obb409[#room787.obb409+1]={x=.34,y=3.50,angle=-math.pi/18,half={.42,.055}};room787.doorCollider787=true end
local progress675={}
function M.bind675(collected)progress675=collected or {};M.release()end
function M.boardsOpen675()return progress675.c39_boards675_open==true end
function M.hit675(x,y,angle,equipped)
 if M.current~='c39quintal'or M.boardsOpen675()or(x-15.16)^2+(y-4.76)^2>1.5^2 then return end
 if equipped~='crowbar'then return 'Preciso da machadinha para remover as tabuas.'end
 local dx,dy=15.16-x,4.76-y;local n=math.sqrt(dx*dx+dy*dy)
 if n>.05 and(math.sin(angle)*dx-math.cos(angle)*dy)/n<.60 then return end
 progress675.c39_boards675_hits=(progress675.c39_boards675_hits or 0)+1
 if progress675.c39_boards675_hits>=3 then progress675.c39_boards675_open=true;progress675.yard39_open=true;M.release();return 'As tabuas cederam. A passagem está livre.'end
 return 'A madeira esta cedendo...'
end
local depth,key
function M.enter(r)assert(D.rooms[r],'Comodo ausente');M.current=r;M.release()end
function M.room()return M.current end
local titles415={c39p_sala='SALA',c39p_cozinha='COZINHA',c39p_casal='QUARTO CASAL',c39p_solteiro='QUARTO SOLTEIRO',c39p_banho='BANHEIRO',c39p_corredor='CORREDOR'}
function M.roomTitle()local c=M.selected415 and D.cameras[M.selected415];return M.current=='c39teste'and c and('CASA 39 - '..(titles415[c.name:gsub('_%d+$','')]or'INTERIOR'))or D.rooms[M.current].title end
function M.actorColor(color,x,y)
 if M.current=='c41sala'then return require('lighting593').color(color,'c41_sala',x,y)end
 if M.current=='c39casinha'then return require('lighting593').color(color,'c39_shed',x,y)end
 if M.current=='c39quintal'then return require('lighting593').color(color,'c39_quintal',x,y)end
 if M.current~='c39teste'then return color end
 local zone=x>=3.60 and(y>=5.57 and'cozinha'or'sala')or y<4.25 and'casal'or y>6.80 and'solteiro'or x<2.45 and'banho'or'corredor'
 return require('lighting593').color(color,'c39_'..zone,x,y)
end
function M.walkable(x,y)
 if M.current=='c41sala'and x>.02 and x<.7 and y>3.80 and y<4.45 then return true end
 -- Doorway and breach corridors join the floor polygons instead of stopping at their inset.
 if M.current=='c39quintal'then
  if x>5.02 and x<5.78 and y>.24 and y<1.35 then return true end
  if M.boardsOpen675()and x>14.80 and x<15.52 and y>4.12 and y<5.40 then return true end
 end

 if M.current=='c39quintal'and not require('shed442').opened and math.abs(x+4.925)<.65 and y>15.7 and y<16.06 then return false end
 if M.current=='c39casinha'and not require('shed442').opened and math.abs(x-2.2)<.65 and y<.50 then return false end

 if M.current=='c39quintal'then
  -- Solid boundary faces: keep the actor radius on the yard side.
  if y>=19.19 or (x<=-5.73 and y>=6.37)then return false end
  -- Replacement wall across the old shed, including both end joints.
  if x>=10.38 and y>11.20 and y<11.86 then return false end
 end

 if M.current=='c39quintal'and not M.boardsOpen675()and x>14.91 and x<15.49 and y>4.0 and y<5.52 then return false end
 local r=D.rooms[M.current];local radius=.22
 if M.current=='c39quintal'and y<2.40 and(x<5.02 or x>5.78)then return false end
 if x<=(r.minX426 and r.minX426+radius or radius)or y<=radius or x>=r.size[1]-radius or y>=r.size[2]-radius then return false end
 if r.floor403 then
  for i=0,8 do local a=i*math.pi/4;local px=x+(i<8 and math.cos(a)*radius or 0);local py=y+(i<8 and math.sin(a)*radius or 0);local free=false
   for _,f in ipairs(r.floor403)do if px>=f[1]and px<=f[3]and py>=f[2]and py<=f[4]then free=true;break end end
   if M.current=='c39quintal'and px>=5.02 and px<=5.78 and py>=.24 and py<=3.5 then free=true end
   if not free then return false end
  end
 end
 if r.obb409 then for _,o in ipairs(r.obb409)do local dx,dy=x-o.x,y-o.y;local cs,sn=math.cos(o.angle),math.sin(o.angle);if math.abs(dx*cs+dy*sn)<o.half[1]+radius and math.abs(-dx*sn+dy*cs)<o.half[2]+radius then return false end end end
 if r.field then local f=r.field;local free=x>f[1]and y>f[2]and x<f[3]and y<f[4];for i=1,#r.path-1 do local a,b=r.path[i],r.path[i+1];local dx,dy=b[1]-a[1],b[2]-a[2];local t=math.max(0,math.min(1,((x-a[1])*dx+(y-a[2])*dy)/(dx*dx+dy*dy)));if(x-a[1]-t*dx)^2+(y-a[2]-t*dy)^2<1.05^2 then free=true end end;if not free then return false end end
 for _,b in ipairs(r.boxes)do local nx,ny=math.max(b[1],math.min(b[3],x)),math.max(b[2],math.min(b[4],y));if(x-nx)^2+(y-ny)^2<radius*radius then return false end end
 return true
end
function M.worldYardWalkable(wx,wy)
 local previous=M.current;M.current='c39quintal';local result=M.walkable(11.95-wy,wx-2.41);M.current=previous;return result
end
function M.defaultSpawn()
 local r=D.rooms[M.current];local best,score
 for y=.55,r.size[2]-.4,.25 do for x=.55,r.size[1]-.4,.25 do if M.walkable(x,y)then local d=(x-r.size[1]/2)^2+(y-r.size[2]/2)^2;if not score or d<score then best,score={x,y,0},d end end end end
 return assert(best,'Comodo sem area livre')
end
-- Score actual actor visibility against the same depth maps used to draw the scene.
local visibilityDepth736={}
local function visible736(c,x,y)
 local key=M.boardsOpen675()and(c.depth675open or c.depth)or c.depth
 if not key then return cinema.sees(c,x,y)and 1 or 0 end
 local depth=visibilityDepth736[key]
 if not depth then local ok,raw=pcall(require,key);if not ok or type(raw)~='string'then return 0 end;depth=cinema.unpack(raw);visibilityDepth736[key]=depth;if cache then cache[key]=nil end end
 local total,visible=0,0;local m=c.m
 for _,z in ipairs({.45,1.05,1.65})do for _,dx in ipairs({-.12,0,.12})do
  local xx=x+dx;local w=m[4][1]*xx+m[4][2]*y+m[4][3]*z+m[4][4]
  if w>.15 then local sx=((m[1][1]*xx+m[1][2]*y+m[1][3]*z+m[1][4])/w+1)*240;local sy=(1-(m[2][1]*xx+m[2][2]*y+m[2][3]*z+m[2][4])/w)*135
   if sx>=5 and sx<475 and sy>=14 and sy<266 then local d=depth:byte(math.floor(sy*68/270)*120+math.floor(sx/4)+1)or 0;if d==255 or w<=d/10+.18 then visible=visible+1 end end
  end;total=total+1
 end end
 return visible/total
end
M.visibility787=visible736
local function sector736(c,x,y)
 if M.current=='c39teste'then
  local n=c.name
  if x<2.21 and y<4.12 then return n:find('casal',1,true)~=nil end
  if x<3.42 and y>6.96 then return n:find('solteiro',1,true)~=nil end
  if x<2.18 and y>4.43 and y<6.72 then return n:find('banho',1,true)~=nil end
  if x>3.73 and y<5.57 then return n:find('sala',1,true)~=nil end
  if x>3.73 and y>=5.57 then return n:find('cozinha',1,true)~=nil end
   if x>2.45 and x<3.45 and y>4.25 and y<6.80 then return n:find('corredor',1,true)~=nil end
 elseif M.current=='c39quintal'then
  if c.name=='q667_lado_frente'and y>5.2 then return false end
  if(c.name=='q409_integrada_2'or c.name=='q409_frente-trilha')and y>10.8 then return false end
 end
 return true
end
local function select736(x,y,old)
 if M.current~='c39teste'and M.current~='c39quintal'then return end
 local preferred
 if M.current=='c39quintal'then
  if x>13.3 and y>3.6 and y<6.1 then preferred=54
  elseif(x-6.94)^2+(y-6.65)^2<2.1^2 then preferred=63
  elseif(x-6.94)^2+(y-16.05)^2<2.0^2 then preferred=61
  elseif(x+4.925)^2+(y-16.3)^2<1.0^2 then preferred=62
  elseif x<-.8 and y>13.5 then preferred=53 end
 end
 local best,score,oldScore,oldVisibility
 for i,c in ipairs(D.cameras)do if c.room==M.current and c.active367~=false and not c.rejected368 and sector736(c,x,y)then
  local frame=cinema.framing(c,x,y)
  if frame>=4 then local visible=visible736(c,x,y);local q=visible*100+math.min(frame,45)*.25+(i==preferred and visible>=.66 and 25 or 0)
   if i==old then oldScore,oldVisibility=q,visible end
   if visible>=.33 and(not score or q>score)then best,score=i,q end
  end
 end end
 if oldScore and oldVisibility>=.66 and(not best or oldScore+15>=score)then return old end
 return best
end
function M.selectCamera(x,y,old)
 if M.current=='c41sala'then
  local chosen
  if old and D.cameras[old]and D.cameras[old].room==M.current and cinema.framing(D.cameras[old],x,y)>=5 and visible736(D.cameras[old],x,y)>=.66 then chosen=old end
  if not chosen then
   local best
   for _,k in ipairs({79,80})do local c=D.cameras[k];local frame=cinema.framing(c,x,y);local visible=visible736(c,x,y);if frame>=3 and visible>=.55 then local score=visible*100+math.min(frame,35);if not best or score>best then chosen,best=k,score end end end
  end
  if not chosen then
   local best
   for _,k in ipairs({79,80})do local c=D.cameras[k];local frame=cinema.framing(c,x,y);local visible=visible736(c,x,y);if frame>=0 and visible>0 then local score=visible*100+math.min(frame,35);if not best or score>best then chosen,best=k,score end end end
  end
  if chosen then M.selected415=chosen;for j,v in ipairs(D.cameras[chosen].bank)do M.palette[j]=v end;return chosen end
 end

 if M.current=='c39quintal'and x>12.8 and x<15.6 and y>3.55 and y<6.1 and cinema.framing(D.cameras[54],x,y)>=5 then local c=D.cameras[54];M.selected415=54;local bank=M.boardsOpen675()and(c.bank675open or c.bank)or c.bank;for j=1,#bank do M.palette[j]=bank[j]end;return 54 end
 local chosen736=select736(x,y,old)
 if chosen736 then M.selected415=chosen736;local c=D.cameras[chosen736];local bank=M.boardsOpen675()and(c.bank675open or c.bank)or c.bank;for j=1,#bank do M.palette[j]=bank[j]end;return chosen736 end

 local preferred727
 if M.current=='c39quintal'then
  if x>13.3 and y>3.6 and y<6.1 then preferred727=54
  elseif (x-6.94)^2+(y-6.65)^2<2.1^2 then preferred727=63
  elseif (x-6.94)^2+(y-16.05)^2<2.0^2 then preferred727=61
  elseif (x+4.925)^2+(y-16.3)^2<1.0^2 then preferred727=62
  elseif x<-.8 and y>13.5 then preferred727=53 end
  local c=preferred727 and D.cameras[preferred727]
  if c and cinema.sees(c,x,y)and visible736(c,x,y)>=.55 and cinema.framing(c,x,y)>=7 then
   M.selected415=preferred727;local bank=M.boardsOpen675()and(c.bank675open or c.bank)or c.bank
   for j=1,#bank do M.palette[j]=bank[j]end;return preferred727
  end
 end

 if M.current=='c39casinha'then
  local exitIndex
  for k,c in ipairs(D.cameras)do if c.name=='shed690_saida'then exitIndex=k;break end end
  local towardExit=y<1.15 or(old==exitIndex and y<1.45)
  local k=towardExit and exitIndex or 49
  if k then M.selected415=k;local bank=D.cameras[k].bank;for j=1,#bank do M.palette[j]=bank[j]end;return k end
 end

 if M.current=='campo'and x>=4.5 and x<=22.5 and y>=22 and y<=38.8 then
  for k,c in ipairs(D.cameras)do if c.name=='campo_10'and cinema.sees(c,x,y)and cinema.framing(c,x,y)>7 then
   M.selected415=k;for j=1,#c.bank do M.palette[j]=c.bank[j]end;return k
  end end
 end

 -- Prefer the approved window-silhouette shot throughout its unobstructed bedroom sector.
 local preferred668
 if M.current=='c39teste' and x<3.60 and y>6.80 then
  for k,c in ipairs(D.cameras)do if c.name=='c39p_solteiro_4' and cinema.sees(c,x,y) and visible736(c,x,y)>=.66 and cinema.framing(c,x,y)>=8 then preferred668=k;break end end
 end
 local restricted693
 if M.current=='c39quintal'and y>=11.2 then local c=D.cameras[52];restricted693={c,c.rejected368};c.rejected368=true end
 local restricted674
 if M.current=='c39quintal' and x>=6.0 then
  for _,c in ipairs(D.cameras)do if c.name=='q409_frente-trilha'then restricted674={c,c.rejected368};c.rejected368=true;break end end
 end
 local i=preferred668 or cinema.select(D.cameras,x,y,old,M.current);
 if restricted693 then restricted693[1].rejected368=restricted693[2]end
 if restricted674 then restricted674[1].rejected368=restricted674[2]end;M.selected415=i;local selected=D.cameras[i];local bank=M.boardsOpen675()and(selected.bank675open or selected.bank)or selected.bank
 for j=1,#bank do M.palette[j]=bank[j]end
 return i
end
function M.prefix(i)local c=D.cameras[i];return M.boardsOpen675()and(c.prefix675open or c.prefix)or c.prefix end
function M.prepare(i)
 local c=D.cameras[i];local n=M.boardsOpen675()and(c.depth675open or c.depth)or c.depth;if key==n then return end
 depth=nil;cinema.pressure();depth=cinema.unpack(require(n));key=n;assert(#depth==8160)
 if cache then cache[n]=nil end
end
function M.triangleVisible(a,b,c)
 local depth=M.shedDepth442 or depth
 local ix,iy=math.floor((a[1]+b[1]+c[1])/12),math.floor((a[2]+b[2]+c[2])/3*68/270)
 if not depth or ix<0 or ix>=120 or iy<0 or iy>=68 then return false end
 return (depth:byte(iy*120+ix+1)or 255)==255 or (a[3]+b[3]+c[3])/3<=(depth:byte(iy*120+ix+1)or 255)/10+.14
end
function M.action(x,y)
 if M.current=='c41sala'then
  if(x-2.28)^2+(y-.62)^2<.92^2 then return {vault772=true}end
  if x>3.1 and y>2.1 then return 'Os móveis bloqueiam o acesso ao restante da casa.'end
  if x<.85 and math.abs(y-4)<.7 then return 'A porta está aberta.'end
  return 'A janela parece ser a única saída para os fundos.'
 end
 if M.current=='c39quintal'then
 if(x-6.94)^2+(y-6.65)^2<1 then
  if progress675.house39_front_open then return {enterHouse409='front'} end
  require('sound626').emit('macaneta');return 'Esta porta abre por dentro. Preciso procurar outra entrada.'end
 if(x-6.94)^2+(y-16.05)^2<1 then return {enterHouse409='rear'}end
 if(x+4.925)^2+(y-16.3)^2<1 then return {shedDoor433=true}end
 if y<2.5 and x>4.5 and x<6.1 then M.exitStreet416=true;return 'exit_facility'end
  if x>14.0 and y>4.05 and y<5.48 then
   if not M.boardsOpen675()then return 'A passagem está bloqueada. A madeira esta podre... Talvez ceda com uma ferramenta.'end
   return 'A passagem pelo muro está livre.'
  end
 return 'Trilha pelos fundos. J: examinar portas e acessos.'
 elseif M.current=='c39casinha'then if(x-2.2)^2+(y-.35)^2<1 then return {shedExit442=true}end;return 'Um deposito de madeira.'end
 if M.current=='c39teste'then if(x-4.94)^2+(y-1.86)^2<.9^2 then
  progress675.house39_front_open=true
  M.exitNorth403=false;return 'exit_facility'elseif(x-4.44)^2+(y-9.66)^2<.9^2 then M.exitNorth403=true;return 'exit_facility'end;return 'Portas internas abertas.'end
 local r=D.rooms[M.current]
 for _,p in ipairs(r.portals)do
  local px=p.side=='west'and 0 or p.side=='east'and r.size[1]or p.at
  local py=p.side=='south'and 0 or p.side=='north'and r.size[2]or p.at
  if (x-px)^2+(y-py)^2<(M.current=='campo'and 1.6 or 1.05)^2 then
   if p.to=='outside'then return 'exit_facility'end
   return {facilityRoom=p.to,spawn=p.arrival}
  end
 end
end
function M.release()depth,key=nil,nil;M.shedDepth442=nil end
return M

