# A Última Entrega

Abra project.godot na Godot 4.8. F5 inicia o menu. C testa o cryptex em GDScript. Enter abre a versão anterior no navegador se Arquivo/outputs/RuaOriginal/Jogar.html estiver presente na raiz do repositório. O teste nativo é independente do inventário e dos saves da versão anterior.

O desenvolvimento novo usa Godot com resolução interna de 480 × 270, filtro nearest e cenários pré-renderizados. Preserve as câmeras, colisões, controles e a arte validados ao migrar cada região. Para testar o cryptex, execute na pasta Godot:

    godot --headless --editor --quit
    godot --headless --script teste.gd

## Backup

Salve os scripts e use Backup no GitHub na barra superior. Após a confirmação, o editor salva as cenas, registra as alterações em Godot, PC e .gitignore e envia os commits da branch main para origin/main. Confira a saída. Requer Git autenticado e Bash no Linux. Em caso de falha no envio, o commit permanece local.

Arquivo contém os materiais de produção e a versão anterior. Essa pasta fica fora do Git. Guarde uma cópia privada separada para restaurar esses materiais em outra máquina.
