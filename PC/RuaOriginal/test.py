from pathlib import Path
code=Path('../test_pausa.py').read_text()
code=code[:code.index('for mode in')]+'for mode in ("rua",):\n'+code[code.index('    lua = LuaRuntime'):]
code=code.replace("local keys={}","package.path='./servico/?.lua;./?.lua';local keys={}").replace("dofile('game.lua')","ui.palset=function(i,c)assert(type(i)=='number' and type(c)=='number','invalid palette slot')end;dofile('servico/game.lua')").replace(' if mode=="parking143" then',''' if mode=="rua" then
  local s=require'street196'
  local yard=require("yard39")
  local function go(a,d,angle)
   s.enterFront39(a-44,d-80,angle)
   step(3)
  end
  local function at(a,d,tol)
   local x,y,h,i=s.position()
   write("Point",x+44,y+80,i)
   assert(math.abs(x+44-a)<tol and math.abs(y+80-d)<tol)
   assert(s.walkable(x,y))
   assert(yard.inFrame(i,x,y))
  end
  at(11.2,3.6,.1);assert(select(4,s.position())==143)
  assert(yard.selectCamera(-31.03,-58.7,133)==141)
  -- Grid scan, independent of camera history
  local fail,total=0,0
  for row=-30,242 do for col=-65,34 do
   local px,py=col/5-44,row/5-80
   if yard.walkable(px,py) then
    total=total+1
    local c=yard.selectCamera(px,py,nil)
    if not yard.inFrame(c,px,py) then
     if fail<300 then write("Framing",col/5,row/5,c)end
     fail=fail+1
    end
   end
  end end
  write("Framing coverage",total-fail,total)
  for j=30,86 do for k=70,108 do assert(yard.selectCamera(k/10-44,j/10-80,nil)~=117) end end
  go(12,4.5,-math.pi/2);step(423,UP);at(0,4.5,.15);step(423,DOWN);at(12,4.5,.15)
  for _,d in ipairs({24.35,25.9,27.45}) do
   go(5.8,d,math.pi/2);step(150,UP);at(10.05,d,.08)
   step(150,DOWN);at(5.8,d,.08)
  end
  go(6.2,23,math.pi);step(212,UP);at(6.2,29,.08)
  step(212,DOWN);at(6.2,23,.08)
  for _,d in ipairs({23.94,27.86})do assert(not yard.walkable(-37,d-80))end
  go(12,26.5,-math.pi/2);step(423,UP);at(0,26.5,.15)
  assert(not yard.walkable(-43.9,-84.98) and not yard.walkable(-47.5,-85.9))
  assert(yard.walkable(-40,-86))
  go(4,-3,0);step(100,UP);at(4,-5.835,.08);step(100,DOWN);at(4,-3,.08)
  go(.1,0,0);step(155,UP);local _,yc=s.position();write("Carro",yc);assert(yc>-84.2 and yc<-83)
  go(-1.75,-3.8,math.pi/2);step(90,UP);at(-.10,-3.8,.06)
  step(58,DOWN);at(-1.75,-3.8,.08)
  assert(yard.walkable(-44+4.91,-80+5.6) and not yard.walkable(-44+6.04,-80+5.88))
  go(3,0,0);step(130,UP);at(3,-3.69,.1);step(130,DOWN);at(3,0,.1)
  go(0,2,math.pi);step(1700,UP);at(0,48.4,.16)
  assert(select(4,s.position())==213)
  assert(yard.selectCamera(-44,-36,213)==213 and yard.selectCamera(-44,-36,205)==205)
  step(1710,DOWN);at(0,0,.5)
  -- Walk along the avenue to the bend, turn north, check return through gap
  go(12,0,-math.pi/2);step(423,UP);at(0,0,.15)
  step(29,RIGHT);step(935,UP);at(0,26.5,.8)
  step(29,RIGHT);step(540,UP);at(14.65,27.2,.8)
  for _,d in ipairs({5,10,20})do assert(not yard.walkable(-49,d-80))end
  assert(not yard.walkable(-46.8,-65))
  go(-3.4,0,0);step(170,UP);local _,yr=s.position();assert(yr> -83 and yr< -81.7)
  go(2,32,math.pi/2);step(110,UP);at(5.12,32,.1)
  assert(select(4,s.position())==204)
  -- Walk around the end of the platform and climb from the road.
  go(0,37,-math.pi/2);step(123,UP);at(-3.48,37,.1)
  assert(select(4,s.position())==212)
  local last=0
  for j=1,30 do
   local py=37-j*.1-80
   local level=yard.deck(-47.48,py)
   assert(level>=last and level-last<.16)
   last=level
  end
  assert(last>.91)
  for _,side in ipairs({1,-1}) do
   local prior=nil
   for j=0,300 do
    local d=side==1 and 17+j*.1 or 47-j*.1
    local view=yard.selectCamera(-44,d-80,prior)
    assert(yard.inFrame(view,-44,d-80))
    if view~=prior then write('Corte',side,d,view) end
    prior=view
   end
  end
  go(-3.48,37,0);step(787,UP);at(-3.48,15,.15)
  assert(yard.deck(s.position())>.91)
  step(873,DOWN);at(-3.48,37,.15)
  go(-3.48,15,-math.pi/2)
  step(100,UP)
  at(-3.68,15,.04)
  step(1,BTN_Z);step(35)
  assert(s.crossing43())
  step(330)
  at(-6.5,15,.03)
  assert(not s.crossing43())
  step(380,BTN_Z);step(3)
  at(-3.5,15,.03)
  assert(not s.crossing43())
  go(-3.62,15.75,0)
  step(1,BTN_Z);step(24)
  at(-3.62,15.75,.001)
  step(360)
  at(-6.5,15.75,.01)
  -- Approach each jamb from both sides. No backward or sideways snap.
  for _,dir in ipairs({-1,1})do
   for _,lane in ipairs({-1.1,1.1})do
    go(-5-dir*1.8,15+lane,dir*math.pi/2)
    step(60,UP)
    local start,sy=s.position()
    assert(math.abs(start+49)>=1.32 and math.abs(start+49)<1.36)
    step(1,BTN_Z)
    local prev=start
    for frame=1,350 do
     step(1)
     local px,py=s.position()
     assert((px-prev)*dir>=-1e-7 and math.abs(py-sy)<1e-6)
     assert(math.abs(px-prev)<.02)
     prev=px
    end
    at(-5+dir*1.5,15+lane,.03)
   end
  end
  go(20.35,20,math.pi);step(164,UP);at(20.35,24.65,.09)
  assert(select(4,s.position())==142)
  step(1,BTN_Z);step(4);assert(s.inTrailer873())
  s.leaveTrailer873();step(4);assert(select(4,s.position())==142)
  write("OK trailer")
  local function tap(key)step(1,key);step(2)end
  local f=yard.flags47()
  local inv=yard.marketInventory
  go(-9.9,18.32,math.pi)
  tap(BTN_Z);assert(not f.vent48)
  go(-7.8,16.1,-math.pi/2)
  tap(BTN_Z);assert(inv:has('driver48'))
  go(-9.9,18.32,math.pi)
  tap(BTN_Z);assert(f.vent48 and not inv:has('driver48'))
  step(35,UP);assert(not s.crossing43());tap(BTN_Z);assert(s.crossing43())
  step(378);at(-9.9,21.64,.05)
  tap(BTN_Z);step(410);at(-9.9,18.36,.05)
  go(-6.7,25,math.pi/2)
  tap(BTN_Z);at(-6.7,25,.03)
  go(-6.73,22.7,math.pi/2)
  tap(BTN_Z);assert(s.pickupActive())
  tap(BTN_Z);assert(not f.installed48 and not f.motor48)
  tap(BTN_G);assert(not s.pickupActive())
  go(-8.56,26.15,math.pi)
  tap(BTN_Z);assert(not inv:has('fuse48'))
  s.enterFront39(11.86,-43.3,0);step(4)
  assert(select(4,s.position())==16)
  tap(BTN_Z);assert(inv:has('cryptex49') and not inv:has('fuse48'))
  local count=#inv.bag
  tap(BTN_Z);assert(#inv.bag==count)
  tap(BTN_G);assert(inv.visible)
  tap(BTN_Z);tap(UP);tap(BTN_Z)
  assert(inv.mode=='cryptex')
  tap(BTN_Z);assert(not inv:has('fuse48') and inv.mode=='cryptex')
  tap(BTN_G);assert(inv.visible and inv.mode=='grid')
  tap(BTN_Z);tap(UP);tap(BTN_Z)
  for i,n in ipairs({-4,9,-1,-5,4})do
   for j=1,math.abs(n) do tap(n>0 and UP or DOWN)end
   if i~=5 then tap(RIGHT)end
  end
  tap(BTN_Z);step(35)
  assert(not inv:has('cryptex49') and inv:has('fuse48') and #inv.bag==count)
  tap(BTN_Z);tap(BTN_G);assert(not inv.visible)
  tap(BTN_Z);assert(not inv:has('cryptex49'))
  write('OK coreto, inspecao, senha incorreta, LUTOS e fusivel')
  go(-6.73,22.7,math.pi/2)
  tap(BTN_Z);tap(BTN_Z)
  assert(f.installed48 and not f.motor48 and not inv:has('fuse48'))
  tap(BTN_Z);step(62);assert(f.motor48 and not s.pickupActive())
  go(-6.7,25,math.pi/2);tap(BTN_Z);at(-3.57,25,.03)
  assert(f.vent48 and f.installed48 and not f.motor48)
  write('OK duto, fusivel e alavanca')
  assert(fail==0)
 end
 if mode=="parking143" then''')
code=code.replace("print=function(s)","print=function(s) assert(s~='RELEASE196 MODE house', 'Unexpected return to house') ")
exec(code.replace('index.html','servico.html'))
