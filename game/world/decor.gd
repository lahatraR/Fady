class_name Decor
extends StaticBody2D
## Un élément de décor : maison, arbre, fougère...
##
## Un dessin, et un petit obstacle à sa base (son « empreinte au sol ») pour qu'on ne marche
## pas à travers. L'obstacle est aux pieds seulement : en vue 3/4, le joueur peut passer
## DERRIÈRE le feuillage d'un arbre, mais pas à travers son tronc.

## Le vent, partagé par tout ce qui se balance : régler sa force règle toute la forêt.
const WIND := preload("res://world/effects/wind_sway.tres")

## Le dessin (game/art/objects/).
@export var texture: Texture2D
## Agrandissement : 2 = taille normale. 3 ou 4 pour les grands éléments (maisons, arbres),
## afin qu'une maison ne soit pas de la taille d'un personnage. Toujours un entier.
@export_range(1, 6) var pixel_scale := PixelArt.SCALE
## L'empreinte au sol, en pixels du DESSIN (elle est agrandie avec lui).
## (0, 0) = aucun obstacle : on passe à travers (fougères, herbes).
@export var footprint := Vector2(10, 4)
## Le feuillage bouge dans le vent (arbres, fougères). Pas les maisons ni les rochers.
@export var sways_in_wind := false
## Le feuillage devient transparent quand le héros passe derrière (les grands arbres) : on ne
## le perd jamais de vue.
@export var fades_behind := false

## La transparence du feuillage quand le héros est derrière, et la vitesse du fondu.
const BEHIND_ALPHA := 0.45
const FADE_SPEED := 6.0

var _player: Node2D

@onready var _sprite: Sprite2D = $Sprite


func _ready() -> void:
	PixelArt.setup_sprite(_sprite, texture, pixel_scale)
	if sways_in_wind:
		_sprite.material = WIND
	set_physics_process(fades_behind)
	if footprint == Vector2.ZERO:
		return
	# La forme est créée en code : chaque décor a sa propre taille d'empreinte.
	var shape := RectangleShape2D.new()
	shape.size = footprint * pixel_scale
	var collision := CollisionShape2D.new()
	collision.shape = shape
	collision.position = Vector2(0.0, -shape.size.y / 2.0)
	add_child(collision)


## Le héros est-il derrière le feuillage ? (plus haut que le pied de l'arbre, et dans son dessin)
func _physics_process(delta: float) -> void:
	if _player == null:
		_player = get_tree().get_first_node_in_group(&"player") as Node2D
		if _player == null:
			return
	var size := _sprite.texture.get_size() * _sprite.scale
	var to_player := _player.global_position - global_position
	var behind := to_player.y < -6.0 and to_player.y > -size.y + 8.0 and absf(to_player.x) < size.x * 0.42
	var wanted := BEHIND_ALPHA if behind else 1.0
	_sprite.modulate.a = move_toward(_sprite.modulate.a, wanted, FADE_SPEED * delta)
