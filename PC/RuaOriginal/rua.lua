local prev={}
for k,v in pairs(Y) do prev[k]=v end
Y.cameras={}
for k,v in pairs(prev.cameras) do Y.cameras[k]=v end
for i,c in ipairs(views)do Y.cameras[200+i]=c end
function Y.prefix(i)
 if i>200 then return 'rua_servico_'..(i-200) end
 return prev.prefix(i)
end
local current,lotView
function Y.prepare(i)
 lotView=i==143
 current=i>200 and i-200 or nil
 if not current then return prev.prepare(i) end
end
local function clear(i,u,v,z)
 local ix,iy=math.floor(u/4),math.floor(v*68/270)
 if ix<0 or ix>=120 or iy<0 or iy>=68 then return false end
 local dist=depthRua[i]:byte(1+iy*120+ix)
 return dist==255 or z<dist/8+.19
end
function Y.triangleVisible(a,b,c)
 if lotView then
  local u,v=(a[1]+b[1]+c[1])/3,(a[2]+b[2]+c[2])/3
  if u>=90 and u<201 and (u<179 or u>192) and v<132-.13*u then return true end
 end
 if not current then return prev.triangleVisible(a,b,c) end
 return clear(current,(a[1]+b[1]+c[1])/3,(a[2]+b[2]+c[2])/3,(a[3]+b[3]+c[3])/3)
end
-- Six risers. Anchor one full stride to each pair of treads.
function Y.stairs(x,y)
 if x>=-48.12 and x<=-47.04 and y< -43.52 and y> -45.68 then
  return (-43.52-y)/.36
 end
end
function Y.actorHeight(x,y)
 local step=Y.stairs(x,y)
 return step and step*.92/6 or Y.deck(x,y)
end
function Y.deck(x,y)
 local a,d=x+44,y+80
 if a<=-3.04 and a>=-13.1 and d>=2.5 and d<36.30 then
  return .92*math.min(6,math.ceil((36.30-d)/.36))/6
 end
 return 0
end
local function framed(i,x,y)
 if not views[i] or (Y.deck(x,y)==0 and Y.clearance(views[i],x,y)<3) then return false end
 local m=views[i].m
 for k=1,3 do
  local z=.49*k*(1-.52*Y.crouch(x,y))+Y.deck(x,y)
  local w=m[4][1]*x+m[4][2]*y+m[4][3]*z+m[4][4]
  local u=240*(1+(m[1][1]*x+m[1][2]*y+m[1][3]*z+m[1][4])/w)
  local v=135*(1-(m[2][1]*x+m[2][2]*y+m[2][3]*z+m[2][4])/w)
  if w<=0 or u<5 or u>475 or v<14 or v>265 or not clear(i,u,v,w)then return false end
 end
 return true
end
-- Coordinates in the Blender scene, translated from street space.
local storage47={
 {-7,18.73,1.51,.34},{-7,11.23,1.51,.34},{-8.74,17.0,.34,1.51},
 {-11.36,12.75,.34,1.51},{-7.47,12.72,.7,.47},{-11.35,17.43,.7,.47},
 {-6.54,17.83,.31,.31},{-6.60,17.14,.31,.31},{-7.22,17.59,.31,.31},
 {-9.57,12.63,.31,.31},{-9.63,11.94,.31,.31},{-10.25,12.39,.31,.31},
 {-7,28.42,1.51,.34},{-10.25,28.42,1.51,.34},{-7,21.58,1.51,.34},
 {-12.19,21.58,1.51,.34},{-8.56,27.26,.7,.47},{-11.32,27.26,.7,.47},
 {-6.16,27.72,.31,.31},{-6.22,27.03,.31,.31},{-6.84,27.48,.31,.31}
}
function Y.flags47()return Y.marketInventory.collected end
local function interior47(a,d)
 if a< -13 or a> -5.23 or d<10.81 or d>29.15 then return false end
 if math.abs(d-20)<.83 then
  return false
 end
 if math.abs(d-20)<1.52 and math.abs(a+9.9)<.83 then return false end
 if a> -6.15 then
  if d>20 or math.abs(d-15)>1.22 then return false end
 end
 for _,r in ipairs(storage47)do
  local dx=math.max(0,math.abs(a-r[1])-r[3])
  local dy=math.max(0,math.abs(d-r[2])-r[4])
  if dx*dx+dy*dy<.29^2 then return false end
 end
 return true
