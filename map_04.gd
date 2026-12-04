extends Node2D

@onready var som = $SomMasmorra

func _ready():
	som.play()
	print("Som da masmorra iniciado: ", som.playing)
