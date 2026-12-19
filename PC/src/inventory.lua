local inspection=require('inspection165')
local theme=require('inventory_theme163')
local Inventory = {}

local items = {
    pistol_ammo856={name='Municao de pistola',detail='Uma caixa de municao encontrada junto ao corpo do escritorio.',usable=false},
    phone_token={name='Ficha telefonica',detail='Uma ficha antiga. Permite salvar o jogo em um telefone publico. Consumida ao salvar.',usable=false},
    remedy_r05={name='Frasco de remedio',detail='R05. Recupera 2 pontos de vida.',usable=true,heal=2},
    remedy_r02={name='Remedio completo',detail='R02. Recupera toda a vida.',usable=true,fullHeal=true},
    back_key39={name='Chave',detail='Uma pequena chave encontrada no campinho. A etiqueta diz: Fundos - 39.',usable=true},
    pills = {name="Analgesico",detail="Alivia as dores.",usable=true,heal=1},
    medkit = {name="Kit medico",detail="Um kit de primeiros socorros. Recupera toda a vida ao usar.",usable=true,fullHeal=true},
    lighter = {name="Isqueiro", detail="Isqueiro vermelho. Ainda tem gas.", usable=true},
    phone = {name="Celular", detail="Meu celular. A tela funciona, mas esta sem sinal.", equippable=true},
    battery = {name="Pilha", detail="Pilha pequena. Parece servir no controle do portao.", usable=true},
    remote = {name="Controle", detail="Controle de portao eletronico. Falta uma pilha.", usable=true},
    collar = {name="Coleira", detail="Uma coleira velha. O nome Cloe esta gravado na placa em forma de osso.", usable=true},
    valve = {name="Volante", detail="Volante de valvula avulso. Tem um encaixe quadrado.", usable=true},
    screwdriver = {name="Chave Phillips", detail="Ponta cruzada para parafusos pequenos.", usable=true},
    cutters = {name="Corta-cadeado", detail="Mandibulas pesadas para cortar metal fino.", usable=true},
    crowbar = {name="Machadinha", detail="Uma machadinha resistente. Posso usa-la como arma e para quebrar tabuas.", equippable=true}
}

local documents = {
 mother_note39={title='Recado da mae',text='Filha, seu irmao foi jogar bola e levou a chave. Ele deve estar no campinho.'},
    family_photo={title='Desenho infantil',text='Um desenho encontrado enrolado no compartimento da coleira da Cloe. Ha algo escrito no verso.'},
    order = {title="Pedido de entrega", text="Pedido 37. Uma pizza grande. Entrega na casa 37. Pagamento na entrega. O cliente pediu para insistir na campainha."},
}

-- Retired prototype keys and notes are no longer spawned.
local pickups = {{["id"]='battery',["room"]='garagem',["x"]=126.95652173913041,["y"]=207.54385964912282},{["id"]='remote',["room"]='garagem',["x"]=126.95652173913041,["y"]=190.1754385964912},{["id"]='screwdriver',["room"]='garagem',["x"]=126.95652173913041,["y"]=197.89473684210526},{["id"]='cutters',["room"]='garagem',["x"]=126.95652173913041,["y"]=168.94736842105263},{["id"]='crowbar',["room"]='corredor',["x"]=214.19354838709677,["y"]=195.0},{["id"]='valve',["room"]='banheiro',["x"]=206.66666666666666,["y"]=195.0},{["id"]='collar',["room"]='quintal',["x"]=240.0,["y"]=197.2}}
for i=#pickups,1,-1 do if pickups[i].id=='crowbar'or pickups[i].room=='quintal'then table.remove(pickups,i)end end

local function wrapped(text, x, y, width, color, maxLines)
    local line, count = "", 0
    for word in text:gmatch("%S+") do
        if #line+#word+1 > width and line~="" then
            ui.print(line,x,y+count*12,color)
            count, line = count+1, ""
            if count >= maxLines then return end
        end
        line = line=="" and word or line.." "..word
    end
    if line~="" and count<maxLines then ui.print(line,x,y+count*12,color) end
end

