local D=require('market_data350')
local cinema=require('cinema356')
local M={cameras=D.cameras,palette={},doors={},bits=0}
local inventory,depth,key,selected,opening
local cutX870,cutY870,cutCamera870
for j=1,205 do M.palette[j]=0 end
local function flags()return inventory and inventory.collected or{}end
function M.enter(inv)cutX870,cutY870,cutCamera870=nil,nil,nil;inventory=inv;opening=nil;M.release()end
function M.room(x,y)if x<3.4 and y>6.3 then return'vendas'elseif x>=6.7 and y<4.1 then return'banheiro'elseif x<6.7 and y<3.2 then return'escritorio'elseif y<6.7 then return'estoque'else return'vendas'end end
function M.state()if opening then return math.min(4,math.floor(opening/.14))end;return flags().market_glass823_open and 4 or 0 end
function M.tick(dt)if opening then opening=math.min(.56,opening+math.max(0,dt or 0));if opening>=.56 then opening=nil end end end
function M.walkable(x,y)
 local inside=(x> -1.0 and x<10.50 and y>6.85 and y<19.0)or(x>3.6 and x<10.50 and y>.20 and y<6.85)or(x>1.24 and x<2.05 and y>6.40 and y<7.15)
 if flags().market_glass823_open and M.state()==4 and x>10.2 and x<11.05 and y>12.1 and y<13.8 then return true end
 if not inside then return false end
 for _,b in ipairs(D.boxes)do if x>b[1]-.17 and x<b[3]+.17 and y>b[2]-.17 and y<b[4]+.17 then return false end end
 return true
end
-- Fixed composition sectors: room/aisle boundaries determine cuts, never facing.
local sectors846={
 {-1,6.4,6.3,9.55},{.45,9.55,6.3,12.1},{.45,12.1,6.3,14.0},
 {6.3,9.55,10.6,14.15},{-1,16.55,6.5,19.1},{3.4,3.2,7.4,6.7},
 {3.4,0,6.7,1.9},{6.7,0,10.7,2.6},{.45,14.0,6.3,16.55},
 {-1,9.55,.45,16.55},{6.3,14.15,10.6,16.55},{6.3,6.4,10.6,9.55},
 {7.4,3.2,10.7,6.7},{6.5,16.55,10.7,19.1},
 {6.7,2.6,10.7,4.1},{3.4,1.9,6.7,3.2}}
local function sector846(x,y,room)
 if room=='escritorio'then return y>1.9 and 16 or 7 elseif room=='banheiro'then return y>2.6 and 15 or 8
 elseif room=='estoque'then return x<7.4 and 6 or 13 end
 if y<9.55 then return x<6.3 and 1 or 12 end
 if y>=16.55 then return x<6.5 and 5 or 14 end
 if x<.45 then return 10 elseif x>=6.3 then return y<14.15 and 4 or 11 end
 return y<12.1 and 2 or y<14.0 and 3 or 9
