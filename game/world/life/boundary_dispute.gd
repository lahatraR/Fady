class_name BoundaryDispute
extends VillageQuest
## « La limite de la rizière » (lot 9) : Ingahy Bezaka et sa voisine, Ramatoa Hanta, ne se
## parlent plus. La pierre qui sépare leurs rizières a bougé, et chacun accuse l'autre.
##
## Au pied de la pierre, la terre est retournée, et dans la boue il y a des traces de chaussures
## de ville. Ramatoa Hanta a vu une lampe, la nuit. La nuit, l'homme de main revient près de la
## pierre : on se bat. Ligoté, il avoue qu'on le paie pour fâcher les voisins (pour qu'ils
## vendent). Ramatoa Hanta rejoint alors Ingahy Bezaka : ils se réconcilient.
##
## L'homme de main ne vient que la nuit, à l'étape du guet. Le jour, la pierre propose de
## guetter jusqu'à la nuit (un fondu, et la nuit tombe). À l'aube, s'il n'a pas encore vu le
## héros, il repart.

const QUEST := &"village_boundary"
const HENCHMAN_SCENE := preload("res://actors/raiders/henchman.tscn")
## L'étape du guet (la nuit, près de la pierre).
const WATCH_STEP := 2
## Où se tient Ramatoa Hanta une fois réconciliée, par rapport à Ingahy Bezaka.
const TOGETHER_OFFSET := Vector2(40.0, 4.0)
## Sa vitesse quand elle le rejoint, en pixels par seconde.
const WALK_SPEED := 50.0
## La durée du fondu au noir quand le héros guette jusqu'à la nuit.
const WATCH_FADE := 1.0

@export var bezaka: Villager
@export var hanta: Villager
## La pierre de limite (« Examiner la pierre », et « Guetter jusqu'à la nuit » au bon moment).
@export var stone: WorldObject
## Les traces de chaussures de ville, au pied de la pierre (le décor au sol).
@export var prints: Node2D
## Où l'homme de main apparaît, la nuit.
@export var henchman_spot: Marker2D

var _henchman: Raider
var _watch: ActOption
var _stone_options: Array[ActOption] = []
var _walk: Tween


func quest_id() -> StringName:
	return QUEST


func _ready() -> void:
	super()
	_stone_options = stone.options.duplicate()
	_watch = ActOption.new()
	_watch.label = GameText.WATCH_LABEL
	_watch.emits_act = false
	_watch.message = GameText.WATCH_TILL_NIGHT
	stone.performed.connect(_on_stone_performed)


func _start() -> void:
	if clock != null and not clock.phase_changed.is_connected(_on_phase_changed):
		clock.phase_changed.connect(_on_phase_changed)
	super()


func place() -> void:
	var now := stage()
	prints.visible = not is_done()
	_offer_watch()
	if now == WATCH_STEP and _is_night():
		_call_henchman()
	if now > WATCH_STEP:
		_join_bezaka(not _arriving)
	if is_done():
		take_away(_henchman)
		_henchman = null


func _is_night() -> bool:
	return clock != null and clock.is_night


## Le jour, à l'étape du guet, la pierre propose d'attendre la nuit.
func _offer_watch() -> void:
	var options: Array[ActOption] = _stone_options.duplicate()
	if stage() == WATCH_STEP and not _is_night():
		options.append(_watch)
	stone.options = options


## L'homme de main arrive près de la pierre (s'il n'y est pas déjà).
func _call_henchman() -> void:
	if _henchman != null and is_instance_valid(_henchman):
		return
	_henchman = spawn_foe(HENCHMAN_SCENE, henchman_spot.global_position, bezaka.get_parent())


func _on_phase_changed(is_night: bool) -> void:
	_offer_watch()
	if stage() != WATCH_STEP:
		return
	if is_night:
		_call_henchman()
	elif _henchman != null and is_instance_valid(_henchman) and _henchman.state == Raider.State.ROAM:
		# L'aube : il n'a pas vu le héros, il repart avant qu'on le voie.
		_henchman.queue_free()
		_henchman = null


## Guetter jusqu'à la nuit : un fondu au noir, la nuit tombe, et l'on rouvre les yeux.
func _on_stone_performed(option: ActOption) -> void:
	if option != _watch or clock == null:
		return
	if _player != null:
		_player.frozen = true
	if effects != null:
		await effects.fade_to(Color.BLACK, WATCH_FADE).finished
	clock.skip_to_night()
	if effects != null:
		effects.fade_from(Color.BLACK, WATCH_FADE)
	if _player != null:
		_player.frozen = false
	notify(GameText.WATCH_NIGHT_FALLS)


## La vérité sue, Ramatoa Hanta rejoint Ingahy Bezaka (elle parle avec lui à la dernière
## étape) ; ils restent ensemble ensuite.
func _join_bezaka(walking: bool) -> void:
	var spot := bezaka.global_position + TOGETHER_OFFSET
	if hanta.global_position.distance_to(spot) < 4.0 or (_walk != null and _walk.is_running()):
		return
	if not walking:
		_settle_hanta(spot)
		return
	var wander := hanta.get_node(^"Wander") as Wanderer
	var figure := Figure.of(hanta)
	wander.process_mode = Node.PROCESS_MODE_DISABLED
	if figure != null:
		figure.act(&"walk", Figure.facing_of(spot - hanta.global_position))
	if _walk != null:
		_walk.kill()
	_walk = create_tween()
	_walk.tween_property(hanta, ^"global_position", spot, hanta.global_position.distance_to(spot) / WALK_SPEED)
	_walk.tween_callback(_settle_hanta.bind(spot))


func _settle_hanta(spot: Vector2) -> void:
	hanta.global_position = spot
	var wander := hanta.get_node(^"Wander") as Wanderer
	wander.home = hanta.position
	wander.process_mode = Node.PROCESS_MODE_INHERIT
	var figure := Figure.of(hanta)
	if figure != null:
		figure.act(&"idle", &"left")
