class_name BuyerArrival
extends VillageQuest
## « L'acheteur arrive » (lot 9, étape 6) : la fin du chapitre 1.
##
## La quête principale accomplie (Bebe Soa a donné la lettre du père), une scène courte. Un
## bruit de moteur : le héros va voir au bord de la cour. Une voiture bleu nuit, propre, monte
## la piste de terre rouge et se gare. Andriamatoa Rakotobe en descend, entre dans la cour,
## déplie sa chaise et s'assoit ; il parle poliment de « racheter ces terres fatiguées ». Le
## héros regarde ses chaussures, qui brillent dans la poussière rouge. Miantra quitte son banc
## et vient lui demander ses papiers. Il sourit, replie sa chaise et repart.
##
## La scène part de l'événement « quête accomplie », qui n'arrive qu'une fois dans une partie :
## une partie reprise après elle (ou pendant) ne la rejoue pas. Il n'y a rien à remettre en
## place : l'acheteur, sa chaise et sa voiture ne restent pas au village. Pendant la scène, le
## héros est figé (il marche seul jusqu'au bord de la cour) ; ensuite, rien n'est bloqué.

## La scène est finie : la voiture est repartie, Miantra est retournée à son banc (le héros a
## repris la main un peu avant, quand Miantra a fini de parler).
signal finished

const MAIN_QUEST := &"forest_memory"
const VILLAGER_SCENE := preload("res://world/life/villager.tscn")
const DECOR_SCENE := preload("res://world/decor.tscn")
const CHAIR := preload("res://art/places/props/prop_folding_chair.png")
const CAR_MODEL := "buyer_car"
## Le temps de lire « Quête accomplie » avant le bruit du moteur (secondes).
const START_DELAY := 2.5
## Un temps entre deux gestes, pour qu'on voie ce qui se passe (secondes).
const BEAT := 0.6
## Vitesses, en pixels du monde par seconde : la voiture sur la piste, un pas tranquille.
const CAR_SPEED := 90.0
const WALK_SPEED := 60.0
## La portière : à gauche de la voiture garée (on la voit de dos).
const DOOR_OFFSET := Vector2(-44.0, -10.0)
## La chaise, juste derrière lui : son corps cache l'assise, le dossier dépasse derrière ses
## épaules.
const CHAIR_OFFSET := Vector2(0.0, -2.0)
## Où la voiture fait demi-tour, en reculant un peu vers la gauche.
const TURN_OFFSET := Vector2(-20.0, 26.0)

@export var miantra: Villager

@export_group("Places")
## Où la voiture entre (sous le bord bas de la carte), et où elle se gare, sur la piste.
@export var car_from := Vector2(296.0, 1070.0)
@export var car_stop := Vector2(296.0, 612.0)
## Le haut de la piste, par où il entre dans la cour ; sa place, assis sur sa chaise.
@export var path_top := Vector2(300.0, 482.0)
@export var seat := Vector2(334.0, 366.0)
## Où le héros le regarde arriver (assez loin du banc de Mamy : c'est le nom de l'acheteur qui
## s'affiche, le plus proche).
@export var hero_spot := Vector2(284.0, 410.0)
## Le chemin de Miantra depuis son banc (en passant devant l'épicier, sans frôler l'épicerie),
## et sa place, de l'autre côté de l'acheteur.
@export var miantra_via := Vector2(424.0, 548.0)
@export var miantra_spot := Vector2(384.0, 404.0)

var _playing := false
var _car: Vehicle
var _buyer: Villager
var _chair: Decor
var _miantra_walk: Tween
## Là où Miantra travaillait, et ce qu'elle y faisait : elle y retourne après la scène.
var _miantra_home := Vector2.ZERO
var _miantra_rest := &""
var _miantra_facing := &"down"


func quest_id() -> StringName:
	return MAIN_QUEST


func _ready() -> void:
	super()
	EventBus.quest_completed.connect(_on_completed)


## Vrai pendant la scène.
func is_playing() -> bool:
	return _playing


## L'acheteur (pendant la scène), sinon null.
func buyer() -> Villager:
	return _buyer


