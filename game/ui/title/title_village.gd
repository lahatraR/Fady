class_name TitleVillage
extends Node2D
## La vie sur l'écran titre : la famille passe sur la route rouge, un enfant court, un zébu
## broute, des poules picorent et des oiseaux traversent le ciel du soir.
##
## Tout est placé dans l'image du paysage (1152 × 648, les hautes terres du lot 5) : l'écran
## titre agrandit l'ensemble pour couvrir la fenêtre. Les personnages sont ceux du lot 3,
## les animaux ceux du lot 4, animés par Figure.

## Les membres de la famille qu'on croise sur la route (le père et la mère sont loin, à
## l'étranger : on ne les croise pas ici).
const FAMILY: Array[String] = [
	"grandma_soa", "great_uncle", "aunt_lalao", "aunt_voahangy", "uncle_haja",
	"brother_mamy", "sister_nirina", "cousin_fara", "cousin_toky", "niece_kanto", "nephew_tsiry",
]
## Les enfants courent au lieu de marcher.
const CHILDREN: Array[String] = ["niece_kanto", "nephew_tsiry"]
## La largeur de l'image du paysage, et la route : la hauteur des pieds, de loin à près.
const STAGE_WIDTH := 1152.0
const ROAD := Vector2(614.0, 640.0)
## Au-delà de ce bord, un passant est sorti de l'écran.
const MARGIN := 60.0
const WALKER_COUNT := 4
const WALK_SPEED := 40.0
const RUN_SPEED := 95.0
## Un passant s'arrête parfois pour saluer ou parler (secondes d'arrêt, et chance par
## seconde de marche).
const STOP_TIME := Vector2(1.5, 3.0)
const STOP_CHANCE := 0.06
## Le retour d'un passant sorti de l'écran, après une petite attente (secondes).
const RESPAWN_DELAY := Vector2(0.5, 3.5)
## Les oiseaux : une volée toutes les tant de secondes, à cette hauteur, à cette vitesse.
const FLOCK_INTERVAL := Vector2(6.0, 12.0)
const FLOCK_HEIGHT := Vector2(60.0, 170.0)
const FLOCK_SPEED := 120.0
## La lumière du soir sur les personnages, un peu plus claire que sur le paysage : ils
## restent lisibles.
const DUSK_TINT := Color(0.9, 0.8, 0.84)

var _rng := RandomNumberGenerator.new()
var _walkers: Array[Walker] = []
var _birds: Array[Bird] = []
var _chickens: Array[Figure] = []
var _next_flock := 2.0


func _ready() -> void:
	_rng.randomize()
	# Trié en Y : un passant plus près (plus bas) passe devant les autres.
	y_sort_enabled = true
	_add_animal("zebu_peau1", &"graze", &"left", Vector2(965.0, 628.0))
	_add_animal("zebu_blanc", &"graze", &"right", Vector2(860.0, 620.0))
	for spot: Vector2 in [Vector2(212.0, 636.0), Vector2(248.0, 630.0), Vector2(1040.0, 638.0)]:
		var chicken := _add_animal("chicken_laterite" if _chickens.size() % 2 == 0 else "chicken_blanc", &"peck", &"right", spot)
		_chickens.append(chicken)
	_add_animal("dog_taxi", &"sit", &"down", Vector2(150.0, 640.0))
	for index: int in WALKER_COUNT:
		var walker := _new_walker()
		# Au départ, les passants sont déjà sur la route, répartis sur la largeur.
		walker.figure.position.x = lerpf(120.0, STAGE_WIDTH - 120.0, (index + 0.5) / WALKER_COUNT)


## Le nombre de passants sur la route et d'oiseaux dans le ciel (pour les tests).
func walker_count() -> int:
	return _walkers.size()


func bird_count() -> int:
	return _birds.size()


func _process(delta: float) -> void:
	for walker: Walker in _walkers:
		_move_walker(walker, delta)
	_move_birds(delta)
	_next_flock -= delta
	if _next_flock <= 0.0:
		_launch_flock()
		_next_flock = _rng.randf_range(FLOCK_INTERVAL.x, FLOCK_INTERVAL.y)


func _add_animal(key: String, action: StringName, facing: StringName, where: Vector2) -> Figure:
	var figure := Figure.new()
	figure.animal = key
	figure.action = action
	figure.facing = facing
	figure.position = where
	figure.modulate = DUSK_TINT
	add_child(figure)
	return figure


func _new_walker() -> Walker:
	var walker := Walker.new()
	walker.figure = Figure.new()
	walker.figure.modulate = DUSK_TINT
	add_child(walker.figure)
	_walkers.append(walker)
	_dress(walker)
	return walker