end
local function storeCamera(a,d,old,x,y)
 local f=Y.flags47()
 local opened=f.vent48 and 1 or 0
 if d<20 then
  if d>17.8 and a< -9 and framed(22+opened,x,y)then return 222+opened end
  local main=opened==1 and 14 or 9
  if a>(old==217+opened and -9.0 or -9.32) and framed(main,x,y)then return 200+main end
  return 217+opened
 end
 local main=f.motor48 and 24 or 15+opened
 if a>(old==219+opened and -10.4 or -10.85) and framed(main,x,y)then return 200+main end
 return 219+opened
end

local function road(x,y)return x< -37 and x>= -56 and y>= -86.4 and y<= -31 end
local function preferred(d)
 if d>37.42 then return 5 end
 if d>27 then return 4 end
 if d>16 then return 3 end
 if d>6.5 then return 2 end
 return 1
end
-- Shared limits for both sides of the parking entrance.
local wallEnd,postStart=23.95,27.84
function Y.selectCamera(x,y,old)
 local ax,dy=x+44,y+80
 if dy>(old==213 and 43.65 or 44.45) and road(x,y) and framed(13,x,y) then return 213 end
 if ax<(old==211 and .9 or .25) and dy<(old==211 and .3 or -.75) and dy>=-6.2 and ax>=-3.65 and framed(11,x,y) then return 211 end
 if ax< -4.9 and dy>10 and dy<30 then return storeCamera(ax,dy,old,x,y) end
 if ax<(old==210 and 1.6 or .85) and dy>11.5 and dy<18.35 and framed(10,x,y)then return 210 end
 -- One continuous open approach to the pole. Keep the lot wide.
 if ax>=5 and ax<15.4 and dy>=1.3 and dy<9.6 then
  if ax>=7 or (old==143 and ax>=6.4) then
   if dy<(ax>=8.4 and 7.55 or 8.85) and Y.clearance(prev.cameras[143],x,y)>3 then return 143 end
   if Y.clearance(prev.cameras[133],x,y)>3 then return 133 end
   return 143
  end
  if framed(1,x,y)then return 201 end
 end
 -- Give the battery interaction priority over the parking overview.
 if ax>11.4 and ax<13.36 and math.abs(dy-21.3)<1.65 and prev.selectCamera(x,y,old)==141 then return 141 end
 -- Let the trailer close-up take over before the parking overview.
 if math.abs(x+23.65)<(old==142 and 4.25 or 3.65) and y>(old==142 and -59.1 or -58.45)
    and y< -52.2 and Y.clearance(prev.cameras[142],x,y)>3 and Y.visibility786(142,x,y)>=.62 then return 142 end
 -- Keep the wide parking shot while leaving the car and crossing the lot.
 if ax>=8.35 and ax<23 and dy>9 and dy<28.65 and
    Y.clearance(prev.cameras[133],x,y)>5 and Y.visibility786(133,x,y)>=.62 then return 133 end
 -- The reverse view along the avenue keeps the curb in frame.
 if dy>=-6.4 and dy<1.3 and ax>4 and ax<19 then
  if ax>(old==143 and 7.4 or 8.7) and Y.clearance(prev.cameras[143],x,y)>5 and Y.visibility786(143,x,y)>.62 then return 143 end
  if ax>=17.8 and Y.clearance(prev.cameras[47],x,y)>4 and Y.visibility786(47,x,y)>.6 then return 47 end
  if ax<17.8 and ax>(old==89 and 12 or 13.2) and Y.clearance(prev.cameras[89],x,y)>4 and Y.visibility786(89,x,y)>.58 then return 89 end
  if ax<14.5 and ax>(old==208 and 4 or 5.4) and framed(8,x,y) then return 208 end
 end
 -- Hold the gate shot across the wall until both feet clear the opening.
 if x>= -37 and x<(old==206 and -35.65 or -36.25) and dy>wallEnd and dy<postStart and framed(6,x,y) then return 206 end
 if old==201 and x>= -37 and x< -36.4 and y< -77.45 and y> -86.18 and framed(1,x,y) then return 201 end
 if not road(x,y) then
  local c=prev.selectCamera(x,y,old and old<=200 and old or nil)
  if c==117 then return dy>8 and 133 or 143 end
  return c
 end
 local a,d=x+44,y+80
 if old==206 and a>3.2 and d>22.8 and d<30.5 and framed(6,x,y)then return 206 end
 local i=preferred(d)
 if a<(old==212 and -.55 or -1.1) and d>(old==212 and 31.2 or 31.85) and d<37.54 and framed(12,x,y) then return 212 end
 if a>4.8 and d>wallEnd and d<postStart and framed(6,x,y) then return 206 end
 if old and old>=206 and framed(old-200,x,y) and not framed(i,x,y) then return old end
 if old and old>200 and framed(old-200,x,y) and
 (preferred(d-.45)==old-200 or preferred(d+.45)==old-200) then return old end
 if framed(i,x,y)then return 200+i end
 if d<0 and framed(11,x,y)then return 211 end
 if d>23 then for _,k in ipairs({4,5,3,6})do if framed(k,x,y)then return 200+k end end end
 if d>30 and framed(12,x,y)then return 212 end
 for k=1,8 do if framed(k,x,y)then return 200+k end end
 return 200+i
