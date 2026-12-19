# A Última Entrega • PC 875

A pasta PC reúne a lógica do jogo para computador, a configuração das câmeras e os testes do Mercado Kennedy. A versão Lupi continua na raiz com seu histórico preservado.

## Executar no Ubuntu

Extraia a cópia privada Ultima-Entrega-PC-875-migracao.zip. Use Python 3.11 ou posterior. No terminal, a partir desta pasta, indique a pasta extraída.

    python3 iniciar.py /caminho/para/Projeto --verificar
    python3 iniciar.py /caminho/para/Projeto
    python3 iniciar.py /caminho/para/Projeto --mercado

Encerre com Ctrl+C. O servidor aceita apenas conexões locais. A verificação compara a distribuição original com os 9.512 arquivos do manifesto. Depois de editar o jogo, diferenças são esperadas.

## Desenvolvimento

O diretório src contém a lógica editável. Os modelos, áudio, animações, fundos pré-renderizados, dependências e dados gerados acompanham a distribuição privada. Para testar uma alteração, copie apenas os arquivos alterados de src para outputs/Previa-Cenario-16.40 dentro de uma cópia de trabalho. Mantenha o original como referência.

A revisão inclui a entrada e o retorno pelo trailer, as quatro inimigas do mercado, o estado das portas de vidro e a revisão dos ângulos internos. Os arquivos cameras.json e collisions.json pertencem a outputs/Mercado-Interior-823. Os scripts auxiliares de renderização e teste são usados dentro de work no projeto de edição completo, com Blender 3.6.23 e as bibliotecas Python apropriadas. Consulte a cena-base antes de gerar novos fundos.

## Pausa e personalização no PC

O analógico esquerdo e a cruz direcional funcionam nos menus e na partida. Para cima avança na direção do personagem, para baixo recua e os lados giram. A troca de câmera mantém o comando. O analógico usa comandos digitais, sem velocidade proporcional à inclinação.

Na partida, pressione M, P ou Start para pausar. Com o teclado padrão, M também retoma o jogo. Ao mirar, H + M continua sendo o chute. Selecione Continuar para retomar ou abra Configurações para ajustar volume, mira automática e controles. Voltar ao menu principal pede confirmação e descarta o progresso desde o último salvamento.

Em Configurações → Controles, clique no nome da ação ou no campo Joystick e pressione o botão desejado. Para alterar o teclado, clique na coluna Teclado. Esc cancela a captura. Atribuir um botão em uso troca os dois comandos. O navegador guarda as escolhas por endereço. A própria pausa também pode ser remapeada.

Aplique juntos game.lua, controls729.js, settings732.js, ambient623.js e audio624.js de src na cópia de desenvolvimento. Mantenha os nomes dos arquivos. Recarregue a página ignorando o cache. Para verificar o menu com Node.js e jsdom 26, execute `node test_menu.cjs`. Para os testes em Lua, com Python e lupa, execute `python3 test_pausa.py /caminho/para/Previa-Cenario-16.40`.

## Rua de serviço do Mercado Kennedy • prévia 42

A prévia inclui as docas, a passagem rastejando pelo depósito 03, as escadas, o beco e a revisão do golpe com o pé de cabra. O código de montagem fica em RuaOriginal. Os números nos nomes dos scripts indicam quando cada componente foi introduzido.

**Pendência do controle físico** — O GameSir Tegenaria Lite foi reconhecido no Linux, mas continua sem responder na prévia do jogador. Os testes com entradas simuladas passaram. O botão de reconexão permite focar o jogo e reiniciar a leitura. O teclado continua disponível.

### Montagem com os arquivos privados

Na raiz do repositório, coloque a cópia de trabalho em work/outputs/Previa-Cenario-16.40 e aplique as alterações de PC/src. Dentro de PC/RuaOriginal, use os fundos da revisão 42, os mapas de profundidade, cidade.txt, motion37.lua e stairs41.lua do projeto privado. Para reexportar as animações, use export37.py e export42.py com bpy e NumPy. O arquivo rua.py gera a cena base e não incorpora todas as alterações posteriores do arquivo Blender.

Execute em PC/RuaOriginal com Node.js, jsdom, libpng e Python com lupa disponíveis.

```sh
mkdir -p build
cc import.c -lpng -o build/import
node build.cjs
node order.cjs
node verify.cjs
python3 test.py ../../work/outputs/Previa-Cenario-16.40
python3 gamepad38.py
```

Abra [subida](http://127.0.0.1:54931/servico.html?entry=escada&v=42), [descida](http://127.0.0.1:54931/servico.html?entry=descida&v=42) ou [depósito 03](http://127.0.0.1:54931/servico.html?entry=rastejo&v=42). O servidor local pode ler o joystick GameSir pelo dispositivo Linux para a prévia em foco. Encerre com Ctrl+C.
