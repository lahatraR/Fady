class_name RiverLife
extends Node2D
## La vie de la rivière (priorité 4) : de temps en temps, un rond s'ouvre sur l'eau (une goutte
## tombée d'une feuille, un insecte, un poisson qui happe) ; parfois, un poisson saute hors de
## l'eau et y retombe, dans une petite gerbe et un grand rond.
##
## Les ronds sont ceux des traces du héros (Footprints.add_ripple) : un seul dessin pour tous.
## Le poisson est un petit dessin en trois images (art/ambiance/fish.png : il monte, il est en
## haut, il retombe). Se place dans la carte juste après les traces, avant « World » : tout se
## passe à la surface de l'eau, sous les pieds de tout le monde.

const FISH_SHEET := preload("res://art/ambiance/fish.png")
const FISH_FRAMES := 3
## Le saut : sa durée (secondes), sa hauteur et sa longueur (pixels du monde).
const JUMP_TIME := 0.7
const JUMP_HEIGHT := 18.0
const JUMP_LENGTH := 16.0
## La taille du rond quand le poisson part, et quand il retombe (1 = le rond d'un pas).
const TAKE_OFF_RIPPLE := 0.8
const LANDING_RIPPLE := 1.6
## Un point de la rivière tiré au hasard est au moins à cette distance de la berge (pixels).
const BANK_MARGIN := 8.0

## La forme de l'eau (la CollisionPolygon2D de la rivière).
@export var water: CollisionPolygon2D
## Les traces : ce sont elles qui dessinent les ronds.
@export var traces: Footprints
## L'écart entre deux ronds (secondes, au hasard entre les deux), et entre deux sauts.
@export var ripple_interval := Vector2(0.6, 2.0)
@export var jump_interval := Vector2(12.0, 28.0)

var _rng := RandomNumberGenerator.new()
var _ripple_left := 0.0
var _jump_left := 0.0
## L'eau, en coordonnées du monde, et le rectangle qui la contient.
var _polygon := PackedVector2Array()
var _bounds := Rect2()
var _fish := Sprite2D.new()
## Le saut en cours : depuis combien de temps (négatif : pas de saut), d'où, vers où.
var _jump_time := -1.0
var _jump_from := Vector2.ZERO
var _jump_side := 1.0


func _ready() -> void:
	_rng.randomize()
	if water != null:
		_polygon = water.global_transform * water.polygon
		_bounds = Rect2(_polygon[0], Vector2.ZERO)
		for point: Vector2 in _polygon:
			_bounds = _bounds.expand(point)
	_fish.name = "Fish"
	_fish.texture = FISH_SHEET
	_fish.hframes = FISH_FRAMES
	_fish.scale = Vector2.ONE * PixelArt.SCALE
	_fish.visible = false
	add_child(_fish)
	_ripple_left = _rng.randf_range(ripple_interval.x, ripple_interval.y)
	# Le premier saut vient vite : on voit tôt que la rivière est vivante.
	_jump_left = _rng.randf_range(4.0, jump_interval.x)


## Vrai pendant le saut d'un poisson (pour les tests).
func is_jumping() -> bool:
	return _jump_time >= 0.0


## Un point de l'eau au hasard, loin des berges ; Vector2.INF si l'eau est introuvable.
func random_point_in_water() -> Vector2:
	if _polygon.is_empty():
		return Vector2.INF
	for attempt: int in 30:
		var point := Vector2(_rng.randf_range(_bounds.position.x, _bounds.end.x),
				_rng.randf_range(_bounds.position.y, _bounds.end.y))
		if _in_water(point) and _in_water(point + Vector2(BANK_MARGIN, 0.0)) and _in_water(point - Vector2(BANK_MARGIN, 0.0)):
			return point.round()
	return Vector2.INF


## Un poisson saute, ici (ou n'importe où dans l'eau).
func jump_fish(at := Vector2.INF) -> void:
	var start := at if at != Vector2.INF else random_point_in_water()
	if start == Vector2.INF:
		return
	_jump_from = start
	_jump_side = 1.0 if _rng.randf() < 0.5 else -1.0
	_jump_time = 0.0
	_fish.flip_h = _jump_side < 0.0
	_fish.visible = true
	_place_fish()
	if traces != null:
		traces.add_ripple(start, TAKE_OFF_RIPPLE)


func _process(delta: float) -> void:
	_ripple_left -= delta
	if _ripple_left <= 0.0:
		_ripple_left = _rng.randf_range(ripple_interval.x, ripple_interval.y)
		var point := random_point_in_water()
		if point != Vector2.INF and traces != null:
			traces.add_ripple(point, _rng.randf_range(0.6, 1.0))
	_jump_left -= delta
	if _jump_left <= 0.0:
		_jump_left = _rng.randf_range(jump_interval.x, jump_interval.y)
		if not is_jumping():
			jump_fish()
	if is_jumping():
		_jump_time += delta
		if _jump_time >= JUMP_TIME:
			_land()
		else:
			_place_fish()


## Le poisson sur son arc : il monte, passe en haut, retombe un peu plus loin.
func _place_fish() -> void:
	var t := _jump_time / JUMP_TIME
	_fish.position = (_jump_from + Vector2(_jump_side * JUMP_LENGTH * t, -JUMP_HEIGHT * 4.0 * t * (1.0 - t))).round()
	_fish.frame = 0 if t < 0.38 else (1 if t < 0.62 else 2)


## Il retombe : une petite gerbe, un grand rond.
func _land() -> void:
	_jump_time = -1.0
	_fish.visible = false
	var landing := (_jump_from + Vector2(_jump_side * JUMP_LENGTH, 0.0)).round()
	if traces != null:
		traces.add_ripple(landing, LANDING_RIPPLE)
	var splash := Splash.new()
	splash.position = landing
	add_child(splash)
	splash.restart()
	get_tree().create_timer(1.0).timeout.connect(splash.queue_free)


func _in_water(point: Vector2) -> bool:
	return Geometry2D.is_point_in_polygon(point, _polygon)
