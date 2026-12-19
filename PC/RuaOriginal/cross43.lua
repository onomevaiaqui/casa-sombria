-- A single action traverses the lowered shutter in either direction.
local crossing
local shutterX,shutterY=-49,-65
local halfLane,clearance=1.22,1.32
local function shutterBlocks(px,py)
 return math.abs(py-shutterY)<=halfLane and math.abs(px-shutterX)<clearance
end
local function nearShutter()
 return front39 and not inside39 and math.abs(y-shutterY)<=halfLane and math.abs(x-shutterX)<=2.04
end
local function smooth43(t)
 t=math.max(0,math.min(1,t))
 return t*t*(3-2*t)
end
local function beginCrossing()
 local dir=x>shutterX and -1 or 1
 local turn=(dir*math.pi/2-angle+math.pi)%(2*math.pi)-math.pi
 -- Keep the actual approach lane. Only rotate before crouching.
 crossing={time=0,dir=dir,x=x,angle=angle,turn=turn,
  length=math.abs(x-shutterX)+1.5,align=math.abs(turn)/5,
  bend=0,phase=0,crawl=0}
 noticeTime=0
end
function store47.startVent()
 local dir=y< -60 and 1 or -1
 local turn=((dir==1 and math.pi or 0)-angle+math.pi)%(2*math.pi)-math.pi
 crossing={time=0,vent=true,dir=dir,x=x,y=y,angle=angle,turn=turn,
  length=math.abs(y+60)+1.64,align=math.max(.12,math.abs(turn)/5,math.abs(x+53.9)/1.5),
  bend=0,phase=0,crawl=0,lastMetal=-1}
 noticeTime=0
end
local function advanceCrossing(dt)
 local c=crossing
 c.time=c.time+dt
 local t=c.time-c.align
 angle=c.angle+c.turn*(c.align>0 and smooth43(c.time/c.align) or 1)
 local down,fold=19/30,.4
 -- Ease into and out of the crawl without sliding the feet during the turn.
 local ramp,speed=.16,1.02
 local travel=c.length/speed+ramp
 local extent=2*(down+fold)+travel
 local edge=math.max(0,math.min(t,extent-t))
 local elapsed=math.min(travel,math.max(0,t-down-fold))
 local distance
 if elapsed<ramp then distance=speed*elapsed^2/(2*ramp)
 elseif travel-elapsed<ramp then distance=c.length-speed*(travel-elapsed)^2/(2*ramp)
 else distance=speed*(elapsed-ramp/2) end
 if c.vent then
  x=c.x+(-53.9-c.x)*smooth43(c.time/c.align)
  y=c.y+c.dir*distance
  if distance>.45 and distance<c.length-.4 and math.floor(distance/.82)~=c.lastMetal then
   c.lastMetal=math.floor(distance/.82);print('STEP292|metal')
  end
 else x=c.x+c.dir*distance end
 c.phase=math.min(19,edge*30)
 c.bend=smooth43((edge-down)/fold)
 c.crawl=distance*30/speed
 if t>=extent then crossing=nil end
end
