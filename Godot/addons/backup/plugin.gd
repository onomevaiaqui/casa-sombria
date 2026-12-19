@tool
extends EditorPlugin

const TITULO = "Backup no GitHub"
var botao: Button
var dialogo: ConfirmationDialog
var tarefa := Thread.new()

func _enter_tree():
    botao = Button.new()
    botao.text = TITULO
    add_control_to_container(CONTAINER_TOOLBAR, botao)
    dialogo = ConfirmationDialog.new()
    dialogo.title = TITULO
    dialogo.dialog_text = "Salvar as cenas e enviar Godot, PC e .gitignore para o repositório público casa-sombria (main)?\nA pasta Arquivo fica apenas neste computador."
    dialogo.ok_button_text = "Enviar"
    add_child(dialogo)
    botao.pressed.connect(func(): dialogo.popup_centered())
    dialogo.confirmed.connect(enviar)
    set_process(false)

func enviar():
    EditorInterface.save_all_scenes()
    botao.disabled = true
    botao.text = "Enviando…"
    tarefa.start(executar.bind(ProjectSettings.globalize_path("res://addons/backup/backup.sh")))
    set_process(true)

func executar(caminho: String):
    var log_out = []
    var resultado = OS.execute("/bin/bash", [caminho], log_out, true)
    return [resultado, log_out]

func _process(_delta):
    if not tarefa.is_started() or tarefa.is_alive():
        return
    set_process(false)
    var resultado = tarefa.wait_to_finish()
    botao.disabled = false
    botao.text = TITULO
    if resultado[0] == 0:
        print("Backup concluído no GitHub.")
    else:
        push_error("Falha no backup. ", resultado[1])

func _exit_tree():
    if tarefa.is_started():
        tarefa.wait_to_finish()
    remove_control_from_container(CONTAINER_TOOLBAR, botao)
    botao.queue_free()
    dialogo.queue_free()
