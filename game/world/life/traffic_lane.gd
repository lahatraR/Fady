class_name TrafficLane
extends Path2D
## Une voie de circulation : des véhicules y naissent au premier point, la parcourent et
## disparaissent au dernier. On dessine la voie dans l'éditeur (c'est un Path2D).
##
## Les véhicules gardent leurs distances, et s'arrêtent devant le héros au lieu de lui passer
## dessus : il peut traverser la rue (prudemment) sans que la ville se fige pour autant.
##
## Mettre y_sort_enabled sur la voie (c'est fait au démarrage) : ses véhicules se trient alors
## avec les passants du monde.

## Les véhicules possibles (vehicles/vehicles.json), tirés au hasard.
@export var models: Array[String] = ["taxi"]
## Écart (min, max) entre deux départs, en secondes.
@export var interval := Vector2(2.5, 6.0)
## Vitesse (min, max) en pixels par seconde.
@export var speed := Vector2(90.0, 140.0)
## Distance gardée avec le véhicule de devant (et avec le héros), en pixels.
@export var gap := 120.0
## Largeur de la voie : le héros qui s'y tient arrête les véhicules.
@export var width := 44.0
## Vrai : la voie est déjà pleine au démarrage (on arrive dans une rue qui vit déjà).
@export var prefill := true
## Une graine pour que la rue soit la même à chaque partie (0 : au hasard).
@export var random_seed := 0

var _rng := RandomNumberGenerator.new()
var _next_departure := 0.0
## Les véhicules en route, du plus avancé au dernier parti.
var _vehicles: Array[Vehicle] = []
var _progress: Dictionary[Vehicle, float] = {}
var _speeds: Dictionary[Vehicle, float] = {}


func _ready() -> void:
	y_sort_enabled = true
	if random_seed != 0:
		_rng.seed = random_seed
	else:
		_rng.randomize()
	if prefill and curve != null:
		var length := curve.get_baked_length()
		var at := length - _rng.randf_range(gap, gap * 2.0)
		while at > 0.0:
			_launch(at)
			at -= _rng.randf_range(gap * 1.6, gap * 3.5)
	_next_departure = _rng.randf_range(0.0, interval.y)


## Les véhicules en route (pour les tests).
func vehicles() -> Array[Vehicle]:
	return _vehicles


func _process(delta: float) -> void:
	if curve == null:
		return
	_next_departure -= delta
	if _next_departure <= 0.0 and _start_is_free():
		_launch(0.0)
		_next_departure = _rng.randf_range(interval.x, interval.y)
	var length := curve.get_baked_length()
	var ahead_progress := INF
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	for vehicle: Vehicle in _vehicles.duplicate():
		var progress: float = _progress[vehicle]
		var target := progress + _speeds[vehicle] * delta
		# On ne rattrape pas celui de devant, et on ne roule pas sur le héros.
		target = minf(target, ahead_progress - gap)
		if player != null and _blocks(player, progress):
			target = progress
		var moving := target > progress + 0.01
		vehicle.drive(moving)
		if moving:
			var from := curve.sample_baked(progress)
			var to := curve.sample_baked(target)
			vehicle.head(to - from)
			vehicle.position = to
			_progress[vehicle] = target
		ahead_progress = _progress[vehicle]
		if _progress[vehicle] >= length - 1.0:
			_remove(vehicle)


func _launch(at: float) -> void:
	var vehicle := Vehicle.new()
	vehicle.model = models[_rng.randi_range(0, models.size() - 1)]
	var position_on_lane := curve.sample_baked(at)
	vehicle.position = position_on_lane
	add_child(vehicle)
	vehicle.head(curve.sample_baked(at + 4.0) - position_on_lane)
	vehicle.frame = _rng.randi_range(0, 3)
	# Le dernier parti est au bout de la liste : la liste va du plus avancé au dernier.
	var index := 0
	while index < _vehicles.size() and _progress[_vehicles[index]] > at:
		index += 1
	_vehicles.insert(index, vehicle)
	_progress[vehicle] = at
	_speeds[vehicle] = _rng.randf_range(speed.x, speed.y)


func _remove(vehicle: Vehicle) -> void:
	_vehicles.erase(vehicle)
	_progress.erase(vehicle)
	_speeds.erase(vehicle)
	vehicle.queue_free()


func _start_is_free() -> bool:
	return _vehicles.is_empty() or _progress[_vehicles[-1]] > gap


## Vrai si le héros se tient sur la voie, juste devant ce véhicule.
func _blocks(player: Node2D, progress: float) -> bool:
	var local := to_local(player.global_position)
	var player_progress := curve.get_closest_offset(local)
	var ahead := player_progress - progress
	if ahead < 0.0 or ahead > gap:
		return false
	return local.distance_to(curve.sample_baked(player_progress)) < width
