class_name Wanderer
extends Node
## Fait vivre un habitant ou un animal : il flâne autour de sa place, s'arrête, fait ce qu'il
## a à faire (brouter, picorer, rester assis sur la natte...), repart. Quand le héros
## s'approche, il s'arrête, se tourne vers lui et le salue : on peut alors lui parler ou agir
## sur lui.
##
## Se place dans le personnage, qui dessine son corps avec un enfant « Figure » (animé, lots 1
## à 4) ou, à défaut, « Sprite » (un dessin fixe : il se retourne et sautille). De préférence,
## le personnage est une zone (Area2D) : c'est elle qui dit quand le héros est tout près.
## Il ne s'éloigne jamais de plus de « radius » de l'endroit où on l'a posé dans l'éditeur.
## Avec un rayon de 0, il reste sur place (un lémurien sur sa branche, une grand-mère sur sa
## natte) mais regarde autour de lui.
##
## Il a des pieds (feet) : un petit obstacle que le héros ne traverse pas. Il ne choisit un
## point que si le chemin jusque-là est libre (maisons, puits, arbres, autres habitants), et
## s'arrête si quelque chose se met en travers : il ne traverse plus rien.

enum State {
	PAUSED, ## Il s'est arrêté : il fait son activité (rest_action).
	WALKING, ## Il va vers un autre point, autour de sa place.
	WATCHING, ## Le héros est là : il le regarde.
}

## Rayon de promenade autour de sa place, en pixels (0 = il ne se déplace pas).
@export var radius := 50.0
## Vitesse de marche, en pixels par seconde.
@export var speed := 28.0
## Durée (min, max) d'une pause entre deux trajets, en secondes.
@export var pause := Vector2(1.5, 4.0)
## Ses pieds, en pixels à l'écran : un petit obstacle à sa base. (0, 0) : aucun (un lémurien
## sur sa branche).
@export var feet := Vector2.ZERO

@export_group("Figure animée")
## L'animation des trajets (« walk », « run » pour un enfant, « swim » pour un canard).
@export var walk_action := &"walk"
## L'animation des pauses : ce qu'il fait là (« idle », « graze », « peck », « sit_mat »...).
@export var rest_action := &"idle"
## Le geste quand le héros arrive (« wave », « peekaboo »...). Vide : il le regarde, c'est tout.
@export var greet_gesture := &""
## Durée de ce geste, en secondes.
@export var greet_duration := 1.4

@export_group("Dessin fixe")
## Le sens du dessin : vrai s'il regarde vers la droite (ou de face). Sert à le retourner
## dans le bon sens quand il change de direction.
@export var drawn_facing_right := true
## Durée d'un pas, en secondes : le dessin monte d'un cran un pas sur deux, comme le héros.
@export var step_duration := 0.22
## Hauteur d'un pas, en pixels du dessin : 1 pour marcher, 2 pour sautiller.
@export var step_height := 1

## Le calque des pieds des habitants et des animaux (calque 2, « habitants ») : le héros s'y
## heurte, mais les zones qui guettent le héros (calque 1) ne les voient pas.
const FEET_LAYER := 2
## Ce qui gêne une promenade : le décor, les murs et le héros (calque 1), les autres habitants
## (calque 2).
const BLOCKING_MASK := 1 | 2
## Combien de points essayer pour trouver un chemin libre, avant de rester sur place.
const TARGET_TRIES := 6

## La place de départ, autour de laquelle il flâne.
var home: Vector2
var state := State.PAUSED

var _target: Vector2
var _pause_left := 0.0
var _walk_time := 0.0
var _player_near: Node2D
var _rng := RandomNumberGenerator.new()
var _hop_tween: Tween
## Ses pieds (un corps qui suit le personnage), et la question posée au moteur physique pour
## savoir si un pas est libre.
var _feet_body: AnimatableBody2D
var _feet_query: PhysicsShapeQueryParameters2D

@onready var _body: Node2D = get_parent()
## Le corps animé (une Figure), ou null s'il n'est qu'un dessin fixe. (Les frères passent
## leur _ready avant celui-ci : la Figure connaît déjà son modèle.)
@onready var _figure: Figure = Figure.of(get_parent())
## Le dessin fixe, ou null s'il est animé.
@onready var _sprite: Sprite2D = null if _figure != null else get_parent().get_node(^"Sprite") as Sprite2D


func _ready() -> void:
	home = _body.position
	_target = home
	# Une graine par personnage : ils ne bougent pas tous en même temps, et une partie se
	# rejoue à l'identique.
	_rng.seed = hash(String(get_path()))
	_start_pause(_rng.randf_range(0.0, pause.y))
	if feet != Vector2.ZERO:
		_make_feet()
	var area := _body as Area2D
	if area != null:
		area.body_entered.connect(_on_body_entered)
		area.body_exited.connect(_on_body_exited)


## Vrai pendant qu'il marche.
func is_walking() -> bool:
	return state == State.WALKING


func _physics_process(delta: float) -> void:
	match state:
		State.WATCHING:
			# Il suit le héros des yeux.
			_face(_player_near.global_position - _body.global_position)
		State.PAUSED:
			_pause_left -= delta
			if _pause_left <= 0.0:
				_end_pause()
		State.WALKING:
			_walk(delta)


## Le corps de ses pieds : posé à sa base, il le suit partout.
func _make_feet() -> void:
	var shape := RectangleShape2D.new()
	shape.size = feet
	_feet_body = AnimatableBody2D.new()
	_feet_body.name = "Feet"
	_feet_body.collision_layer = FEET_LAYER
	_feet_body.collision_mask = 0
	var collision := CollisionShape2D.new()
	collision.shape = shape
	collision.position = Vector2(0.0, -feet.y / 2.0)
	_feet_body.add_child(collision)
	# Différé : son parent finit à peine de préparer ses enfants.
	_body.add_child.call_deferred(_feet_body)
	_feet_query = PhysicsShapeQueryParameters2D.new()
	_feet_query.shape = shape
	_feet_query.collision_mask = BLOCKING_MASK
	_feet_query.exclude = [_feet_body.get_rid()]


