class_name Doorway
extends Area2D
## Un seuil de porte : le héros le franchit en marchant dans son sens, sans touche, comme dans
## les RPG classiques (vers le haut pour entrer dans une maison, vers le bas pour en sortir).
##
## Il faut se tenir sur le seuil ET pousser dans ce sens : passer devant la porte, ou s'y
## arrêter en regardant ailleurs, n'y fait pas entrer. Jamais pendant une scène (héros figé).

## Le héros a franchi le seuil.
signal crossed

## Le sens dans lequel on franchit le seuil.
@export var direction := Vector2.UP

var _player: Player


func _init() -> void:
	monitorable = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


## Donne au seuil sa taille (en pixels du monde, centrée sur le nœud).
func set_size(size: Vector2) -> void:
	var rect := RectangleShape2D.new()
	rect.size = size
	var shape := CollisionShape2D.new()
	shape.name = "Shape"
	shape.shape = rect
	add_child(shape)


func _physics_process(_delta: float) -> void:
	if _player != null and _player.is_pushing(direction):
		crossed.emit()


## Vrai si le héros se tient sur le seuil.
func is_occupied() -> bool:
	return _player != null


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player = body as Player


func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null
