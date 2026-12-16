import sys
sys.path.insert(0,"../../work/lua55-libs")
from lupa.lua54 import LuaRuntime
l=LuaRuntime()
l.execute("m=require('market350'); m.enter({collected={}})")
l.execute("""
for _,f in ipairs({'game','street196','market_enemies874','street_enemy744'}) do assert(loadfile(f..'.lua'))end
package.loaded.sound626={presence=function()end,emit=function()end}
local hits=0
package.loaded.survival158={damage=function()hits=hits+1 end}
local a=require('market_enemies874')
for i,p in ipairs({{2.7,18.65},{5.3,18.6},{0,11.5},{9,5}})do
 local session={}
 a.bind(session)
 local e=a.enemies[i]
 assert(m.walkable(p[1],p[2]) and e.walk(e.x,e.y))
 a.tick(.05,1.65,7.3,false)
 for _,other in ipairs(a.enemies)do assert(not other.awake)end
 hits=0
 for j=1,160 do
  a.tick(.05,p[1],p[2],false)
  assert(e.walk(e.x,e.y))
 end
 print(i,e.x,e.y,e.state,hits)
 assert(hits>0)
 for _,other in ipairs(a.enemies)do assert(other.awake==(other==e))end
 for j=1,3 do assert(a.hit(p[1],p[2],math.atan(e.x-p[1],p[2]-e.y),'crowbar'))end
 assert(e.hp==0 and not a.blocks(e.x,e.y))
 local data={}
 a.capture(session,data)
 local save=require('save680')
 save.pending=save.copy(data)
 a.bind({})
 assert(e.hp==0)
end
""")
