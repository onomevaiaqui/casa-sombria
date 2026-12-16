-- Current-scene leaf-only animation. Never paints a legacy rectangle over the room.
local M={};local files=require('door737_data');local doors=require('doors131');local loaded,frames
local function load(name)
 if name==loaded then return frames end
 local f=io.open('/loaded_game/'..name,'rb')or io.open(name,'rb');if not f then return end
 local raw=f:read('*a');f:close();if raw:sub(1,4)~='D737'then return end
 local cursor=41;local result={}
 for i=1,9 do local at=5+(i-1)*4;local a,b,c,d=raw:byte(at,at+3);local count=a+b*256+c*65536+d*16777216;result[i]=raw:sub(cursor,cursor+count-1);cursor=cursor+count end
 if cursor~=#raw+1 then return end
 loaded,frames=name,result;return frames
end
function M.draw(camera,room,ui)
 local view=camera.data[room]and camera.data[room][camera.shot];if not view then return end
 local mask=doors.stateMask(view.doorBits)
 for id in pairs(doors.visuals())do for _,d in ipairs(doors.list)do if d.id==id and mask&d.bit~=0 then mask=mask-d.bit end end end
 local active=false
 for id,t in pairs(doors.visuals())do
  local name=files[room..'_'..camera.shot..'_'..id..'_'..mask]
  if name then active=true;local data=load(name);if data then local p=math.min(1,t/.85);p=p*p*(3-2*p);local raw=data[math.floor(p*8+.5)+1]
   for i=1,#raw,6 do local a,b,c,d,n,color=raw:byte(i,i+5);local x,y=a+b*256,c+d*256;ui.line(x,y,x+n-1,y,color)end
  end end
 end
 if not active then loaded,frames=nil,nil end
end
return M
