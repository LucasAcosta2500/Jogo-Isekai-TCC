extends Node

func _ready():
	print("TESTE INICIADO")
	print("Janela com foco: ", get_window().has_focus())

func _input(event):
	if event is InputEventKey:
		if event.pressed and not event.echo:
			print("TECLA RECEBIDA: ", event.as_text())

func _process(_delta):
	if Input.is_key_pressed(KEY_W):
		print("W PRESSIONADO")
