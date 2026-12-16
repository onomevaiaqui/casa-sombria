import sys
sys.path.insert(0,"../../work/lua55-libs")
from lupa.lua54 import LuaRuntime
l=LuaRuntime()
l.execute("m=require('market350'); m.enter({collected={}})")
l.execute("""
for _,f in ipairs({'game','street196','market_enemies874','street_enemy744'}) do assert(loadfile(f..'.lua'))end
package.loaded.sound626={presence=function()end,emit=function()end}
local hits=0
local a=require('market_enemies874')
for i,e in ipairs(a.enemies)do
 local n,b=0,0
 for ix=-4,42 do for iy=13,76 do
 local x,y=ix/4,iy/4
 if e.walk(x,y)then
 a.bind({})
 a.tick(.05,x,y,false)
 if e.awake then
 n=n+1
 for j=1,75 do
 local ox,oy=e.x,e.y
 a.tick(.1,x,y,false)
 if e.state=='attack' or (e.x==ox and e.y==oy)then break end
 end
 if e.state~='attack'then b=b+1;if b<7 then print('blocked',x,y,e.x,e.y)end end
 end
 end
 end end
 print(i,n,b)
end
for i,c in ipairs(m.cameras)do print(i,c.name,c.anchor[1],c.anchor[2])end
""")
