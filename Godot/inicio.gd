extends Node2D

const OURO = Color("#edbd75")
const FRAMES = [preload("res://cryptex/Lock49.png"), preload("res://cryptex/Unlock491.png"),
    preload("res://cryptex/Unlock492.png"), preload("res://cryptex/Unlock493.png"),
    preload("res://cryptex/Unlock494.png"), preload("res://cryptex/Open49.png")]
var aneis := "PLUTO"
var indice := 0
var etapa := 0
var teste := false
var aviso := ""
var letras: Array[Texture2D] = []

func _ready():
    for letra in "ABCDEFGHIJKLMNOPQRSTUVWXYZ":
        letras.append(load("res://cryptex/Dial49%s.png" % letra))

func texto(s: String, x: int, y: int, tamanho := 12, cor := Color.WHITE):
    draw_string(ThemeDB.fallback_font, Vector2(x,y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, cor)

func _draw():
    draw_texture(FRAMES[etapa], Vector2.ZERO)
    if not teste:
        texto("A ÚLTIMA ENTREGA", 24, 45, 24, OURO)
        texto("ENTER    Jogar versão atual no navegador", 24, 212)
        texto("C            Testar cryptex na Godot", 24, 232)
        texto(aviso, 24, 254, 11, OURO)
        return
    texto("INVENTÁRIO   /   CRYPTEX", 14, 24)
    if etapa == 0:
        for i in 5:
            var r = Rect2(121+42*i,68,42,134)
            draw_texture_rect_region(letras[aneis.unicode_at(i)-65], r, r)
        draw_rect(Rect2(122+42*indice,114,40,42), OURO, false, 1)
        texto(aviso, 14, 230, 12, OURO)
        texto("A/D   Anel      W/S   Girar      J   Abrir      Esc   Voltar", 14, 255)
    elif etapa == 5:
        texto("FUSÍVEL DE PORCELANA", 14, 230, 12, OURO)
        texto("J   Continuar", 14, 255)

func _unhandled_key_input(e: InputEvent):
    if not e.is_pressed() or e.is_echo() or etapa in [1,2,3,4]:
        return
    aviso = ""
    queue_redraw()
    if not teste:
        if e.keycode == KEY_C:
            teste = true
        elif e.keycode == KEY_ENTER:
            var caminho = ProjectSettings.globalize_path("res://../Arquivo/outputs/RuaOriginal/Jogar.html").simplify_path()
            if not FileAccess.file_exists(caminho) or OS.shell_open(caminho) != OK:
                aviso = "Versão local indisponível. Confira a pasta Arquivo."
        return
    if e.keycode == KEY_ESCAPE or (etapa == 5 and e.keycode == KEY_J):
        teste = false
        etapa = 0
        aneis = "PLUTO"
        indice = 0
        return
    if etapa != 0:
        return
    match e.keycode:
        KEY_A, KEY_LEFT: indice = posmod(indice-1,5)
        KEY_D, KEY_RIGHT: indice = (indice+1)%5
        KEY_W, KEY_UP, KEY_S, KEY_DOWN:
            var delta_letra = 1 if e.keycode in [KEY_W, KEY_UP] else -1
            aneis[indice] = String.chr(65+posmod(aneis.unicode_at(indice)-65+delta_letra,26))
        KEY_J, KEY_ENTER:
            if aneis != "LUTOS":
                aviso = "O mecanismo não cedeu."
                return
            for i in range(1,6):
                etapa = i
                queue_redraw()
                await get_tree().create_timer(0.14).timeout
