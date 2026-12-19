"""Run with lupa against a PC preview with PC/src files applied."""
import json
import os
import sys
from pathlib import Path

from lupa.lua54 import LuaRuntime

os.chdir(sys.argv[1])
files, _ = json.JSONDecoder().raw_decode(Path("index.html").read_text().split("const files=")[1])
for mode in (None, "parking143", "casa403", "yard409", "bar388", "market823", "trailer873", "campo396", "street"):
    lua = LuaRuntime(encoding=None)
    lua.globals().mode = mode.encode() if mode else None
    lua.globals().assets = lua.table_from({x.encode(): x.encode() for x in files})
    lua.execute(b"""
local keys={}
BTN_Q=10;BTN_X=11;BTN_Z=12;BTN_G=13;BTN_E=14;UP=1;RIGHT=2;DOWN=3;LEFT=4
ui=setmetatable({btn=function(k)return keys[k] or false end,spr=function(s)assert(s);return true end,stat=function(i)if i==7 then return 60 end end},{__index=function()return function()end end})
package.loaded.sprites=assets;Sprites=assets
package.loaded.review_config={stepPreview=true,mode=mode,test=mode~=nil,room='frente',entry='social'}
local files={['/loaded_game/save680.browser']='1'}
local original=io.open
io.open=function(path,mode)
 if files[path]then return {read=function()return files[path]end,close=function()end}end
 if path:sub(1,13)=='/loaded_game/'then return end
 return original(path,mode)
end
os.remove=function(path)files[path]=nil end
local signals={}
local write=print
print=function(s) if type(s)=='string' and (s:match('^PAUSE876') or s:match('^MENU735') or s:match('^SETTINGS732'))then signals[s]=true; end end
dofile('game.lua')
local function step(n,key)
 keys={};if key then keys[key]=true end
 for i=1,n do update();assert(not require('boot349').error,require('boot349').error)end
end
if mode then step(5)
 if mode=="parking143" then
  local street=require("street196")
  local x,y,angle,shot=street.position()
  assert(shot==143 and street.walkable(x,y), tostring(shot))
 end
else
 step(2);assert(signals['MENU735|1'])
 step(1,UP);step(1);step(1,BTN_X);step(1)
 assert(signals['SETTINGS732|100|1|1'])
 files['/loaded_game/settings732.cmd']='controls';step(1)
 files['/loaded_game/settings732.cmd']='close-controls';step(1)
 assert(signals['SETTINGS732|100|1|3'])
 files['/loaded_game/settings732.cmd']='back';step(1)
 step(1,DOWN);step(1);step(1,BTN_X);step(110)
end
assert(signals['PAUSE876|play|100|1'])
files['/loaded_game/pause876.cmd']='resume|70|0'
step(2);assert(not require'autoaim632'.enabled and signals['PAUSE876|play|70|0'])
signals={}
files['/loaded_game/pause876.cmd']='title|70|0'
step(2);assert(signals['MENU735|1'])
step(1,BTN_X);step(110);assert(signals['PAUSE876|play|70|0'])
write('OK',mode or 'campanha')
""")