end
function Y.inFrame(i,x,y)
 if i<=200 then return Y.clearance(Y.cameras[i],x,y)>0 end
 return framed(i-200,x,y)
end
function Y.crouch(x,y)
 if math.abs(x+53.9)<.6 and math.abs(y+60)<1.52 then return 1 end
 if math.abs(y+65)>1.85 then return 0 end
 local t=math.max(0,math.min(1,(1.51-math.abs(x+49))/.50))
 return t*t*(3-2*t)
end
function Y.zone(x,y)
 if math.abs(x+53.9)<.6 and math.abs(y+60)<1.52 then return 'DUTO DE VENTILACAO' end
 if x< -48.9 and y>=-60 and y< -50 then return 'DEPOSITO 05' end
 if Y.deck(x,y)>0 and x>=-48.9 then return math.abs(y+55)<2.5 and 'DOCAS - DEPOSITO 05' or math.abs(y+65)<2.5 and 'DOCAS - DEPOSITO 03' or 'DOCAS - MERCADO KENNEDY' end
 if road(x,y) and x< -48.9 then return 'DEPOSITO 03' end
 if not road(x,y)then return prev.zone(x,y)end
 if y< -77 then return 'AVENIDA PRINCIPAL' end
 if y> -42 then return 'BECO SEM SAIDA' end
 return 'RUA DE SERVICO - MERCADO KENNEDY'
end
function Y.noticeAt(x,y)
 if not road(x,y)then return prev.noticeAt(x,y)end
 if y> -33 then return 'O cadeado esta enferrujado. Sem saida.' end
 if x< -45 and math.abs(y+65)<2 then return 'Posso passar agachado.' end
 if y> -56 and x< -38 then return 'A escada fica no fim da doca.' end
 return 'A passagem fica ao lado do ultimo carro.'
end
local props={{6.04,5.88,.45},{6.04,33.5,.45},{-3.5,12.4,.49},{-3.2,2,.74},{2.22,47.56,.58}}
function Y.walkable(x,y)
 if x>= -37 and x< -35 and y> -86.18 and y< -71.15 then return true end
 -- Round the two masonry ends, leaving the sidewalk clear along its length.
 local a,d=x+44,y+80
 if a< -5.23 and d>10 and d<30 then return interior47(a,d) end
 if d>=8.85 and d<29.65 and math.abs(a-7)<.53 then
  local dx=math.max(0,math.abs(a-7)-.21)
  local dy=math.max(0,math.min(d-wallEnd,postStart-d))
  return dx*dx+dy*dy>=.32^2
 end
 if not road(x,y)then return prev.walkable(x,y)end
 -- Solid dock face. Only the bottom of the stairs meets the street.
 if d>2.2 and d<36.30 and a< -2.54 then
  if d<2.8 or a> -3.04 then return false end
  if a>= -4.12 then return true end
 end
 if d>=13.78 and d<=16.22 and a>= -11.4 and a< -3.65 then return true end
 if d< -6.18 or d>48.4 or a< -3.65 then return false end
 if a< -2.35 and ((a+4.64)/2.31)^2+((d+3.94)/2.18)^2<1 then return false end
 -- Bus and angled sedan
 local u,v=a+.085,d+5.345
 local along=.453*u+.892*v
 -- The crushed side recedes behind the protruding door. Round the bumper corners.
 local across=.892*u-.453*v
 local dx=math.max(0,-.42-across,across-.93)
 local dy=math.max(0,-1.32-along,along-2.08)
 if dx*dx+dy*dy<.29^2 then return false end
 if across<-.42 and (across+.42)^2+(along-.38)^2<.8^2 then return false end
 u,v=a+.58,d+7.678
 if math.abs(.453*u+.892*v)<1.67 and math.abs(-.892*u+.453*v)<5.55 then return false end
 for _,p in ipairs(props)do if (a-p[1])^2+(d-p[2])^2<p[3]^2 then return false end end
 if d<8.85 then return true end
 if d>37.45 and d<38.55 then return math.abs(a)<1.19 end
 if d>=38.55 then return a<2.2 and a>(d>41.1 and d<44.75 and -1.45 or -2.2) end

 if a>6.47 or (d>29.65 and a>5.64) then return false end
 
 return true
end
