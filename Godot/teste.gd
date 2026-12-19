extends SceneTree
func tecla(cena, codigo):
    var e = InputEventKey.new()
    e.pressed = true
    e.keycode = codigo
    cena._unhandled_key_input(e)

func _initialize():
    testar.call_deferred()

func testar():
    var cena = load("res://inicio.tscn").instantiate()
    root.add_child(cena)
    tecla(cena, KEY_C)
    tecla(cena, KEY_J)
    assert(cena.aviso != "")
    for n in [-4,9,-1,-5,4]:
        for j in abs(n):
            tecla(cena, KEY_S if n < 0 else KEY_W)
        tecla(cena, KEY_D)
    assert(cena.aneis == "LUTOS")
    tecla(cena, KEY_J)
    await create_timer(1).timeout
    assert(cena.etapa == 5)
    tecla(cena, KEY_J)
    assert(not cena.teste)
    print("OK cryptex")
    quit()