## Sa voiture (pendant la scène), sinon null.
func car() -> Vehicle:
	return _car


## Sa chaise, dépliée (pendant qu'il est assis), sinon null.
func chair() -> Decor:
	return _chair


func _on_completed(quest: QuestDefinition) -> void:
	if quest.id == MAIN_QUEST and not _playing:
		play()


## La scène entière. Elle attend que la conversation (ou l'écran) en cours soit finie.
func play() -> void:
	_playing = true
	await _pause(START_DELAY)
	while _is_busy():
		await _pause(0.1)
	if _player == null:
		_playing = false
		return
	_player.frozen = true
	notify(GameText.BUYER_ENGINE)
	_player.walk_to(hero_spot)
	await _player.arrived
	_player.look(car_stop - _player.global_position)

	# La voiture monte la piste et se gare.
	_car = _spawn_car()
	await _drive(car_stop, Vector2.UP).finished
	_car.drive(false)
	await _pause(BEAT)

	# Il descend, entre dans la cour, déplie sa chaise et s'assoit.
	_buyer = _spawn_buyer(car_stop + DOOR_OFFSET)
	await _walk(_buyer, [path_top, seat]).finished
	_unfold_chair()
	_player.look(seat - _player.global_position)
	await _pause(BEAT)

	# Il parle ; Miantra a vu la voiture, elle quitte son banc.
	_fetch_miantra()
	await _say(GameText.BUYER_TALK)
	if _miantra_walk != null and _miantra_walk.is_running():
		await _miantra_walk.finished
	if miantra != null:
		_turn(miantra, seat)
	await _say(GameText.BUYER_PAPERS)
	if dialogue != null:
		dialogue.close()

	# Il replie sa chaise, retourne à sa voiture et repart.
	_fold_chair()
	await _walk(_buyer, [path_top, car_stop + DOOR_OFFSET]).finished
	_buyer.queue_free()
	_buyer = null
	if miantra != null:
		_turn(miantra, car_stop)
	_player.look(car_stop - _player.global_position)
	await _pause(BEAT)
	_car.drive(true)
	await _drive(car_stop + TURN_OFFSET, Vector2.LEFT).finished
	var leaving := _drive(car_from, Vector2.DOWN)
	await _pause(BEAT * 2.0)

	# Miantra, la voiture partie.
	if miantra != null:
		_turn(_player, miantra.global_position)
		_turn(miantra, _player.global_position)
		await _say(GameText.BUYER_GONE_TALK)
	if dialogue != null:
		dialogue.close()
	_player.frozen = false
	_player.think(GameText.BUYER_THOUGHT)
	notify(GameText.BUYER_GONE)
	_send_miantra_back()
	if leaving.is_running():
		await leaving.finished
	_car.queue_free()
	_car = null
	if _miantra_walk != null and _miantra_walk.is_running():
		await _miantra_walk.finished
	_playing = false
	finished.emit()


## Vrai tant qu'il faut attendre : une conversation, le dialogue, un écran ouvert.
func _is_busy() -> bool:
	if talk != null and talk.is_talking():
		return true
	if dialogue != null and dialogue.is_open():
		return true
	return _player != null and (_player.frozen or _player.is_guided())


## Une attente liée à ce nœud : si la carte se ferme pendant la scène, elle ne reprend pas.
func _pause(seconds: float) -> void:
	var tween := create_tween()
	tween.tween_interval(seconds)
	await tween.finished


## Le héros écoute ces répliques (il reste figé : la scène continue après).
func _say(lines: Array[Dictionary]) -> void:
	if dialogue == null:
		return
	for line: Dictionary in lines:
		await dialogue.say_line(line)


func _stage() -> Node:
	return _player.get_parent()


func _spawn_car() -> Vehicle:
	var vehicle := Vehicle.new()
	vehicle.name = "BuyerCar"
	vehicle.model = CAR_MODEL
	vehicle.facing = &"up"
	vehicle.driving = true
	vehicle.position = car_from
	_stage().add_child(vehicle)
	return vehicle


