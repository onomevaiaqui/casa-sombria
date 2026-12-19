local store47={timer=0}
function store47.near()
 if not front39 or inside39 then return end
 local a,d=x+44,y+80
 if shot==16 and (x-13.1)^2+(y+43.7)^2<1.62^2 and not yard39.flags47().cryptex49 and not yard39.flags47().fuse48 then return 'cryptex49' end
 if a>=-5.23 then return end
 local f=yard39.flags47()
 if math.abs(a+9.9)<.77 and math.abs(d-20)<=2.16 then return 'vent' end
 if not f.driver48 and math.abs(a+8.74)<1.45 and math.abs(d-16.09)<1.02 then return 'driver48' end
 if d>21.88 and d<23.75 and a> -7.52 then return 'quadro' end
 if math.abs(d-25)<=1.25 and a> -7.42 then return 'saida' end
end
function store47.message(msg)
 notice=msg;noticeTime=2.1
end
function store47.consume(id)
 local inv=medicineInventory
 for i,v in ipairs(inv.bag)do
  if v==id then
   table.remove(inv.bag,i)
   inv.selected=math.max(1,math.min(inv.selected or 1,#inv.bag))
   if inv.combineSource==id then inv.combineSource=nil end
   return true
  end
 end
 return false
end
function store47.use()
 local f=yard39.flags47()
 local n=store47.near()
 if n=='driver48' or n=='cryptex49' then
  local r=medicineInventory:collect({id=n})
  store47.message(r=='ITEM COLETADO' and (n=='driver48' and 'Peguei uma chave de fenda.' or 'Peguei o cryptex. Posso inspeciona-lo na bolsa.') or r)
 elseif n=='vent' then
  if f.vent48 then store47.startVent()
  elseif store47.consume('driver48') then
   f.vent48=true
   require('sound626').emit('portao_metal')
   store47.message('Tampa removida. Use ACAO para rastejar.')
  else store47.message('Parafusos presos. Preciso de uma chave de fenda.')end
 elseif n=='quadro' then
  store47.active=true;store47.timer=0;noticeTime=0
 elseif n=='saida' then
  if not f.motor48 then store47.message('Sem energia. Verifique o quadro ao lado da porta.')
  else
   require('sound626').emit('porta_abrir')
   x,y,angle=-47.57,-55,math.pi/2
   f.motor48=nil
   store47.message('A porta de carga fechou atras de mim.')
  end
 end
end
function store47.tick(a,b,dt)
 local f=yard39.flags47()
 if a then store47.active=false;return end
 if store47.timer>0 then
  store47.timer=store47.timer-dt
  if store47.timer<=0 then store47.active=false;store47.message('Motor ligado. A porta 05 abriu.')end
 elseif b and not f.installed48 then
  if store47.consume('fuse48') then
   f.installed48=true;require('sound626').emit('macaneta')
  end
 elseif b and not f.motor48 then
  f.motor48=true;store47.timer=.85
  require('sound626').emit('porta_abrir')
 end
end
function store47.draw()
 local f=yard39.flags47()
 local k=f.motor48 and 26 or f.installed48 and 25 or 21
 for i=0,2 do ui.spr(sprites['rua_servico_'..k..'_'..i],0,i*90)end
 ui.rectfill(0,0,479,16,240)
 ui.print('05 / MOTOR DA PORTA',8,5,241)
 ui.rectfill(0,247,479,269,240)
 local msg=f.motor48 and 'Motor ligado.' or f.installed48 and 'ACAO - Acionar a alavanca' or medicineInventory:has('fuse48') and 'ACAO - Instalar o fusivel' or 'Falta o fusivel central.'
 ui.print(msg,8,254,241);ui.print('VOLTAR - Sair',354,254,241)
end
function store47.hint()
 local f=yard39.flags47()
 local n=store47.near()
 if n=='vent'then return f.vent48 and 'Rastejar pelo duto' or 'Examinar a tampa do duto'end
 return ({driver48='Abrir caixa de ferramentas',cryptex49='Pegar cryptex',quadro='Examinar quadro eletrico',saida='Porta 05'})[n]
end
function store47.glint(dt)
 if front39 and not inside39 and shot==16 and not yard39.flags47().cryptex49 and not yard39.flags47().fuse48 then
  local u,v=192,132
  ui.rectfill(u-10,v-3,u+10,v+4,240)
  for j=-2,2 do
   ui.rectfill(u+3*j-1,v-3,u+3*j,v+2,1)
   ui.rectfill(u+3*j-1,v-2,u+3*j,v-1,241)
  end
  store47.clock=((store47.clock or 0)+dt)%1.6
  if store47.clock<.33 then ui.rectfill(u-9,v-5,u-3,v-5,241);ui.rectfill(u-6,v-8,u-6,v-2,241)end
  return
 end
 if not front39 or inside39 or x>=-48.9 or y< -70 or y> -50 then return end
 local f=yard39.flags47()
 if y>=-60 or f.driver48 then return end
 local a,d,h=-53.04,-63.91,2.33
 local m=cameras[shot].m
 local function dot(v)return v[1]*a+v[2]*d+v[3]*h+v[4]end
 local w=dot(m[4])
 if w<.3 then return end
 local u,v=math.floor(240*(1+dot(m[1])/w)),math.floor(135*(1-dot(m[2])/w))
 if u<6 or v<20 or u>473 or v>247 then return end
 store47.clock=((store47.clock or 0)+dt)%1.8
 if store47.clock<.38 then
  local r=math.floor(4*math.sin(store47.clock*8.26))
  ui.rectfill(u-r,v,u+r,v,241);ui.rectfill(u,v-r,u,v+r,241)
 end
end
