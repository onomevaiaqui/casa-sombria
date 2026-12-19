module.exports=function({src,put,read}){
 function sub(str,from,to){
  if(!str.includes(from))throw Error('Missing animation hook '+from)
  return str.replace(from,to)
 }
 const combat=sub(src('combat164.lua'),'\nreturn G', '\n'+read('motion37.lua')+read('stairs41.lua')+`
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
   local starts={descida={-47.48,-46.2,math.pi},golpe={-24.9,-56.2,-math.pi/2},rastejo={-47.48,-65,-math.pi/2},trailer=`)
 put('game.lua',game)
 let street=src('street196.lua')
 const patch=(a,b)=>street=sub(street,a,b)
 patch('local poseName819','local crawlPhase=0\nlocal poseName819')
 patch('local held819=actor.weapon','local bend=front39 and yard39.crouch(x,y)or 0\n local crawling=bend>0 and (clipName=="walk" or clipName=="idle" or clipName=="run")\n local stair=front39 and yard39.stairs(x,y)\n local stairMix=0\n if stair and (clipName=="idle" or clipName=="walk" or clipName=="run") then\n  local u=math.min(1,stair,6-stair)\n  stairMix=u*u*(3-2*u)\n end\n local held819=stairMix==0 and not crawling and actor.weapon')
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
 patch('local guard=held(BTN_E or 15)and not paused','local guard=held(BTN_E or 15)and not paused and not(front39 and yard39.crouch(x,y)>0)')
 patch('>=math.floor(attackClip.count*(strikeKind397=="kick"and .5 or .35))','>=(attackClip.impact or math.floor(attackClip.count*(strikeKind397=="kick"and .5 or .35)))')
 patch('local distance=(run and 4.1070557323','local distance=(front39 and yard39.crouch(x,y)>0 and 1.02 or front39 and yard39.stairs(x,y) and ((analogY or -math.cos(angle))*throttle<0 and 1.5 or .75) or run and 4.1070557323')
 patch('local clip=actor.clips.idle;',`if front39 and yard39.crouch(x,y)>0 then
  local crawl=actor.combat.crawl
  crawlPhase=(crawlPhase+(throttle<0 and -1 or 1)*moved*crawl.fps/1.02)%(crawl.count-1)
 else crawlPhase=0 end
 local clip=actor.clips.idle;`)
 street=street.replace(/\n drawActor\(clip,phase,clipName\)/,'\n if clip==actor.combat.downward then clipName="downward" end\n drawActor(clip,phase,clipName)')
 if(!street.includes('clip==actor.combat.downward'))throw Error('socket')
 put('street196.lua',street)
}