## Un nouveau passant : un membre de la famille au hasard, d'un côté de la route.
func _dress(walker: Walker) -> void:
	var key: String = FAMILY[_rng.randi_range(0, FAMILY.size() - 1)]
	walker.child = CHILDREN.has(key)
	walker.direction = 1.0 if _rng.randf() < 0.5 else -1.0
	walker.speed = (RUN_SPEED if walker.child else WALK_SPEED) * _rng.randf_range(0.85, 1.15)
	walker.stopped_for = 0.0
	walker.figure.character = key
	walker.figure.position = Vector2(
		-MARGIN if walker.direction > 0.0 else STAGE_WIDTH + MARGIN,
		roundf(_rng.randf_range(ROAD.x, ROAD.y)))
	walker.figure.show_model(key, true)
	_walk(walker)


func _walk(walker: Walker) -> void:
	walker.figure.act(&"run" if walker.child else &"walk", &"right" if walker.direction > 0.0 else &"left")


func _move_walker(walker: Walker, delta: float) -> void:
	var figure := walker.figure
	if walker.waiting_for > 0.0:
		walker.waiting_for -= delta
		if walker.waiting_for <= 0.0:
			figure.show()
			_dress(walker)
		return
	if walker.stopped_for > 0.0:
		walker.stopped_for -= delta
		if walker.stopped_for <= 0.0:
			_walk(walker)
		return
	figure.position.x += walker.direction * walker.speed * delta
	# Un adulte s'arrête parfois, face à nous, pour saluer ou parler à quelqu'un.
	if not walker.child and _rng.randf() < STOP_CHANCE * delta and absf(figure.position.x - STAGE_WIDTH / 2.0) < STAGE_WIDTH * 0.4:
		walker.stopped_for = _rng.randf_range(STOP_TIME.x, STOP_TIME.y)
		figure.act(&"wave" if _rng.randf() < 0.5 else &"talk", &"down")
		return
	if figure.position.x < -MARGIN - 1.0 or figure.position.x > STAGE_WIDTH + MARGIN + 1.0:
		figure.hide()
		walker.waiting_for = _rng.randf_range(RESPAWN_DELAY.x, RESPAWN_DELAY.y)


## Une volée de deux à quatre oiseaux traverse le ciel, d'un côté à l'autre.
func _launch_flock() -> void:
	var direction := 1.0 if _rng.randf() < 0.5 else -1.0
	var height := _rng.randf_range(FLOCK_HEIGHT.x, FLOCK_HEIGHT.y)
	for index: int in _rng.randi_range(2, 4):
		var bird := Bird.new()
		bird.direction = direction
		bird.base_height = height + _rng.randf_range(-18.0, 18.0)
		bird.phase = _rng.randf_range(0.0, TAU)
		bird.figure = _add_animal("bird_bois" if _rng.randf() < 0.5 else "bird_cendre", &"fly", &"right" if direction > 0.0 else &"left", Vector2(
			(-MARGIN if direction > 0.0 else STAGE_WIDTH + MARGIN) - direction * index * 34.0,
			bird.base_height))
		# Le battement d'ailes ne boucle pas dans le lot 4 (l'oiseau s'envole puis se pose) :
		# ici, il traverse tout le ciel, alors on le relance à chaque fin.
		bird.figure.animation_finished.connect(_flap.bind(bird.figure))
		_birds.append(bird)


func _flap(figure: Figure) -> void:
	figure.set_frame_and_progress(0, 0.0)
	figure.play()


func _move_birds(delta: float) -> void:
	for bird: Bird in _birds.duplicate():
		bird.phase += delta * 3.0
		bird.figure.position.x += bird.direction * FLOCK_SPEED * delta
		bird.figure.position.y = roundf(bird.base_height + sin(bird.phase) * 6.0)
		var x := bird.figure.position.x
		if (bird.direction > 0.0 and x > STAGE_WIDTH + MARGIN * 3.0) or (bird.direction < 0.0 and x < -MARGIN * 3.0):
			_birds.erase(bird)
			bird.figure.queue_free()


## Un passant : sa figure, son sens de marche et ce qu'il est en train de faire.
class Walker:
	var figure: Figure
	var direction := 1.0
	var speed := 40.0
	var child := false
	## Arrêté (saluer, parler) encore tant de secondes.
	var stopped_for := 0.0
	## Sorti de l'écran : revient dans tant de secondes.
	var waiting_for := 0.0


class Bird:
	var figure: Figure
	var direction := 1.0
	var base_height := 100.0
	var phase := 0.0
