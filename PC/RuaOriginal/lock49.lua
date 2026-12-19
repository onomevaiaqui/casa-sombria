local Lock49={}
function Lock49.enter(inv)
 inv.mode='cryptex'
 inv.rings49=inv.rings49 or {16,12,21,20,15}
 inv.ring49=1;inv.frame49=nil;inv.message=nil
end
function Lock49.input(inv,p)
 if inv.frame49 then
  if p.b and inv.frame49>=30 then inv.mode='grid';inv.message='Peguei o fusivel de porcelana.' end
  return
 end
 local r=inv.rings49
 if p.left or p.right then inv.ring49=(inv.ring49-1+(p.right and 1 or -1))%5+1 end
 if p.up or p.down then
  local k=inv.ring49
  r[k]=(r[k]-1+(p.up and 1 or -1))%26+1
  inv.message=nil
  require('sound626').emit('macaneta')
 end
 if p.b then
  local letters={}
  for i=1,5 do letters[i]=string.char(64+r[i])end
  if table.concat(letters)~='LUTOS' then inv.message='O mecanismo continua travado.';return end
  if inv.bag[inv.selected]~='cryptex49' then inv.mode='grid';return end
  inv.frame49=0;inv.message=nil
  inv.collected.open49=true
  if inv.collected.fuse48 or inv.collected.installed48 then
   table.remove(inv.bag,inv.selected)
  else
   inv.bag[inv.selected]='fuse48'
   inv.collected.fuse48=true
  end
  inv.combineSource=nil
  require('sound626').emit('portao_metal')
 end
end
function Lock49.draw(inv)
 for i,v in ipairs(Lock49.colors)do ui.palset(i-1,v)end
 ui.palset(240,0);ui.palset(241,32767);ui.palset(242,15*1024+24*32+31)
 local frame=inv.frame49 and math.min(5,math.floor(inv.frame49/6))or 0
 for j=0,2 do ui.spr(inv.sprites['item_cry49_'..frame..'_'..j],0,j*90)end
 ui.print('INVENTARIO  /  CRYPTEX',14,12,241)
 if inv.frame49 then
  inv.frame49=inv.frame49+1
  if frame==5 then ui.print('FUSIVEL DE PORCELANA',14,225,242);ui.print('ACAO - Continuar',14,249,241)end
  return
 end
 for k,n in ipairs(inv.rings49)do
  local x=121+(k-1)*42
  ui.spr(inv.sprites['item_dial49_'..k..string.char(64+n)],x,68)
  if k==inv.ring49 then
   ui.rect(x+1,114,x+40,155,242)
   for j=0,4 do
    ui.rectfill(x+15+j,57+j,x+26-j,58+j,242)
    ui.rectfill(x+15+j,212-j,x+26-j,213-j,242)
   end
  end
 end
 ui.print(inv.message or 'Alinhe as cinco letras.',14,225,242)
 ui.print('< > ANEL    CIMA/BAIXO GIRAR    ACAO ABRIR    VOLTAR',14,249,241)
end