end
-- Keep the aisle axis through the short occlusion at the fallen shelf.
local function aisleView(c,x,y)
 if cinema.sees(c,x,y)then return true end
 if c~=D.cameras[3] or x<3.6 or x>4.1 or y<13.2 or y>13.4 then return false end
 local g=c.grid
 local n=math.floor((y-g.y0)/g.step+.5)*g.w+math.floor((x-g.x0)/g.step+.5)
 return ((c.partialVis:byte(n//8+1)or 0)>>(n%8))&1==1
end
function M.selectCamera(x,y,previous)
 local room=M.room(x,y);if room=='banheiro'and y>3.95 and x<8.2 then room='estoque'end;local preferred=sector846(x,y,room)
 local allowed={[1]=true,[2]=true,[3]=true,[4]=true,[5]=true,[6]=true,[7]=true,[8]=true,[9]=true,[10]=true,[11]=true,[12]=true,[13]=true,[14]=true,[15]=true,[16]=true}
 local old=previous and D.cameras[previous]
 -- Continue the same composition until the actor reaches its usable edge.
 local zone=previous and sectors846[previous]
 local keep=old and allowed[previous] and old.room==room and aisleView(old,x,y) and cinema.framing(old,x,y)>5
 if keep and zone then local h=.40;
  if room=='escritorio' or room=='estoque' or room=='banheiro' then h=4 end
  keep=x>zone[1]-h and x<zone[3]+h and y>zone[2]-h and y<zone[4]+h end
 if old and previous==cutCamera870 and cutX870 and (x-cutX870)^2+(y-cutY870)^2<.55^2 and old.room==room and aisleView(old,x,y) and cinema.framing(old,x,y)>2 then keep=true end
 local choice=keep and previous or nil
 if not choice and allowed[preferred] and aisleView(D.cameras[preferred],x,y) and cinema.framing(D.cameras[preferred],x,y)>8 then choice=preferred end
 if not choice then
  local best=-1e9
  for i,c in ipairs(D.cameras)do
   if allowed[i] and c.room==room and cinema.sees(c,x,y) and cinema.framing(c,x,y)>2 then
    local a=c.anchor;local score=math.min(cinema.framing(c,x,y),38)-2*((x-a[1])^2+(y-a[2])^2)
    if room=='vendas' and (i==2 or i==3 or i==9) and i~=preferred then score=score-55 end
    if score>best then best=score;choice=i end
   end
  end
 end
 if not choice then
  local best=-1e9
  for i,c in ipairs(D.cameras)do
   if allowed[i] and c.room==room and c.partialVis and cinema.framing(c,x,y)>2 then
    local g=c.grid;local gx,gy=math.floor((x-g.x0)/g.step+.5),math.floor((y-g.y0)/g.step+.5);local n=gy*g.w+gx
    if gx>=0 and gy>=0 and gx<g.w and gy<g.h and ((c.partialVis:byte(n//8+1)or 0)>>(n%8))&1==1 then
     local score=(i==preferred and 1000 or 0)+math.min(cinema.framing(c,x,y),20)
     if score>best then best=score;choice=i end
    end
   end
  end
 end
 if not choice then choice=cinema.select(D.cameras,x,y,previous,room,allowed)end
 if choice~=previous then cutX870,cutY870,cutCamera870=x,y,choice end
 selected=choice;local c=D.cameras[choice];local bank=c.banks[M.state()+1]or c.banks[1]
 for j=1,205 do M.palette[j]=bank[j]or 0 end
 return choice
end
function M.prefix(i)return 'm823_'..D.cameras[i].name..'_'..M.state()end
function M.prepare(i)
 local n='md823_'..D.cameras[i].name..'_'..M.state();if key==n then return end
 depth=cinema.unpack(require(n));key=n;assert(#depth==8160,'Profundidade mercado incompleta');if package and package.loaded then package.loaded[n]=nil end
end
function M.triangleVisible(a,b,c)
 local x,y,z=(a[1]+b[1]+c[1])/3,(a[2]+b[2]+c[2])/3,(a[3]+b[3]+c[3])/3;local ix,iy=math.floor(x/4),math.floor(y*68/270)
 return depth and ix>=0 and ix<120 and iy>=0 and iy<68 and z<=(depth:byte(iy*120+ix+1)or 255)/10+.14
end
function M.planDoor()end
function M.action(x,y)
 if M.room(x,y)=='escritorio'and (x-5)^2+(y-1.5)^2<1.4^2 then
  if flags().pistol_ammo856 then return 'Ele esta morto. Nao ha mais nada para recolher.'end
  local result=inventory:collect({id='pistol_ammo856'})
  if result=='INVENTARIO CHEIO'then return 'Ha municao junto ao corpo. Meu inventario esta cheio.'end
  if result=='ITEM COLETADO'then return 'Ele esta morto. Encontrei uma caixa de municao.'end
  return result
 end
 if(x-1.65)^2+(y-7.05)^2<.85^2 then return'exit_market_front'end
 if x>9.25 and math.abs(y-12.95)<1.2 then
  if not flags().market_glass823_open then flags().market_glass823_open=true;opening=0;M.release();require('sound626').emit('porta_abrir');return'Abri as portas de vidro.'end
  if M.state()==4 then return'exit_market_glass'end
 end
end
function M.release()depth,key=nil,nil end
return M
