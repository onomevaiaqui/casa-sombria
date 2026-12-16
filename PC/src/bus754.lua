-- A real floor, side entry and broken rear emergency exit, in one continuous world.
local V={};local sn,cs=math.sin(1.4),math.cos(1.4)
function V.localPoint(x,y)local dy=y-17.7;return x*cs+dy*sn,-x*sn+dy*cs end
function V.world(x,y)return x*cs-y*sn,17.7+x*sn+y*cs end
local function floor(x,y)
 return(math.abs(x)<=.38 and y>=-4.9 and y<=7.6)or(x>=-2.20 and x<=.38 and y>=-4.90 and y<=-4.20)
end
function V.walkable(wx,wy)
 local x,y=V.localPoint(wx,wy);if floor(x,y)then return true end
 if math.abs(x)<1.56 and y>-6.25 and y<6.25 then return false end
end
function V.height(wx,wy)
 local x,y=V.localPoint(wx,wy);if not floor(x,y)then return 0 end
 local ramp=math.min(1,(x+2.2)/1.05,(7.6-y)/1.7)
 return .35*math.max(0,ramp)
end
function V.inside(wx,wy)
 local x,y=V.localPoint(wx,wy);return floor(x,y)and x>-1.6 and y<6.8
end
function V.shot(wx,wy,previous)
 local x,y=V.localPoint(wx,wy)
 if not floor(x,y)then return end
 if previous==21 and x>-1.95 and y<7.3 then return 21 end
 if x>-1.62 and y<6.80 then return 21 end
end
function V.enemyBlocked(wx,wy)
 local x,y=V.localPoint(wx,wy)
 return(math.abs(x)<1.65 and y>-6.35 and y<6.50)or(x>-2.35 and x<-.5 and y>-5.1 and y< -4.0)or(math.abs(x)<.65 and y>=6 and y<7.8)
end
function V.enemyGoal(wx,wy,ex,ey)
 if not V.inside(wx,wy)then return wx,wy end
 local ax,ay=V.world(-2.65,-4.55);local bx,by=V.world(0,8.05)
 if(ex-ax)^2+(ey-ay)^2<(ex-bx)^2+(ey-by)^2 then return ax,ay end
 return bx,by
end
function V.outsideShot(wx,wy,previous,C,camera)
 local x,y=V.localPoint(wx,wy)
 if x>(previous==22 and 1.35 or 1.45)and C.sees(camera,wx,wy)and C.framing(camera,wx,wy)>8 then return 22 end
end
function V.install(cameras)cameras[21]=require('bus_camera754');cameras[22]=require('bus_north_camera754')end
return V