function Inventory.new(sprites)
    local state = {}
    state.sprites = sprites or {}

    function state:reset()
        require('photo162').reset();require('clue209').reset();self.clueRevealed=false;self.collarBoxOpen=false
        self.bag = {}
        self.files = {"order"}
        self.collected = {}
        self.visible,self.tab,self.focus = false,1,"items"
        self.selected,self.fileSelected = 1,1
        self.mode,self.action,self.inspected,self.message = "grid",1,false,nil
        self.equipped,self.combineSource = nil,nil
        self.remoteReady,self.lit = false,false
        self.previous = {}
        self.reader = nil
    end

    -- Collected records world progress even after the physical key is spent.
    function state:unlockHouse39()
        if not self.collected.house39_rear_open and not self:has('back_key39') then return false end
        self.collected.house39_rear_open=true
        self.collected.back_key39=true
        for i=#self.bag,1,-1 do
            if self.bag[i]=='back_key39' then
                table.remove(self.bag,i)
                if i<self.selected then self.selected=self.selected-1 end
            end
        end
        self.selected=math.max(1,math.min(self.selected,#self.bag))
        if self.combineSource=='back_key39' then self.combineSource=nil;self.mode='grid' end
        if self.equipped=='back_key39' then self.equipped=nil end
        return true
    end

    function state:sanitize()
        local retired={shed_key=true,car_key=true,door_key=true,market_key=true,house12_key=true,letter=true,note=true,gazebo_order=true,market_ledger=true}
        self.bag=type(self.bag)=='table'and self.bag or{}
        self.files=type(self.files)=='table'and self.files or{}
        self.collected=type(self.collected)=='table'and self.collected or{}
        for i=#self.bag,1,-1 do if not items[self.bag[i]]then table.remove(self.bag,i)end end
        if self.collected.house39_rear_open and self:has('back_key39') then self:unlockHouse39() end
        local seen={}
        for i=#self.files,1,-1 do local id=self.files[i];if not documents[id]or seen[id]then table.remove(self.files,i)else seen[id]=true end end
        for id in pairs(retired)do self.collected[id]=nil end
        self.collected.market_returned=nil
        if self.equipped and not items[self.equipped]then self.equipped=nil end
        if self.combineSource and not items[self.combineSource]then self.combineSource=nil end
        self.selected=math.max(1,math.min(self.selected or 1,#self.bag))
        self.fileSelected=math.max(1,math.min(self.fileSelected or 1,#self.files))
    end

    function state:open()
        self:sanitize()
        self.visible = true
        self.mode,self.inspected,self.message = "grid",false,nil
        self.focus=self.tab==1 and "items"or "files"
        self.previous = {}
        self.reader = nil
    end

    function state:close()
        self.visible,self.message,self.combineSource = false,nil,nil
        self.mode = "grid";self.reader=nil
    end

    function state:icon(id,x,y)
        if id=='pistol_ammo856'then ui.rectfill(x+2,y+12,x+30,y+29,243);ui.rectfill(x+4,y+14,x+28,y+27,240);for i=0,3 do ui.rectfill(x+6+i*5,y+8,x+8+i*5,y+22,241)end;return end
        if id=='phone_token'then require('token681').icon(ui,x,y);return end
        if id=='remedy_r05' or id=='remedy_r02' then
            -- Draw solid areas. The PC renderer can skip zero-size rectangles.
            local function fill(a,b,c,d,k) ui.rectfill(x+a,y+b,x+c,y+d,k) end
            fill(10,2,24,7,241)
            fill(12,7,22,11,243)
            fill(6,10,28,32,241)
            fill(8,12,26,30,245)
            fill(8,16,26,27,241)
            fill(15,17,19,26,249)
            fill(12,20,22,23,249)
            ui.print(id=='remedy_r05' and 'R05' or 'R02',x+35,y+16,241)
            return
        end
        if id=="collar"then ui.spr(self.sprites.item_collar215 or self.sprites.item_collar,x,y);return end
        if id=="back_key39"then ui.spr(self.sprites.item_back_key214,x,y);return end
        if id=="crowbar"then require("crowbar160").icon(ui,x,y);return end
        local ref = self.sprites["item_"..(id=="shed_key"and "door_key"or id)]
        if ref and type(ui.spr)=="function" then
            local ok = pcall(ui.spr,ref,x,y)
            if ok then return end
        end
        ui.print("+",x+12,y+12,242)
    end

    function state:has(id)for _,v in ipairs(self.bag)do if v==id then return true end end;return false end

    function state:use(id,room)
        local item=items[id]
        if item and (item.heal or item.fullHeal)then
            if not self:has(id)then return "Este item nao esta no inventario."end
            local life=require('survival158')
            if life.dead or life.hp<=0 then return "Nao posso usar este item agora."end
            if life.hp>=life.maxHp then return "Minha vida ja esta completa."end
            local restored=life.heal(item.fullHeal and life.maxHp or item.heal)
            if restored<=0 then return "Nao foi possivel usar este item."end
            for i,v in ipairs(self.bag)do if v==id then table.remove(self.bag,i);break end end
            self.selected=math.max(1,math.min(self.selected,#self.bag))
            self.inspected=false
            return item.fullHeal and 'Minha vida foi restaurada.'or('Recuperei '..restored..(restored==1 and' ponto de vida.'or' pontos de vida.'))
        end
        if id=="lighter" then
            self.lit = not self.lit
            return self.lit and "O isqueiro esta aceso." or "Apaguei o isqueiro."
        elseif id=="remote" then
            if not self.remoteReady then return "O controle esta sem pilha." end
            return "O controle pisca. Nao ha um receptor ativo aqui."
        elseif id=="battery" then
            return "Posso combinar a pilha com o controle."
        end
        return "Nao ha onde usar este item aqui."
    end

    function state:handle(up,down,left,right,confirm,room,shoulderLeft,shoulderRight)
        local input = {up=up,down=down,left=left,right=right,b=confirm,l=shoulderLeft,r=shoulderRight}
        local pressed = {}
        for key,value in pairs(input) do
            pressed[key] = value and not self.previous[key]
        end
        self.previous = input
        if self.mode=='read'and self.reader then
            if self.reader:handle(pressed)then self.mode='grid';self.reader=nil end
            return
        end
        if pressed.l or pressed.r then
            self.tab=self.tab==1 and 2 or 1;self.focus=self.tab==1 and "items"or "files"
            self.mode,self.inspected,self.message,self.combineSource="grid",false,nil,nil
            return
        end
        if self.mode=="actions" then
            if pressed.up then self.action = (self.action+1)%3+1 end
            if pressed.down then self.action = self.action%3+1 end
            if pressed.b then
                local id = self.bag[self.selected]
                local item = id and items[id]
                if not item then self.mode="grid";return end
                if self.action==3 then
                    if id=='phone_token'then require('token681').begin();self.mode='grid';return end
                    if id=="collar"or id=="back_key39"then require("clue209").begin(id,self);self.mode="grid";return end
                    self.inspected,self.message,self.mode = true,nil,"grid"
                elseif self.action==2 then
                    self.combineSource,self.mode,self.message = id,"combine","Escolha o segundo item."
                elseif item.equippable then
                    if self.equipped==id then self.equipped=nil else self.equipped=id end
                    self.message = self.equipped and "Item equipado." or "Item desequipado."
                    self.mode = "grid"
                else
                    self.message,self.mode = self:use(id,room),"grid"
                end
            end
            return
        end
        if self.tab==2 then
            self.focus='files'
            if pressed.up then self.fileSelected=math.max(1,self.fileSelected-1);self.mode='grid'end
            if pressed.down then self.fileSelected=math.min(#self.files,self.fileSelected+1);self.mode='grid'end
            if pressed.b and self.files[self.fileSelected]then
                if self.files[self.fileSelected]=='family_photo'then require('photo162').begin(self)
                else self.reader=require('document_reader655').new(self.files[self.fileSelected]);self.mode='read'end
            end
            return
        end
        self.focus='items'
        local old = self.selected
        if pressed.left and (self.selected-1)%3>0 then self.selected=self.selected-1 end
        if pressed.right and (self.selected-1)%3<2 then self.selected=self.selected+1 end
        if pressed.up then
            if self.selected<=3 then
                -- Top row stays in the grid; shoulders select tabs.
            else self.selected=self.selected-3 end
        end
        if pressed.down and self.selected<=3 then self.selected=self.selected+3 end
        if self.selected~=old then self.inspected,self.message=false,nil end
        if pressed.b then
            local id = self.bag[self.selected]
            if self.mode=="combine" then
                local source = self.combineSource
                if id and ((source=="battery" and id=="remote") or (source=="remote" and id=="battery")) and not self.remoteReady then
                    for i,item in ipairs(self.bag) do
                        if item=="battery" then table.remove(self.bag,i);break end
                    end
                    self.remoteReady = true
                    for i,item in ipairs(self.bag) do if item=='remote' then self.selected=i;break end end
                    self.message = "Coloquei a pilha no controle."
                else
                    self.message = id and "Estes itens nao combinam." or "Escolha um item ocupado."
                end
                self.mode,self.combineSource="grid",nil
            elseif id then
                self.mode,self.action,self.message="actions",1,nil
            end
        end
    end

    function state:nearby(room,x,y)
        local best,distance
        for _,pickup in ipairs(pickups) do
            if pickup.room==room and not self.collected[pickup.id]
                and math.abs(x-pickup.x)<=16 and math.abs(y-pickup.y)<=13 then
                local d=(x-pickup.x)^2+(y-pickup.y)^2
                if not distance or d<distance then best,distance=pickup,d end
            end
        end
        return best
    end

    function state:pickupName(p)return p.document and documents[p.id].title or items[p.id].name end

    function state:collect(pickup)
        if type(pickup)~='table'or not(pickup.document and documents[pickup.id]or not pickup.document and items[pickup.id])then return 'ITEM INDISPONIVEL'end
        if self.collected[pickup.id] then return "" end
        if pickup.document then
            self.files[#self.files+1]=pickup.id
            self.collected[pickup.id]=true
            return "ARQUIVO COLETADO"
        end
        if #self.bag>=6 then return "INVENTARIO CHEIO" end
        self.bag[#self.bag+1]=pickup.id
        self.selected=#self.bag
        self.tab,self.focus=1,'items'
        self.collected[pickup.id]=true
        return "ITEM COLETADO"
    end


    function state:back()
        if self.mode~='grid'then self.mode,self.message,self.combineSource='grid',nil,nil;self.reader=nil
        else self:close()end
    end

    function state:draw(palette)
        self:sanitize()
        if self.mode=='read'and self.reader then self.reader:draw();return end
        for i,color in ipairs(palette)do ui.palset(i-1,color)end
        theme.palette(ui);ui.cls(240)
        local frame=theme.frame
        frame(ui,8,8,464,254)
        frame(ui,19,19,91,19,self.tab==1);frame(ui,114,19,91,19,self.tab==2)
        ui.print('ITENS',46,24,self.tab==1 and 241 or 243)
        ui.print('ARQUIVOS',133,24,self.tab==2 and 241 or 243)
        ui.print('L/R: ABAS',380,25,243)
        frame(ui,19,46,148,118)
        ui.print('CONDICAO',29,56,243)
        local hp=require('survival158').hp;local health=hp>=3 and 248 or 249
        ui.line(30,97,46,97,health);ui.line(46,97,51,92,health)
        ui.line(51,92,56,102,health);ui.line(56,102,61,82,health)
        ui.line(61,82,66,105,health);ui.line(66,105,71,97,health)
        ui.line(71,97,95,97,health);ui.line(95,97,100,92,health)
        ui.line(100,92,105,100,health);ui.line(105,100,110,97,health);ui.line(110,97,154,97,health)
        ui.print(hp>=3 and 'ESTAVEL'or(hp==2 and 'ALERTA'or(hp==1 and 'PERIGO'or 'MORTO')),29,120,health)
        ui.print('EQUIPADO',29,145,243)
        local equipped=self.equipped and items[self.equipped]
        ui.print(equipped and equipped.name or 'NENHUM',84,145,241)
        frame(ui,19,180,434,69)
        if self.tab==1 then
            for index=1,6 do
                local x=179+((index-1)%3)*92;local y=46+math.floor((index-1)/3)*59
                frame(ui,x,y,86,54,self.selected==index)
                ui.print('0'..index,x+7,y+6,243)
                local id=self.bag[index]
                if id then self:icon(id,x+27,y+10);if id==self.equipped then ui.print('E',x+72,y+6,248)end end
            end
            ui.print(#self.bag..' / 6 ESPACOS',359,169,243)
            local id=self.bag[self.selected];local item=id and items[id]
            ui.print(item and item.name or 'VAZIO',29,190,241)
            local detail=self.message or(self.inspected and item and inspection.text(item.detail,item.reverseDetail,0,false)or '')
            if self.inspected and id=='remote'and self.remoteReady and not self.message then detail='Controle com a pilha instalada. O LED acende.'end
            if self.inspected and id=='lighter'and not self.message then detail=self.lit and 'Isqueiro vermelho. Esta aceso.'or 'Isqueiro vermelho. Ainda tem gas.'end
            wrapped(detail,29,205,66,243,3)
            if self.mode=='actions'and item then
                frame(ui,307,85,140,74,true)
                ui.print((self.action==1 and '> 'or '  ')..(item.equippable and 'EQUIPAR'or 'USAR'),317,97,self.action==1 and 241 or 243)
                ui.print((self.action==2 and '> 'or '  ')..'COMBINAR',317,115,self.action==2 and 241 or 243)
                ui.print((self.action==3 and '> 'or '  ')..'INSPECIONAR',317,133,self.action==3 and 241 or 243)
            end
        else
            for index,id in ipairs(self.files)do
                local y=46+(index-1)*28
                frame(ui,179,y,274,25,self.fileSelected==index)
                ui.print(documents[id].title,190,y+8,self.fileSelected==index and 241 or 243)
            end
            ui.print('ARQUIVOS NAO OCUPAM ESPACOS',181,169,243)
            local id=self.files[self.fileSelected];local doc=id and documents[id]
            if doc then
                ui.print(doc.title,29,190,241)
                if id=='family_photo'then ui.print('B: EXAMINAR DESENHO',29,205,243)
                else ui.print('B: LER ARQUIVO',29,205,243)end
            end
        end
        ui.print('A: VOLTAR   B: ACOES   L/R: ITENS / ARQUIVOS',29,251,243)
    end

    state:reset()
    return state
end

return Inventory
