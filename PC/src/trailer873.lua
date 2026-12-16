local D=require('trailer_data873');local C=require('cinema356');local T={cameras=D.cameras,palette={},doors={},bits=0};local depth,key
function T.enter()T.release()end
function T.room()return 'interior'end
function T.walkable(x,y)
 if x<.18 or x>1.82 or y<.18 or y>4.42 then return false end
 for _,b in ipairs(D.boxes)do if x>b[1]-.16 and x<b[3]+.16 and y>b[2]-.16 and y<b[4]+.16 then return false end end
 return true
end
function T.selectCamera(x,y,previous)
 local i=C.select(D.cameras,x,y,previous)
 for j=1,205 do T.palette[j]=D.cameras[i].bank[j]or 0 end
 return i
end
function T.prefix(i)return 't873_'..D.cameras[i].name end
function T.prepare(i)local n='td873_'..D.cameras[i].name;if n==key then return end;depth=C.unpack(require(n));key=n end
function T.triangleVisible(a,b,c)local x,y,z=(a[1]+b[1]+c[1])/3,(a[2]+b[2]+c[2])/3,(a[3]+b[3]+c[3])/3;local ix,iy=math.floor(x/4),math.floor(y*68/270);return depth and ix>=0 and ix<120 and iy>=0 and iy<68 and z<=(depth:byte(iy*120+ix+1)or 255)/10+.14 end
function T.planDoor()end
function T.action(x,y)if x>1.25 and math.abs(y-1.25)<.7 then return 'exit_trailer873'end end
function T.release()depth,key=nil,nil end
return T
