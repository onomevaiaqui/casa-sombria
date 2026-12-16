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
