class_name Wanderer
extends Node
## Fait vivre un habitant ou un animal : il flâne autour de sa place, s'arrête, regarde
## autour de lui, repart. Quand le héros s'approche, il s'arrête et se tourne vers lui :
## on peut alors lui parler ou agir sur lui.
##
## Se place dans le personnage : un nœud qui a un enfant « Sprite » et, de préférence, une
## zone de portée (un Interactable). Il ne s'éloigne jamais de plus de « radius » de
## l'endroit où on l'a posé dans l'éditeur. Avec un rayon de 0, il reste sur place (un
## lémurien sur sa branche) mais regarde autour de lui et sautille de temps en temps.

## Rayon de promenade autour de sa place, en pixels (0 = il ne se déplace pas).
@export var radius := 50.0
## Vitesse de marche, en pixels par seconde.
@export var speed := 28.0
## Durée (min, max) d'une pause entre deux trajets, en secondes.
@export var pause := Vector2(1.5, 4.0)
## Le sens du dessin : vrai s'il regarde vers la droite (ou de face). Sert à le retourner
## dans le bon sens quand il change de direction.
@export var drawn_facing_right := true
## Durée d'un pas, en secondes : le dessin monte d'un cran un pas sur deux, comme le héros.
@export var step_duration := 0.22
## Hauteur d'un pas, en pixels du dessin : 1 pour marcher, 2 pour sautiller.
@export var step_height := 1

## La place de départ, autour de laquelle il flâne.
var home: Vector2

var _target: Vector2
var _pause_left := 0.0
var _walk_time := 0.0
var _player_near: Node2D
var _rng := RandomNumberGenerator.new()
var _hop_tween: Tween

@onready var _body: Node2D = get_parent()
@onready var _sprite: Sprite2D = get_parent().get_node(^"Sprite")


func _ready() -> void:
	home = _body.position
	_target = home
	# Une graine par personnage : ils ne bougent pas tous en même temps, et une partie se
	# rejoue à l'identique.
	_rng.seed = hash(String(get_path()))
	_pause_left = _rng.randf_range(0.0, pause.y)
	var area := _body as Area2D
	if area != null:
		area.body_entered.connect(_on_body_entered)
		area.body_exited.connect(_on_body_exited)


## Vrai pendant qu'il marche.
func is_walking() -> bool:
	return _pause_left <= 0.0 and _player_near == null and _body.position != _target


func _physics_process(delta: float) -> void:
	if _player_near != null:
		# Le héros est là : il s'arrête et le regarde.
		_face(_player_near.global_position.x - _body.global_position.x)
		_stand()
		return
	if _pause_left > 0.0:
		_pause_left -= delta
		if _pause_left <= 0.0:
			_end_pause()
		return
	var to_target := _target - _body.position
	var step := speed * delta
	if to_target.length() <= step:
		_body.position = _target
		_start_pause()
		return
	_body.position += to_target.normalized() * step
	_face(to_target.x)
	_walk_time += delta
	var lifted := int(_walk_time / step_duration) % 2 == 1
	_sprite.position.y = -step_height * PixelArt.SCALE if lifted else 0.0


func _start_pause() -> void:
	_pause_left = _rng.randf_range(pause.x, pause.y)
	_stand()


## Fin de la pause : il repart vers un autre point, ou, s'il ne se déplace pas, regarde de
## l'autre côté et sautille.
func _end_pause() -> void:
	if radius <= 0.0:
		_sprite.flip_h = not _sprite.flip_h
		_hop()
		_start_pause()
		return
	# Un point au hasard dans le disque (la racine carrée répartit les points uniformément,
	# au lieu de les tasser vers le centre).
	var angle := _rng.randf() * TAU
	var distance := sqrt(_rng.randf()) * radius
	_target = home + Vector2.from_angle(angle) * distance


func _stand() -> void:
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


## Tourne le dessin vers la gauche ou la droite (dx : le sens du mouvement ou du regard).
func _face(dx: float) -> void:
	if absf(dx) < 1.0:
		return
	_sprite.flip_h = (dx < 0.0) == drawn_facing_right


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player_near = body


func _on_body_exited(body: Node2D) -> void:
	if body == _player_near:
		_player_near = null
