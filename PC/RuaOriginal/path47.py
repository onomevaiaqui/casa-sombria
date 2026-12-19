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
  local function tap(key)step(1,key);step(2)end
  local f=yard.flags47()
  yard.marketInventory:collect({id='crowbar'})
  go(-3.5,15,-math.pi/2)
  tap(BTN_Z);step(342)
  at(-6.5,15,.03)
  step(118,UP);at(-9.85,15,.06)
  step(29,RIGHT);step(140,UP)
  at(-9.95,18.97,.13)
  tap(BTN_Z);assert(f.gate47)
  step(143,UP)
  at(-10.05,23.02,.2)
  step(30,RIGHT);step(116,UP)
  at(-6.76,23,.18)
  tap(BTN_Z);assert(s.pickupActive())
  tap(BTN_Z);tap(RIGHT);tap(BTN_Z);tap(RIGHT);tap(RIGHT);tap(BTN_Z)
  assert(f.motor47)
  step(29,LEFT);step(70,UP)
  at(-6.8,25,.2)
  tap(BTN_Z);at(-3.57,25,.03)
  write('OK percurso sem teleporte')
 end
 if mode=="parking143" then''')
code=code.replace("print=function(s)","print=function(s) assert(s~='RELEASE196 MODE house', 'Unexpected return to house') ")
exec(code.replace('index.html','servico.html'))
