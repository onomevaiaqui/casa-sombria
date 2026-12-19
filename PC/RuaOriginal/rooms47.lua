-- Coordinates in the Blender scene, translated from street space.
local storage47={
 {-7,18.73,1.51,.34},{-7,11.23,1.51,.34},{-8.74,17.0,.34,1.51},
 {-11.36,12.75,.34,1.51},{-7.47,12.72,.7,.47},{-11.35,17.43,.7,.47},
 {-6.54,17.83,.31,.31},{-6.60,17.14,.31,.31},{-7.22,17.59,.31,.31},
 {-9.57,12.63,.31,.31},{-9.63,11.94,.31,.31},{-10.25,12.39,.31,.31},
 {-7,28.42,1.51,.34},{-10.25,28.42,1.51,.34},{-7,21.58,1.51,.34},
 {-12.19,21.58,1.51,.34},{-8.56,27.26,.7,.47},{-11.32,27.26,.7,.47},
 {-6.16,27.72,.31,.31},{-6.22,27.03,.31,.31},{-6.84,27.48,.31,.31}
}
function Y.flags47()return Y.marketInventory.collected end
local function interior47(a,d)
 if a< -13 or a> -5.23 or d<10.81 or d>29.15 then return false end
 if math.abs(d-20)<.83 then
  return math.abs(a+9.9)<.58 and Y.flags47().gate47==true
 end
 if a> -6.15 then
  if d>20 or math.abs(d-15)>1.22 then return false end
 end
 for _,r in ipairs(storage47)do
  local dx=math.max(0,math.abs(a-r[1])-r[3])
  local dy=math.max(0,math.abs(d-r[2])-r[4])
  if dx*dx+dy*dy<.29^2 then return false end
 end
 return true
end
local function storeCamera(a,d,old,x,y)
 local f=Y.flags47()
 local opened=f.gate47 and 1 or 0
 if d<20 then
  if d>17.8 and a< -9 and framed(22+opened,x,y)then return 222+opened end
  local main=opened==1 and 14 or 9
  if a>(old==217+opened and -9.0 or -9.32) and framed(main,x,y)then return 200+main end
  return 217+opened
 end
 local main=f.motor47 and 24 or 15+opened
 if a>(old==219+opened and -10.4 or -10.85) and framed(main,x,y)then return 200+main end
 return 219+opened
end