## Vrai si ce pas le ferait entrer dans un obstacle (le décor, le héros, un autre habitant).
## Ce qu'il touche déjà ne compte pas : posé contre un mur, il peut toujours s'en écarter.
func _blocked(motion: Vector2) -> bool:
	if _feet_query == null or not _body.is_inside_tree():
		return false
	var touching := _obstacles_at(_body.global_position)
	for obstacle: RID in _obstacles_at(_body.global_position + motion):
		if not touching.has(obstacle):
			return true
	return false


## Vrai si le chemin tout droit jusqu'à ce point est libre.
func _path_free(target: Vector2) -> bool:
	if _feet_query == null or not _body.is_inside_tree():
		return true
	var start := _body.global_position
	var motion := target - _body.position
	# Déjà contre un obstacle : c'est le pas à pas (_blocked) qui décidera.
	if not _obstacles_at(start).is_empty():
		return true
	_feet_query.transform = Transform2D(0.0, start + Vector2(0.0, -feet.y / 2.0))
	_feet_query.motion = motion
	var free_part := _space().cast_motion(_feet_query)
	_feet_query.motion = Vector2.ZERO
	return free_part.is_empty() or free_part[0] >= 1.0


## Les obstacles que toucheraient ses pieds posés là (en coordonnées du monde).
func _obstacles_at(at: Vector2) -> Array[RID]:
	_feet_query.transform = Transform2D(0.0, at + Vector2(0.0, -feet.y / 2.0))
	var obstacles: Array[RID] = []
	for hit: Dictionary in _space().intersect_shape(_feet_query, 8):
		obstacles.append(hit["rid"])
	return obstacles


func _space() -> PhysicsDirectSpaceState2D:
	return (_body as Node2D).get_world_2d().direct_space_state


func _walk(delta: float) -> void:
	var to_target := _target - _body.position
	var step := speed * delta
	if to_target.length() <= step:
		_body.position = _target
		_start_pause()
		return
	var motion := to_target.normalized() * step
	if _blocked(motion):
		# Quelque chose s'est mis en travers (le héros, un autre habitant) : il attend, puis
		# choisira un autre chemin.
		_start_pause()
		return
	_body.position += motion
	if _figure != null:
		_figure.act(walk_action, Figure.facing_of(to_target))
		return
	_face(to_target)
	_walk_time += delta
	var lifted := int(_walk_time / step_duration) % 2 == 1
	_sprite.position.y = -step_height * PixelArt.SCALE if lifted else 0.0


func _start_pause(duration: float = _rng.randf_range(pause.x, pause.y)) -> void:
	state = State.PAUSED
	_pause_left = duration
	_stand()


## Fin de la pause : il repart vers un autre point, ou, s'il ne se déplace pas, regarde de
## l'autre côté (et un dessin fixe sautille).
func _end_pause() -> void:
	if radius <= 0.0:
		_look_around()
		_start_pause()
		return
	# Un point au hasard dans le disque (la racine carrée répartit les points uniformément,
	# au lieu de les tasser vers le centre), jusqu'à en trouver un où mène un chemin libre.
	for attempt: int in TARGET_TRIES:
		var angle := _rng.randf() * TAU
		var distance := sqrt(_rng.randf()) * radius
		var target := home + Vector2.from_angle(angle) * distance
		if _path_free(target):
			_target = target
			state = State.WALKING
			return
	# Tout est bouché autour de lui : il reste là, et regarde ailleurs.
	_look_around()
	_start_pause()


## Sur place : il tourne la tête de l'autre côté.
func _look_around() -> void:
	if _figure == null:
		_sprite.flip_h = not _sprite.flip_h
		_hop()
		return
	# Assis ou occupé, on se tourne un peu à gauche ou à droite ; jamais de dos au monde.
	var sides: Array[StringName] = [&"down", &"left", &"right"]
	sides.erase(_figure.facing)
	_figure.turn(sides[_rng.randi_range(0, sides.size() - 1)])


func _stand() -> void:
	if _figure != null:
		_figure.act(rest_action)
		return
	_walk_time = 0.0
	if _hop_tween == null or not _hop_tween.is_running():
		_sprite.position.y = 0.0


## Un petit saut sur place.
func _hop() -> void:
	if _hop_tween != null:
		_hop_tween.kill()
	_hop_tween = create_tween()
	_hop_tween.tween_property(_sprite, "position:y", -step_height * PixelArt.SCALE, 0.08)
	_hop_tween.tween_property(_sprite, "position:y", 0.0, 0.1)


## Se tourne vers une direction (le sens du mouvement ou du regard).
func _face(direction: Vector2) -> void:
	if direction.length() < 1.0:
		return
	if _figure != null:
		_figure.turn(Figure.facing_of(direction))
	elif absf(direction.x) >= 1.0:
		# Un dessin fixe ne regarde qu'à gauche ou à droite : seul le sens horizontal compte.
		_sprite.flip_h = (direction.x < 0.0) == drawn_facing_right


func _on_body_entered(body: Node2D) -> void:
	if not body is Player:
		return
	_player_near = body
	state = State.WATCHING
	_stand()
	_face(body.global_position - _body.global_position)
	if _figure != null and not greet_gesture.is_empty():
		_figure.gesture(greet_gesture, greet_duration)


func _on_body_exited(body: Node2D) -> void:
	if body != _player_near:
		return
	_player_near = null
	_start_pause()
