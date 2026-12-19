"""Run with Python + lupa and a path to the extracted PC 875 preview."""
import json
import os
import sys
import tempfile
from pathlib import Path
from lupa.lua54 import LuaRuntime

src = Path(__file__).resolve().parent / "src"
os.chdir(sys.argv[1])
files, _ = json.JSONDecoder().raw_decode(Path("index.html").read_text().split("const files=")[1])
lua = LuaRuntime(encoding=None)
lua.globals().assets = lua.table_from({s.encode(): s.encode() for s in files})
lua.globals().src = os.fsencode(src)
preview = Path.cwd()
scratch = tempfile.TemporaryDirectory()
lua.globals().in_scratch = lambda: os.chdir(scratch.name)
lua.globals().in_preview = lambda: os.chdir(preview)
lua.execute(b"""
package.path=src..'/?.lua;./?.lua'
for _,name in ipairs{'inventory','street196','street_enemies744','phone_checkpoints703','game'} do
 assert(loadfile(src..'/'..name..'.lua'))
end
local input={}
BTN_Z=11;BTN_G=13;UP=1;RIGHT=2;DOWN=3;LEFT=4
local labels={}
local fills=0
ui=setmetatable({
 btn=function(k)return input[k]end,
 spr=function(s)assert(s,'Missing sprite');return true end,
 print=function(s)labels[s]=true end,
 rectfill=function(x,y,r,b)if r>x and b>y then fills=fills+1 end end
},{__index=function()return function()end end})
package.loaded.sound626=setmetatable({},{__index=function()return function()end end})
package.loaded.sprites=assets
local inv=require'inventory'.new(assets)
local m=require'street196'
local actor=require'actor_data'
local buf={vertices={},faces={},pool={}}
for i=1,408 do buf.vertices[i]={}end
for i=1,#actor.triangles/7 do buf.pool[i]={}end
local pal=require'palette'
m.setup(actor,assets,buf,pal,inv)
local enemies=require'street_enemies744'
local function step(key,n)
 input={}
 if key then input[key]=true end
 for j=1,n or 1 do
  local before=enemies.stats.visited
  m.update(false,1/60)
  assert(enemies.stats.visited-before<=40*#enemies.enemies)
 end
end
local cp=require'phone_checkpoints703'
for i=0,4 do
 local code='555-010'..i
 local d=assert(cp.decode(code))
 assert(cp.encode(d)==code)
 assert((d.inventory.bag[1]=='back_key39')==(i==2))
end
assert(not inv:unlockHouse39())
inv:collect{id='crowbar'}
inv:collect{id='back_key39'}
inv:collect{id='phone_token'}
inv.collected.house39_rear_open=true
inv.equipped='crowbar'
inv:open()
assert(#inv.bag==2 and inv.bag[inv.selected]=='phone_token' and inv.equipped=='crowbar')
assert(inv:unlockHouse39() and not inv:has('back_key39'))
inv:reset()
for _,p in ipairs{{208,'battery'},{190,'remote'},{198,'screwdriver'},{169,'cutters'}}do
 assert(inv:nearby('garagem',127,p[1]).id==p[2])
end
assert(inv:nearby('banheiro',207,195).id=='valve')
for _,id in ipairs{'battery','remote','screwdriver','cutters','crowbar','phone_token'}do
 assert(inv:collect{id=id}=='ITEM COLETADO')
end
assert(inv:collect{id='back_key39'}=='INVENTARIO CHEIO' and not inv.collected.back_key39)
inv.selected=2;inv.mode='combine';inv.combineSource='battery'
inv:handle(false,false,false,false,true)
assert(inv.remoteReady and not inv:has('battery') and inv.bag[inv.selected]=='remote')
assert(inv:collect{id='back_key39'}=='ITEM COLETADO')
inv:reset()
local cabinet=require'medicine672'
assert(cabinet.ask(.88,6.1,inv))
for j=1,3 do cabinet.input(false,false,true,false,inv)end
assert(inv:has('remedy_r05'))
cabinet.cancel()
for _,id in ipairs{'remedy_r02','crowbar','phone_token','back_key39','collar'}do inv:collect{id=id} end
inv:open();inv:draw(pal)
assert(labels.R05 and labels.R02)
fills=0;inv:icon('remedy_r05',0,0);assert(fills>=5)
local life=require'survival158'
life.reset();inv:use('remedy_r05');assert(inv:has('remedy_r05'))
life.hp=1;inv:use('remedy_r05');assert(life.hp==3 and not inv:has('remedy_r05'))
inv:use('remedy_r02');assert(life.hp==4 and not inv:has('remedy_r02'))
inv:reset()
inv:collect{id='back_key39'}
inv:collect{id='remedy_r05'}
local yard=require'yard39'
assert(yard.walkable(-33.45,-74.45) and not yard.walkable(-33,-74))
assert(yard.walkable(-31.10,-69.65) and not yard.walkable(-33,-68))
m.enterFacility('casa39yard','c39quintal',{6.94,6.65,0})
step(nil,3);step(BTN_Z)
assert(m.position()==6.94 and not inv.collected.house39_front_open)
m.enterFacility('casa39yard','c39quintal',{6.94,16.05,0})
step(nil,2);step(BTN_Z)
assert(inv.collected.house39_rear_open and not inv:has('back_key39'))
assert(inv:has('remedy_r05') and m.enter39())
for _,p in ipairs{{4.44,9.3,0},{4.94,2.16,math.pi}}do
 m.enterFacility('casa39p','c39teste',p)
 step(nil,3);step(BTN_Z)
 local x,y=m.position()
 assert(x==6.94 and y==(p[2]>5 and 16.05 or 6.65))
 if p[2]<5 then
  assert(inv.collected.house39_front_open)
  local save=require('save680')
  inv:collect{id='phone_token'}
  save.configure(inv,function()
   return {inventory={bag=save.copy(inv.bag),collected=save.copy(inv.collected)},hp=3}
  end,function(d) inv.collected=d.inventory.collected;inv.bag=d.inventory.bag end)
  in_scratch()
  save.save(1)
  inv.collected={}
  assert(save.load(1))
  in_preview()
  assert(inv.collected.house39_front_open)
  m.enterFacility('casa39yard','c39quintal',{x,y,0})
  for i=1,2 do
   step(nil,3);step(BTN_Z)
   assert(m.position()==4.94 and not inv:has('back_key39'))
   step(nil,3);step(BTN_Z)
   assert(m.position()==6.94)
  end
 else assert(not inv.collected.house39_front_open) end
 step(nil,5);step(UP,60)
 local u,v=m.position()
 assert((u-x)^2+(v-y)^2>1)
end
m.enterFacility('casa39yard','c39quintal',{5.4,1.03,0})
step(nil,2);step(BTN_Z);step(nil,10);step(UP,30)
assert(m.position()<4)
for _,e in ipairs(enemies.enemies)do e.awake=true;e.state='walk' end
m.enterFacility('casa39p','c39teste',{4.44,9.3,0})
step(nil,3);step(BTN_Z);step(nil,160)
assert(enemies.stats.searches>0 and enemies.stats.budgetDeferrals>0)
assert(enemies.enemies[1].y<21 and enemies.enemies[2].x>13)
print('OK Casa 39')
""")
