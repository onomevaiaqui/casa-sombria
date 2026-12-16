local S={phase=nil,choice=1,selected=1,pending={},slots={},mode=nil}
local inv,capture,restore,lastSignal
local function copy(v,depth)
 if type(v)~='table'then return type(v)~='function'and type(v)~='userdata'and type(v)~='thread'and v or nil end
 if(depth or 0)>8 then return nil end
 local r={};for k,x in pairs(v)do if type(k)=='number'or type(k)=='string'then local c=copy(x,(depth or 0)+1);if c~=nil then r[k]=c end end end;return r
end
S.copy=copy
function S.primitives(t)local r={};for k,v in pairs(t)do if type(v)=='number'or type(v)=='string'or type(v)=='boolean'then r[k]=v end end;return r end
local function encode(v)
 if type(v)=='table'then local out={'{'};for k,x in pairs(v)do out[#out+1]='['..encode(k)..']='..encode(x)..','end;return table.concat(out)..'}'
 elseif type(v)=='string'then return string.format('%q',v)
 elseif type(v)=='number'and v==v and math.abs(v)<1e12 then return tostring(v)
 elseif type(v)=='boolean'then return tostring(v)end;return 'nil'
end
local function read(path)
 if not io or not io.open then return end
 local ok,result=pcall(function()local f=io.open(path,'rb');if not f then return end;local s=f:read('*a');f:close();return s end);if ok then return result end
end
local browser=read('/loaded_game/save680.browser')~=nil
local function slotPath(slot)return(browser and'/loaded_game/'or'')..'save733_slot'..slot..'.dat'end
local function validSlot(slot)return type(slot)=='number'and slot>=1 and slot<=5 and slot==math.floor(slot)end
local function decode(text)
 if type(text)~='string'or #text>262144 or text:sub(1,7)~='return 'then return end
 local fn=load(text,'saved game','t',{});if not fn then return end
 local ok,d=pcall(fn)
 if ok and type(d)=='table'and(d.version==1 or d.version==2)and type(d.inventory)=='table'and type(d.inventory.bag)=='table'and type(d.inventory.collected)=='table'and type(d.hp)=='number'then return d end
end
local function quote(s)return '"'..tostring(s or''):gsub('\\','\\\\'):gsub('"','\\"'):gsub('\n','\\n'):gsub('\r','\\r')..'"'end
function S.refresh()
 S.slots={};S.occupied={}
 for i=1,5 do local raw=read(slotPath(i));S.occupied[i]=raw~=nil;S.slots[i]=decode(raw)end
end
function S.exists()S.refresh();for i=1,5 do if S.slots[i]then return true end end;return false end
function S.configure(i,c,r)inv,capture,restore=i,c,r end
function S.trackEnemy(name,obj)S.tracked=S.tracked or{};S.tracked[name]=obj end
function S.applyEnemy(name,obj)local d=S.pending[name];if d then for k,v in pairs(d)do obj[k]=v end;S.pending[name]=nil end end
local function emit()
 local visible=S.mode~=nil
 if not visible then if lastSignal~='close'then lastSignal='close';print('SLOTS733|close')end;return end
 local rows={}
 for i=1,5 do local d=S.slots[i];rows[i]='{"slot":'..i..',"occupied":'..tostring(S.occupied and S.occupied[i]or false)..',"valid":'..tostring(d~=nil)..',"hp":'..(d and d.hp or 0)..',"savedAt":'..(d and tonumber(d.savedAt)or 0)..',"place":'..quote(d and(d.place or'Telefone público')or'')..'}'end
 local signal='{"mode":'..quote(S.mode)..',"phase":'..quote(S.phase)..',"selected":'..S.selected..',"message":'..quote(S.message)..',"slots":['..table.concat(rows,',')..']}'
 if signal~=lastSignal then lastSignal=signal;print('SLOTS733|'..signal)end
end
local function close()S.phase=nil;S.mode=nil;S.message=nil;emit()end
function S.load(slot)
 if not validSlot(slot)or not restore then return false,'Não foi possível carregar.'end
 local d=decode(read(slotPath(slot)))
 if not d then return false,'Este slot está vazio ou contém dados inválidos.'end
 local ok,err=pcall(restore,copy(d));if not ok then return false,'Não foi possível carregar esta partida.'end
 S.lastData=copy(d);close();return true
end
local function refund()
 local p=S.pendingSave;if p and p.index then table.insert(inv.bag,math.min(p.index,#inv.bag+1),'phone_token')end
 S.pendingSave=nil
end
local function finishSave(ok,message)
 local p=S.pendingSave
 if ok then S.lastData=copy(p.data);S.pendingSave=nil;S.refresh();inv.selected=math.max(1,math.min(inv.selected or 1,#inv.bag));S.message='Jogo salvo no slot '..string.format('%02d',p.slot)..'. Uma ficha foi utilizada.';print('SFX624|telefone_save')
 else refund();S.message=message or'Não foi possível salvar. A ficha foi devolvida.'end
 S.phase='result';emit()
end
local function writeAtomic(path,text)
 local temp=path..'.tmp';local backup=path..'.bak'
 local ok=pcall(function()local f=assert(io.open(temp,'wb'));assert(f:write(text));assert(f:close())end)
 if not ok then return false end
 if os and os.rename then
  if os.rename(temp,path)then return true end
  if read(path)and os.rename(path,backup)then
   if os.rename(temp,path)then os.remove(backup);return true end
   os.rename(backup,path)
  end
 end
 if os and os.remove then os.remove(temp)end;return false
end
function S.save(slot)
 if not validSlot(slot)or not inv or not capture or S.pendingSave then return false,'Não foi possível salvar.'end
 local index;for i,id in ipairs(inv.bag)do if id=='phone_token'then index=i;break end end
 if not index then return false,'Preciso de uma ficha telefônica para salvar.'end
 table.remove(inv.bag,index)
 local ok,data=pcall(capture)
 if not ok or type(data)~='table'then table.insert(inv.bag,index,'phone_token');return false,'Não foi possível salvar. A ficha foi devolvida.'end
 data.version=2;data.savedAt=os and os.time and os.time()or 0;data.place='Telefone público';data.slot=slot
 local text='return '..encode(data)
 if #text>262144 then table.insert(inv.bag,index,'phone_token');return false,'Não foi possível salvar. A ficha foi devolvida.'end
 S.pendingSave={slot=slot,index=index,data=copy(data),clock=0};S.selected=slot;S.mode='save';S.phase='saving';S.message='Salvando…'
 if browser then
  if os and os.remove then os.remove('/loaded_game/save733.ack')end
  print('SAVE733|'..slot..'|'..text:gsub('.',function(c)return string.format('%02x',c:byte())end))
 else finishSave(writeAtomic(slotPath(slot),text))end
 emit();return true
end
local function pollSave(dt)
 if not S.pendingSave then return end
 local ack=browser and read('/loaded_game/save733.ack')
 if ack then
  if os and os.remove then os.remove('/loaded_game/save733.ack')end
  if ack=='ok:'..S.pendingSave.slot then finishSave(true)else finishSave(false)end
 else
  S.pendingSave.clock=S.pendingSave.clock+math.max(0,dt or 1/60)
  if S.pendingSave.clock>5 then finishSave(false,'O salvamento não foi confirmado. A ficha foi devolvida.')end
 end
end
function S.beginLoadSlots()S.refresh();S.mode='load';S.phase='load_slots';S.selected=1;S.message=nil;S.previous={b=true,a=true};emit()end
function S.begin(i)inv=i;S.phase='intro';S.mode=nil;S.choice=1;S.left,S.right=true,true;return true end
function S.busy()return S.phase~=nil end
function S.loadMenuActive()return S.mode=='load'end
local function activate(slot)
 if not validSlot(slot)then return end;S.selected=slot;S.message=nil
 if S.mode=='load'then
  if decode(read(slotPath(slot)))then S.phase='loading';S.loadClock=0;S.message='Carregando…';print('SFX624|telefone_load')else S.message='Este slot está vazio ou contém dados inválidos.'end
 elseif not inv:has('phone_token')then S.message='Preciso de uma ficha telefônica para salvar.';S.phase='result'
 elseif S.occupied[slot]then S.phase='overwrite'
 else local ok,err=S.save(slot);if not ok then S.message=err;S.phase='result'end end
end
local function process(command)
 if S.pendingSave or S.phase=='loading'then return end
 local slot=tonumber(command:match('^activate:([1-5])$'));local focus=tonumber(command:match('^focus:([1-5])$'))
 if command=='back'or command=='close'then
  if S.phase=='overwrite'then S.phase='save_slots';S.message=nil else close()end
 elseif command=='overwrite'and S.phase=='overwrite'then local ok,err=S.save(S.selected);if not ok then S.message=err;S.phase='result'end
 elseif focus and(S.phase=='load_slots'or S.phase=='save_slots')then S.selected=focus;S.message=nil
 elseif slot and(S.phase=='load_slots'or S.phase=='save_slots')then activate(slot)end
 emit()
end
local function tickSlots(dt)
 if S.phase=='loading'then S.loadClock=(S.loadClock or 0)+math.max(0,dt or 1/60);if S.loadClock>=4.1 then local ok,err=S.load(S.selected);if not ok then S.phase='load_slots';S.message=err end end end
 pollSave(dt)
 local command=browser and read('/loaded_game/slots733.cmd')
 if command then if os and os.remove then os.remove('/loaded_game/slots733.cmd')end;process(command)end
 emit()
end
function S.input(left,right,b,a,up,down,dt)
 if not S.phase then return end
 if S.mode then tickSlots(dt);return end
 if a then close();return end
 if b and S.phase=='intro'then
  if inv:has('phone_token')then S.refresh();S.mode='save';S.phase='save_slots';S.selected=1;S.message=nil;emit()else close()end
 end
end
function S.draw(ui)
 if not S.phase then return end
 if not S.mode then
  require('subtitles').text(ui,'Um telefone público. Preciso de fichas para usar.',32,221,68)
  require('input_prompts729').draw(ui,0);return
 end
 ui.palset(240,0);ui.palset(241,32767);ui.palset(243,16912);ui.cls(240)
 ui.print(S.mode=='save'and'SALVAR JOGO'or'CONTINUAR',40,25,241)
 for i=1,5 do local d=S.slots[i];ui.print((i==S.selected and'> 'or'  ')..string.format('SLOT %02d',i)..'  '..(d and'Telefone público'or'Vazio'),40,65+(i-1)*27,241)end
 if S.message then require('subtitles').text(ui,S.message,32,225,68)end
 require('input_prompts729').draw(ui,0)
end
function S.loadMenuTick(ui)tickSlots(require('frame_time').dt);if S.mode then S.draw(ui)end end
-- Compatibility for older callers; the PC no longer opens a password screen.
S.beginCodeEntry=S.beginLoadSlots;S.codeEntryActive=S.loadMenuActive;S.codeEntryTick=S.loadMenuTick
function S.near(x,y)return(x+3.678833)^2+(y+4.80)^2<1.05^2 end
function S.icon(ui,x,y)return require('token681').icon(ui,x,y)end
return S
