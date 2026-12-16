-- PC-only analog bridge. Digital controls retain their existing behavior.
local I={x=0,y=0,active=false,modeName=nil}
local basis,context,basisCamera,stickX,stickY,cutX,cutY
local function releaseBasis()basis,context,basisCamera,stickX,stickY,cutX,cutY=nil,nil,nil,nil,nil,nil,nil end
function I.mode(name)
 if I.modeName~=name then I.modeName=name;print('INPUT731|'..name)end
 if name~='game'then releaseBasis()end
end
function I.sample()
 I.active=false
 if not io or not io.open then return end
 local f=io.open('/loaded_game/pc-axis731.txt','rb');if not f then return end
 local s=f:read(80)or '';f:close();local x,y,a=s:match('^([%d.+-]+),([%d.+-]+),([01])')
 x,y=tonumber(x),tonumber(y)
 if x and y and a=='1'then I.x,I.y=math.max(-1,math.min(1,x)),math.max(-1,math.min(1,y));I.active=I.x*I.x+I.y*I.y>.0001 end
 if not I.active then releaseBasis()end
end
local function ground(m,sx,sy)
 local u,v=sx/240-1,1-sy/135
 local a,b=m[1][1]-u*m[4][1],m[1][2]-u*m[4][2]
 local c,d=m[2][1]-v*m[4][1],m[2][2]-v*m[4][2]
 local e,f=u*m[4][4]-m[1][4],v*m[4][4]-m[2][4];local det=a*d-b*c
 if math.abs(det)<1e-9 then return end
 return(e*d-b*f)/det,(a*f-e*c)/det
end
function I.direction(space,camera,gx,gy)
 if not I.active or not camera then return end
 local magnitude=math.sqrt(I.x*I.x+I.y*I.y)
 if basis and context==space and camera~=basisCamera and not cutX then cutX,cutY=stickX or I.x/magnitude,stickY or I.y/magnitude end
 if camera==basisCamera then cutX,cutY=nil,nil end
 -- Compare with the intent held at the cut, not the previous frame: slow turns count too.
 local changed=cutX and (I.x*cutX+I.y*cutY)/math.max(magnitude,1e-8)<.9781476007
 -- Keep a held direction through a cut, but a new stick direction uses the new view immediately.
 if not basis or context~=space or(camera~=basisCamera and changed)then
  local m=camera.m;local w=m[4][1]*gx+m[4][2]*gy+m[4][4]
  if math.abs(w)<.001 then return end
  local sx=((m[1][1]*gx+m[1][2]*gy+m[1][4])/w+1)*240
  local sy=(1-(m[2][1]*gx+m[2][2]*gy+m[2][4])/w)*135
  local rx,ry=ground(m,sx+1,sy);local dx,dy=ground(m,sx,sy+1)
  if not rx or not dx then return end
  basis={rx-gx,ry-gy,dx-gx,dy-gy};context=space;basisCamera=camera;cutX,cutY=nil,nil
  stickX,stickY=I.x/math.max(magnitude,1e-8),I.y/math.max(magnitude,1e-8)
 end
 -- Retain the world direction through cuts while the held intent stays unchanged.
 local x,y=basis[1]*I.x+basis[3]*I.y,basis[2]*I.x+basis[4]*I.y;local n=math.sqrt(x*x+y*y)
 stickX,stickY=I.x/math.max(magnitude,1e-8),I.y/math.max(magnitude,1e-8)
 if n<1e-9 then return end
 return x/n,y/n,math.min(1,math.sqrt(I.x*I.x+I.y*I.y))
end
-- Door arrivals may use a different coordinate frame. Carry the held movement
-- into the arrival heading, then let a new stick intent use the destination view.
function I.handoff(space,dx,dy)
 if not basis or not I.active then return end
 local x,y=basis[1]*I.x+basis[3]*I.y,basis[2]*I.x+basis[4]*I.y
 local length=math.sqrt((x*x+y*y)*(dx*dx+dy*dy));if length<1e-9 then return end
 local c,s=(x*dx+y*dy)/length,(x*dy-y*dx)/length
 basis={basis[1]*c-basis[2]*s,basis[1]*s+basis[2]*c,basis[3]*c-basis[4]*s,basis[3]*s+basis[4]*c}
 context=space;basisCamera=nil;local n=math.sqrt(I.x*I.x+I.y*I.y);cutX,cutY=I.x/n,I.y/n
end
function I.turn(angle,target,dt)
 local d=math.atan(math.sin(target-angle),math.cos(target-angle));local limit=8*math.max(0,math.min(dt or 1/60,.1))
 return(angle+math.max(-limit,math.min(limit,d)))%(math.pi*2)
end
return I
