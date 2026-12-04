class_name Crowd
extends Node2D
## Une foule : des passants posés par groupes (CrowdGroup) et d'autres qui traversent
## (CrowdFlow). Ils viennent du lot 4 : des pièces (corps, haut, bas, coiffure...) déjà
## assemblées et recolorées en une planche par personne, dans characters/crowd/.
##
## Les passants ne parlent pas et ne bloquent pas le héros : ils sont là pour que la ville
## ait l'air pleine. Les gens qui comptent pour l'histoire sont des Villager, posés à la main.
##
## Tout se règle dans l'Inspecteur, sur ce nœud : ajouter un groupe, déplacer son rectangle,
## changer son nombre de passants.

const INDEX_PATH := "res://characters/crowd/crowd.json"
## Le dossier des passants, devant leur nom (« crowd/city_03 »).
const KEY_PREFIX := "crowd/"

static var _index: Dictionary = {}

@export var groups: Array[CrowdGroup] = []
@export var flows: Array[CrowdFlow] = []
## Une graine : la même foule à chaque partie (0 : au hasard).
@export var random_seed := 1

var _rng := RandomNumberGenerator.new()
## Les passants en chemin : leur nœud, le point d'arrivée, la vitesse.
var _walkers: Array[Walker] = []
var _next_departures: Array[float] = []


func _ready() -> void:
	y_sort_enabled = true
	if random_seed != 0:
		_rng.seed = random_seed
	else:
		_rng.randomize()
	for group: CrowdGroup in groups:
		_place_group(group)
	for flow: CrowdFlow in flows:
		_next_departures.append(_rng.randf_range(0.0, flow.interval.y))
		if flow.prefill:
			var along := _rng.randf_range(0.1, 0.4)
			while along < 0.95:
				_send(flow, along)
				along += _rng.randf_range(0.25, 0.5)


## Les passants posés et en chemin (pour les tests).
func people() -> Array[Node2D]:
	var found: Array[Node2D] = []
	for child: Node in get_children():
		if child is Node2D:
			found.append(child)
	return found


func _process(delta: float) -> void:
	for index: int in flows.size():
		_next_departures[index] -= delta
		if _next_departures[index] <= 0.0:
			_send(flows[index], 0.0)
			_next_departures[index] = _rng.randf_range(flows[index].interval.x, flows[index].interval.y)
	for walker: Walker in _walkers.duplicate():
		var to_target := walker.target - walker.body.position
		var step := walker.speed * delta
		if to_target.length() <= step:
			_walkers.erase(walker)
			walker.body.queue_free()
			continue
		walker.body.position += to_target.normalized() * step


## Un passant de ce style, au hasard : sa clé pour Figure (« crowd/city_03 »).
func pick(style: StringName) -> String:
	if _index.is_empty():
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(INDEX_PATH))
		if parsed is Dictionary:
			_index = parsed
		else:
			push_error("Foule illisible : %s" % INDEX_PATH)
			return ""
	var keys: Array = _index.get(String(style), [])
	if keys.is_empty():
		push_error("Style de passant inconnu : « %s »" % style)
		return ""
	return KEY_PREFIX + str(keys[_rng.randi_range(0, keys.size() - 1)])


## Ajoute un passant : où il est, ce qu'il fait, vers où il regarde.
func add_person(key: String, at: Vector2, action: StringName, facing: StringName, radius: float = 0.0) -> Node2D:
	var body := Node2D.new()
	body.name = "Passerby"
	body.position = at
	var figure := Figure.new()
	figure.name = "Figure"
	figure.character = key
	figure.facing = facing
	body.add_child(figure)
	add_child(body)
	figure.act(action if figure.can(action) else &"idle", facing)
	# Ils ne bougent pas tous en même temps : une image et un rythme un peu différents.
	var frame_count := figure.sprite_frames.get_frame_count(figure.animation) if figure.has_model() else 1
	figure.frame = _rng.randi_range(0, maxi(frame_count - 1, 0))
	figure.speed_scale = _rng.randf_range(0.85, 1.15)
	if radius > 0.0:
		var wander := Wanderer.new()
		wander.radius = radius
		wander.speed = _rng.randf_range(18.0, 30.0)
		wander.rest_action = figure.action
		body.add_child(wander)
	return body


func _place_group(group: CrowdGroup) -> void:
	var placed: Array[Vector2] = []
	var tries := 0
	while placed.size() < group.count and tries < group.count * 60:
		tries += 1
		var at := Vector2(
			_rng.randf_range(group.area.position.x, group.area.end.x),
			_rng.randf_range(group.area.position.y, group.area.end.y),
		).round()
		if _too_close(at, placed, group.spacing):
			continue
		placed.append(at)
		var key := pick(_pick_from(group.styles))
		if key.is_empty():
			return
		add_person(key, at, _pick_from(group.actions), _pick_from(group.facings), group.radius)


func _send(flow: CrowdFlow, along: float) -> void:
	var key := pick(_pick_from(flow.styles))
	if key.is_empty():
		return
	var path := flow.to - flow.from
	var side := path.orthogonal().normalized() * _rng.randf_range(-flow.spread, flow.spread)
	var start := flow.from + path * along + side
	var walker := Walker.new()
	walker.body = add_person(key, start.round(), flow.action, Figure.facing_of(path))
	walker.target = flow.to + side
	walker.speed = _rng.randf_range(flow.speed.x, flow.speed.y)
	_walkers.append(walker)


func _pick_from(choices: Array[StringName]) -> StringName:
	return choices[_rng.randi_range(0, choices.size() - 1)] if not choices.is_empty() else &"idle"


static func _too_close(at: Vector2, placed: Array[Vector2], spacing: Vector2) -> bool:
	for other: Vector2 in placed:
		if absf(at.x - other.x) < spacing.x and absf(at.y - other.y) < spacing.y:
			return true
	return false


## Un passant en chemin.
class Walker:
	var body: Node2D
	var target := Vector2.ZERO
	var speed := 50.0
