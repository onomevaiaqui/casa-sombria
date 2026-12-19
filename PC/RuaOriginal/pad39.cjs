// Digital gamepad actions are read once per frame alongside the existing axis file.
module.exports=function({src,read,put}){
 let input=src('input_pc731.lua').replace('function I.sample()',`local padMask=0
local padKeys
function I.down(key)
 if padMask==0 then return false end
 if not padKeys then padKeys={[UP or 1]=1,[DOWN or 3]=2,[LEFT or 4]=4,[RIGHT or 2]=8,
  [BTN_Z or 11]=16,[BTN_G or 13]=32,[BTN_F or 12]=64,[BTN_E or 15]=128,[KICK_X397 or 14]=256} end
 return padMask & (padKeys[key] or 0) ~= 0
end
function I.sample()
 padMask=0
 if io and io.open then
  local p=io.open('/loaded_game/pad39.txt','rb')
  if p then padMask=tonumber(p:read(8)) or 0;p:close() end
 end`)
 put('input_pc731.lua',input)
 for(const file of ['game.lua','street196.lua']){
  const old=read('build/'+file)
  const updated=old.replace(/local function held\((button|k)\)/,s=>s+" if require('input_pc731').down("+(file==='game.lua'?'button':'k')+")then return true end;")
  if(old===updated)throw Error('controle '+file)
  put(file,updated)
 }
}
