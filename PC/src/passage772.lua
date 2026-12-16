local M={}
local cameras=require('passage772_data')
local active,clip
function M.busy()return active~=nil end
function M.cancel()active=nil;clip=nil end
function M.begin(wx,wy,a,finish,inward)
 if active then return false end
 active={time=0,from={wx,wy,a},finish=finish,inward=inward};clip=require('vault777_clip');return true
end
local function smooth(t)t=math.max(0,math.min(1,t));return t*t*(3-2*t)end
function M.tick(dt,set)
 local s=active;if not s then return end
 s.time=s.time+math.max(0,math.min(dt or 0,.1))
 local startY=s.inward and -13.72 or -12.16;local facing=s.inward and math.pi or 0
 if s.time<.25 then local t=smooth(s.time/.25);set(s.from[1]+(10.38-s.from[1])*t,s.from[2]+(startY-s.from[2])*t,s.from[3]+math.atan(math.sin(facing-s.from[3]),math.cos(facing-s.from[3]))*t);return end
 local p=math.min(1,(s.time-.25)/clip.duration);s.phase=p*(clip.count-1)
 local at=math.floor(s.phase)+1;local nextAt=math.min(clip.count,at+1);local travel=clip.travel[at]+(clip.travel[nextAt]-clip.travel[at])*(s.phase%1)
 set(10.38,startY+(s.inward and 1.56 or -1.56)*travel,facing)
 if p>=1 then local finish=s.finish;active=nil;clip=nil;print('STEP292|terra');if finish then finish()end end
end
function M.pose()if active then return clip,active.phase or 0,'vault772'end end
function M.camera(x,y,previous)
 if active then return cameras.window772 end
 if x>6.3 and x<8.8 and y< -4.02 and y> -12.0 then
  if y< -6.25 or(previous==cameras.entry772 and y< -5.85)then return cameras.entry772 end
  return 136
 end
 if x>9.35 and x<11.5 and y< -12.15 and y> -14.55 then return cameras.window772 end
 if y< -14.35 and y> -18.9 and x>9.4 and x<13.0 then return cameras.exit772 end
 if y< -18.8 and y> -24.1 and x>10.4 and x<16.6 then return cameras.trail772 end
end
function M.walkOutside(x,y)
 if x>7.82 and x<10.25 and y> -4.60 and y< -3.57 then return true end
 -- The entire bypass is physically blocked; the door and window are the route.
 if x>8.08 and x<17.75 and y> -4.7 and y< -3.05 then return false end
 if x>6.62 and x<7.82 and y> -13.10 and y< -3.57 then return true end
 if x>7.6 and x<8.7 and math.abs(y+8.8)<.29 then return true end
 if x>8.15 and x<16.30 and y> -12.85 and y< -4.65 then return false end
 if x>6.4 and x<17.55 and y> -15.55 and y< -13.10 then return true end
 if x>9.98 and x<10.78 and y> -16.3 and y< -15.5 then return true end
end
function M.nearDoor(x,y)return (x-7.72)^2+(y+8.8)^2<.85^2 end
function M.nearWindowOutside(x,y)return (x-10.38)^2+(y+13.6)^2<.85^2 end
function M.indices()return cameras end
return M
