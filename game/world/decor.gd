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
## Le dessin devient transparent quand le héros passe derrière (les grands arbres, les
## maisons) : on ne le perd jamais de vue.
@export var fades_behind := false

## La transparence du dessin quand le héros est derrière, et la vitesse du fondu.
const BEHIND_ALPHA := 0.45
const FADE_SPEED := 6.0
## Des points du corps du héros, au-dessus de ses pieds (les jambes, la poitrine, la tête) :
## si l'un d'eux est caché par un pixel plein du dessin, le dessin s'efface.
const HERO_POINTS: Array[Vector2] = [Vector2(0, -10), Vector2(0, -28), Vector2(0, -46)]

var _player: Node2D
## Les pixels de chaque dessin qui s'efface, lus une seule fois (beaucoup d'arbres partagent
## le même dessin).
static var _pixels_of: Dictionary[Texture2D, Image] = {}

## Les pixels du dessin, pour savoir lesquels sont pleins (seulement s'il s'efface).
var _pixels: Image

@onready var _sprite: Sprite2D = $Sprite


func _ready() -> void:
	PixelArt.setup_sprite(_sprite, texture, pixel_scale)
	if sways_in_wind:
		_sprite.material = WIND
	set_physics_process(fades_behind)
	if fades_behind and texture != null:
		if not _pixels_of.has(texture):
			var image := texture.get_image()
			if image.is_compressed():
				image.decompress()
			_pixels_of[texture] = image
		_pixels = _pixels_of[texture]
	if footprint == Vector2.ZERO:
		return
	# La forme est créée en code : chaque décor a sa propre taille d'empreinte.
	var shape := RectangleShape2D.new()
	shape.size = footprint * pixel_scale
	var collision := CollisionShape2D.new()
	collision.shape = shape
	collision.position = Vector2(0.0, -shape.size.y / 2.0)
	add_child(collision)


## Le héros est-il derrière le dessin ? Plus haut que son pied, et caché par ses pixels pleins
## (pas seulement dans son rectangle : on voit le héros entre les branches, à côté du toit).
func _physics_process(delta: float) -> void:
	if _player == null:
		_player = get_tree().get_first_node_in_group(&"player") as Node2D
		if _player == null:
			return
	var behind := _player.global_position.y < global_position.y - 6.0 and _hides(_player.global_position)
	var wanted := BEHIND_ALPHA if behind else 1.0
	_sprite.modulate.a = move_toward(_sprite.modulate.a, wanted, FADE_SPEED * delta)


## Vrai si un des points du corps du héros (debout en feet) tombe sur un pixel plein du dessin.
func _hides(feet: Vector2) -> bool:
	if _pixels == null:
		return false
	for point: Vector2 in HERO_POINTS:
		var texel := _sprite.to_local(feet + point) - _sprite.offset
		var x := int(floorf(texel.x))
		var y := int(floorf(texel.y))
		if x >= 0 and y >= 0 and x < _pixels.get_width() and y < _pixels.get_height() and _pixels.get_pixel(x, y).a > 0.5:
			return true
	return false
