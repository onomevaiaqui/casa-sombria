module.exports=function({src,put,read,art49}){
 function sub(str,from,to){
  if(!str.includes(from))throw Error('Missing animation hook '+from)
  return str.replace(from,to)
 }
 const combat=sub(src('combat164.lua'),'\nreturn G', '\n'+read('motion37.lua')+read('stairs41.lua')+read('kneel43.lua')+`
local defaultAttack,defaultGuard=G.attack,G.guard
function G.attack(clips,id,kind)
 if id=='crowbar' and kind~='kick' then return G.downward end
 return defaultAttack(clips,id,kind)
end
function G.guard(clips,id)
 if id=='crowbar' then return G.downward end
 return defaultGuard(clips,id)
end
G.downward.fps=43.2
G.downward.impact=25
return G`)
 put('combat164.lua',combat)
 let game=read('build/game.lua')
 game=sub(game,'local held819=crowbar.visible','if clip==combat.downward then clipName="downward" end\n    local held819=crowbar.visible')
 game=sub(game,'strike>=math.floor(clip.count*(strikeKind397=="kick"and .5 or .35))','strike>=(clip.impact and clip.impact+1 or math.floor(clip.count*(strikeKind397=="kick"and .5 or .35)))')
 game=sub(game,"local starts={trailer=",`if cfg.entry=='golpe' or cfg.entry=='rastejo' then
    inventory:collect({id='crowbar'});inventory.equipped='crowbar'
   end
   if cfg.entry=='duto48' then inventory:collect({id='driver48'}) end

   local starts={coreto={11.86,-43.3,0},duto48={-53.9,-61.77,math.pi},fusivel48={-50.73,-57.3,math.pi/2},grade03={-53.9,-61.77,math.pi},deposito03={-50.5,-65,-math.pi/2},painel05={-50.73,-57.3,math.pi/2},descida={-47.48,-46.2,math.pi},golpe={-24.9,-56.2,-math.pi/2},rastejo={-47.48,-65,-math.pi/2},trailer=`)
 game=sub(game,'if a and not previousA and not interaction287.busy()and not(street.pickupActive','if a and not previousA and not street.crossing43() and not interaction287.busy()and not(street.pickupActive')
 put('game.lua',game)
 let street=src('street196.lua')
 const patch=(a,b)=>street=sub(street,a,b)
 patch('local poseName819','local crawlPhase=0\nlocal poseName819')
 patch('local held819=actor.weapon','local bend=crossing and crossing.bend or 0\n local crawling=clipName=="kneel"\n local stair=front39 and yard39.stairs(x,y)\n local stairMix=0\n if stair and (clipName=="idle" or clipName=="walk" or clipName=="run") then\n  local u=math.min(1,stair,6-stair)\n  stairMix=u*u*(3-2*u)\n end\n local held819=stairMix==0 and not crawling and actor.weapon')
 patch('local wx,wy=x+ax*cs-az*sn,y+ax*sn+az*cs',`if crawling then
   local crawl=actor.combat.crawl
   local f=math.floor(crawlPhase);local k=f*1224+i*3+1
   local a,b,c=crawl.data:byte(k,k+2)
   local d,e,g=crawl.data:byte(k+1224,k+1226)
   local t=crawlPhase-f
   local l,r=crawl.low,crawl.span
   ax=ax*(1-bend)+bend*factor*(l[1]+(a+(d-a)*t)*r[1]/255)
   ay=ay*(1-bend)+bend*factor*(l[2]+(b+(e-b)*t)*r[2]/255)
   az=az*(1-bend)+bend*factor*(l[3]+(c+(g-c)*t)*r[3]/255)
  end
  if stairMix>0 then
   local up=cs>=0
   local cycle=up and actor.combat.stairsUp or actor.combat.stairsDown
   local frame=((up and stair or -stair)%2)*.5*(cycle.count-1)
   local f=math.floor(frame);local k=f*1224+i*3+1
   local a,b,c=cycle.data:byte(k,k+2)
   local d,e,g=cycle.data:byte(k+1224,k+1226)
   local t=frame-f
   local l,r=cycle.low,cycle.span
   ax=ax*(1-stairMix)+stairMix*factor*(l[1]+(a+(d-a)*t)*r[1]/255)
   ay=ay*(1-stairMix)+stairMix*factor*(l[2]+(b+(e-b)*t)*r[2]/255)
   az=az*(1-stairMix)+stairMix*factor*(l[3]+(c+(g-c)*t)*r[3]/255)
  end
  if front39 then ay=ay+yard39.actorHeight(x,y) end
  local wx,wy=x+ax*cs-az*sn,y+ax*sn+az*cs`)
 patch('local z=ay*factor','local z=ay*factor+(front39 and yard39.actorHeight(x,y) or 0)')
 patch('local guard=held(BTN_E or 15)and not paused','local guard=held(BTN_E or 15)and not paused and not crossing')
 patch('>=math.floor(attackClip.count*(strikeKind397=="kick"and .5 or .35))','>=(attackClip.impact or math.floor(attackClip.count*(strikeKind397=="kick"and .5 or .35)))')
 patch('local distance=(run and 4.1070557323','local distance=(front39 and yard39.stairs(x,y) and ((analogY or -math.cos(angle))*throttle<0 and 1.5 or .75) or run and 4.1070557323')
 patch('local function walkable(px,py)',read('cross43.lua')+`
local function walkable(px,py)
 if front39 and not crossing and shutterBlocks(px,py) then return false end`)
 patch('if passage772.nearDoor(x,y)then notice=', 'if nearShutter() then beginCrossing() elseif passage772.nearDoor(x,y)then notice=')
 patch('elseif not paused and not medicineWasActive and b and not previousB then','elseif not crossing and not paused and not medicineWasActive and b and not previousB then')
 patch('previousA,previousB=a,b',`if crossing then
  if not paused and not life360.dead then advanceCrossing(dt) end
  paused=true
 end
 previousA,previousB=a,b`)
 patch('if poseClip==clip and','if not crossing and poseClip==clip and')
 patch('if noticeTime>0 then',`if not crossing and nearShutter() and not paused then
  require('subtitles').text(ui,'ACAO - Agachar e passar por baixo',8,253,75)
 elseif noticeTime>0 then`)
 patch('function M.pickupActive()return ','function M.crossing43()return crossing~=nil end\nfunction M.pickupActive()return ')
 for(const name of ['reset','enterFront39']){
  patch('function M.'+name+'(px,py,'+'a)','function M.'+name+'(px,py,a) crossing=nil;')
 }
 patch('\n drawActor(clip,phase,clipName)',`\n if crossing and crossing.time>=crossing.align then
  clip=actor.combat.kneel;phase=crossing.phase;clipName="kneel"
  crawlPhase=crossing.crawl%(actor.combat.crawl.count-1)
 end
 drawActor(clip,phase,clipName)`)
 street=street.replace(/\n drawActor\(clip,phase,clipName\)/,'\n if clip==actor.combat.downward then clipName="downward" end\n drawActor(clip,phase,clipName)')
 if(!street.includes('clip==actor.combat.downward'))throw Error('socket')
 patch('local crossing\n',read('events47.lua')+'\nlocal crossing\n')
 patch('if nearShutter() then beginCrossing()', 'if store47.near() then store47.use() elseif nearShutter() then beginCrossing()')
 patch('local a,b=held(BTN_G or 13),held(BTN_Z or 4)',`local a,b=held(BTN_G or 13),held(BTN_Z or 4)
 if store47.active then
  if not paused then store47.tick(a and not previousA,b and not previousB,dt)end
  paused=true
 end`)
 patch('if crossing then\n  if not paused', 'if store47.active then paused=true end\n if crossing then\n  if not paused')
 patch('if not crossing and nearShutter() and not paused then',`if not crossing and not store47.active then store47.glint(dt)end
 if store47.active then store47.draw()
 elseif not crossing and store47.near() and not paused and noticeTime<=0 then
  require('subtitles').text(ui,'ACAO - '..store47.hint(),8,253,75)
 elseif not crossing and nearShutter() and not paused then`)
 patch('function M.pickupActive()return passage772.busy()', 'function M.pickupActive()return store47.active or passage772.busy()')
 street=street.replaceAll('crossing=nil;insideTrailer873=false','crossing=nil;store47.active=false;insideTrailer873=false')
 patch('function M.surface624()',`function M.surface624()
 if insideMarket then return 'azulejo' end
 if insideTrailer873 then return 'metal' end
 if front39 and x< -37 and y> -86.4 and y< -31 then
  if yard39.stairs(x,y)then return 'escada' end
  if y< -81 and x< -44.4 then return 'cascalho' end
  if x< -48.9 then return 'concreto' end
  if yard39.deck(x,y)>0 then return 'metal' end
  if x< -46.3 or x> -38.6 then return 'calcada' end
  return 'asfalto'
 end`)
 let inv=sub(src('inventory.lua'),'local items = {',`local items = {
    cryptex49={name='Cryptex',detail='Um cilindro com cinco aneis. Selecione Inspecionar.',usable=false},
    driver48={name='Chave de fenda',detail='Ponta chata. Serve nos parafusos da tampa do duto.',usable=false},
    fuse48={name='Fusivel',detail='Fusivel de porcelana do motor da porta 05.',usable=false},`)
 inv=read('lock49.lua')+'\nLock49.colors={'+art49.colors.join(',')+'}\n'+inv
 inv=sub(inv,'self.previous = input',`self.previous = input
        if self.mode=="cryptex" then Lock49.input(self,pressed);return end`)
 inv=sub(inv,'if self.action==3 then',`if self.action==3 then
                    if id=='cryptex49' then Lock49.enter(self);return end`)
 inv=sub(inv,'function state:draw(palette)',`function state:draw(palette)
        if self.mode=='cryptex' then Lock49.draw(self);return end`)
 put('inventory.lua',sub(inv,'function state:icon(id,x,y)',`function state:icon(id,x,y)
  if id=='cryptex49'then
   ui.rectfill(x+1,y+12,x+35,y+21,243)
   for i=0,4 do local a=x+6+i*5;ui.rectfill(a,y+9,a+3,y+24,247);ui.rectfill(a,y+14,a+3,y+18,241)end
   return
  end
  if id=='fuse48'then
   ui.rectfill(x+10,y+8,x+24,y+29,243);ui.rectfill(x+7,y+9,x+27,y+21,241)
   ui.rectfill(x+11,y+11,x+23,y+18,245);ui.rectfill(x+15,y+12,x+19,y+16,241);return
  elseif id=='driver48'then
   ui.rectfill(x+15,y+2,x+17,y+26,241);ui.rectfill(x+12,y+18,x+20,y+33,249);return
  end`))
 put('street196.lua',street)
}
