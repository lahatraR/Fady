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

@onready var _sprite: Sprite2D = $Sprite


func _ready() -> void:
	PixelArt.setup_sprite(_sprite, texture, pixel_scale)
	if sways_in_wind:
		_sprite.material = WIND
	if footprint == Vector2.ZERO:
		return
	# La forme est créée en code : chaque décor a sa propre taille d'empreinte.
	var shape := RectangleShape2D.new()
	shape.size = footprint * pixel_scale
	var collision := CollisionShape2D.new()
	collision.shape = shape
	collision.position = Vector2(0.0, -shape.size.y / 2.0)
	add_child(collision)