## La voiture roule jusque-là, en regardant dans cette direction (elle ralentit à l'arrivée).
func _drive(to: Vector2, facing: Vector2) -> Tween:
	_car.head(facing)
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(_car, ^"position", to, _car.position.distance_to(to) / CAR_SPEED)
	return tween


## L'acheteur, un habitant de passage : il ne flâne pas, il ne parle que dans le dialogue.
func _spawn_buyer(at: Vector2) -> Villager:
	var visitor := VILLAGER_SCENE.instantiate() as Villager
	visitor.name = "Buyer"
	visitor.character = "buyer"
	visitor.display_name = GameText.person("buyer")
	visitor.relation = GameText.BUYER_RELATION
	visitor.greet_gesture = &""
	visitor.facing = &"left"
	visitor.position = at
	_stage().add_child(visitor)
	# Sans sa façon de flâner : la scène le mène (et il ne s'arrête pas pour saluer).
	visitor.get_node(^"Wander").queue_free()
	return visitor


## Le fait marcher par ces points, à un pas tranquille ; il s'arrête au dernier.
func _walk(body: Node2D, points: Array[Vector2]) -> Tween:
	var figure := Figure.of(body)
	var tween := create_tween()
	var from := body.global_position
	for point: Vector2 in points:
		if figure != null:
			tween.tween_callback(figure.act.bind(&"walk", Figure.facing_of(point - from)))
		tween.tween_property(body, ^"global_position", point, from.distance_to(point) / WALK_SPEED)
		from = point
	if figure != null:
		tween.tween_callback(figure.act.bind(&"idle"))
	return tween


## Il se tourne vers ce point (le héros, ou quelqu'un du village).
func _turn(body: Node2D, toward: Vector2) -> void:
	if body is Player:
		(body as Player).look(toward - body.global_position)
		return
	var figure := Figure.of(body)
	if figure != null:
		figure.act(&"idle", Figure.facing_of(toward - body.global_position))


## Il déplie sa chaise et s'y assoit, face au héros.
func _unfold_chair() -> void:
	_chair = DECOR_SCENE.instantiate() as Decor
	_chair.name = "FoldingChair"
	_chair.texture = CHAIR
	_chair.footprint = Vector2.ZERO
	_chair.position = seat + CHAIR_OFFSET
	_stage().add_child(_chair)
	Sfx.play(&"cloth")
	var figure := Figure.of(_buyer)
	if figure != null:
		figure.act(&"sit_chair", &"down")


## Il se lève et replie sa chaise.
func _fold_chair() -> void:
	if _chair != null:
		_chair.queue_free()
		_chair = null
	Sfx.play(&"cloth")
	var figure := Figure.of(_buyer)
	if figure != null:
		figure.act(&"idle", &"down")


## Miantra quitte son banc et vient se placer près de lui.
func _fetch_miantra() -> void:
	if miantra == null:
		return
	var wander := miantra.get_node(^"Wander") as Wanderer
	_miantra_home = miantra.global_position
	_miantra_rest = wander.rest_action
	var figure := Figure.of(miantra)
	if figure != null:
		_miantra_facing = figure.facing
	# Sur le chemin, elle ne se rassoit pas devant son ordinateur si le héros passe près d'elle.
	wander.rest_action = &"idle"
	wander.process_mode = Node.PROCESS_MODE_DISABLED
	_miantra_walk = _walk(miantra, [miantra_via, miantra_spot])


## La scène finie, Miantra retourne travailler sur son banc.
func _send_miantra_back() -> void:
	if miantra == null or _miantra_rest.is_empty():
		return
	_miantra_walk = _walk(miantra, [miantra_via, _miantra_home])
	_miantra_walk.tween_callback(_settle_miantra)


func _settle_miantra() -> void:
	var wander := miantra.get_node(^"Wander") as Wanderer
	miantra.global_position = _miantra_home
	wander.rest_action = _miantra_rest
	wander.process_mode = Node.PROCESS_MODE_INHERIT
	var figure := Figure.of(miantra)
	if figure != null:
		figure.act(_miantra_rest, _miantra_facing)
