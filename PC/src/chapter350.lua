local C={}
local dialogue=require('subtitles').new()
local inv,refs
local function near(x,y,a,b,r)return(x-a)^2+(y-b)^2<(r or .8)^2 end
local function flags()return inv and inv.collected or{}end
function C.setup(inventory,sprites)inv,refs=inventory,sprites end
function C.busy()return dialogue.active end
function C.reset()dialogue:close();dialogue.toastTime=0 end
local function collect(id,document,question)
 dialogue:ask(question,function()
  local result=inv:collect({id=id,document=document})
  if result=='INVENTARIO CHEIO'then dialogue:notify('Nao tenho espaco. Posso voltar para buscar depois.');return end
  inv:open();inv.tab=document and 2 or 1;inv.focus=document and 'files'or 'items';inv.mode='grid';inv.previous={b=true}
  if document then inv.fileSelected=#inv.files else inv.selected=#inv.bag end
 end)
end
function C.nearOutside(x,y)
 return near(x,y,-8.2,-63.9,1.15)or near(x,y,-8.2,-59.1,1.0)
end
function C.actionOutside(x,y)
 local f=flags()
 if near(x,y,-8.2,-63.9,1.15)then
  if f.market_service_open then return 'enter_market_service'end
  dialogue:open({'Tabuas pregadas sobre a porta de servico. A madeira esta apodrecida.','Posso tentar quebra-las com a machadinha.'});return
 end
 if near(x,y,-8.2,-59.1,1.0)then
  if f.market_front_open then return 'enter_market_front'end
  dialogue:open({'A persiana esta travada por dentro. Deve haver outra entrada.'});return
 end
end
function C.hit(x,y,angle,equipped)
 local f=flags();if f.market_service_open or not near(x,y,-8.2,-63.9,1.2)then return end
 if equipped~='crowbar'then return 'Preciso da machadinha para quebrar estas tabuas.'end
 local dx,dy=-9.1-x,-63.9-y;local length=math.sqrt(dx*dx+dy*dy)
 if length>.05 and(math.sin(angle)*dx-math.cos(angle)*dy)/length<.55 then return end
 f.market_board_hits=(f.market_board_hits or 0)+1
 if f.market_board_hits>=3 then f.market_service_open=true;return 'As tabuas cederam. B: entrar pela porta de servico.'end
 return 'A madeira esta cedendo...'
end
function C.actionInside(x,y)
 local f=flags()
 if near(x,y,9.55,1.2,.8)then return 'exit_market_service'end
 if near(x,y,5,.5,.8)then
  if f.market_front_open then return 'exit_market_front'end
  dialogue:open({'O mecanismo da persiana esta ligado ao deposito. Preciso destrava-lo por dentro.'});return
 end
 if near(x,y,7.3,5.25,.85)then
  if f.market_stock_open then dialogue:open({'A porta do deposito esta aberta.'})
  else
   f.market_stock_open=true;require('sound626').emit('porta_abrir')
   dialogue:notify('Abri a porta do depósito.')end
  return
 end
 if y>5.8 then
  if near(x,y,5.9,6.65,.75)and not f.medkit then collect('medkit',false,'Pegar o kit medico?');return end
  if near(x,y,8.95,6.9,.85)then
   if not f.market_front_open then f.market_front_open=true;dialogue:notify('A persiana da frente foi destravada. Tenho um caminho de volta.')
   else dialogue:open({'A saida pela frente ja esta liberada.'})end
   return
  end
 end
 dialogue:open({'Prateleiras empoeiradas e comida esquecida. O lugar foi abandonado as pressas.'})
end
function C.tick(dt,x,y,outside,confirm,cancel,left,right)
 dialogue:tick(dt)
 if dialogue.active then dialogue:handle(confirm,cancel,left,right);return end

end
function C.draw(ui)dialogue:draw(ui)end
local pickups={{id='medkit',x=5.9,y=6.65,z=.20,icon='w350_medkit'}}
local function project(m,x,y,z)
 local w=m[4][1]*x+m[4][2]*y+m[4][3]*z+m[4][4];if w<=.1 then return end
 return((m[1][1]*x+m[1][2]*y+m[1][3]*z+m[1][4])/w+1)*240,(1-(m[2][1]*x+m[2][2]*y+m[2][3]*z+m[2][4])/w)*135,w
end
function C.drawPickups(ui,m,inside,region,visible)
 local f=flags()
 if not inside then return end
 for _,p in ipairs(pickups)do if not f[p.id]and((region=='deposito')==(p.y>5.6))then local x,y,z=project(m,p.x,p.y,p.z);if x and x>8 and x<472 and y>18 and y<260 then local v={x,y,z};if not visible or visible(v,v,v)then ui.spr(refs[p.icon],x-8,y-8)end end end end
end
function C.status()return ''end

local nearOutside823,actionOutside823,hit823,drawPickups823=C.nearOutside,C.actionOutside,C.hit,C.drawPickups
function C.nearOutside(x,y)if C.kennedy823 then return x>-9.2 and x<-6.8 and y>-61.5 and y<-56.0 end;return nearOutside823(x,y)end
function C.actionOutside(x,y)
 if C.kennedy823 then
  if flags().market_glass823_open then return 'enter_market_glass'end
  dialogue:open({'A porta esta trancada pelo outro lado'});return
 end
 return actionOutside823(x,y)
end
function C.hit(...)if C.kennedy823 then return end;return hit823(...)end
function C.drawPickups(...)if C.kennedy823 then return end;return drawPickups823(...)end
return C
