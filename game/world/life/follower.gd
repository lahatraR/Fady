class_name Follower
extends Node
## Accompagne le héros : se place à quelques pas de lui et le suit quand il s'éloigne
## (Nenitoa Lalao et Toky, dans les rues de Tana). Arrêté, il le regarde.
##
## Se place dans le personnage, à côté de son corps animé (« Figure »).

## Où se tenir par rapport au héros, en pixels (derrière lui et un peu sur le côté).
@export var offset := Vector2(-56.0, -12.0)
## À partir de quelle distance de sa place il se remet en marche.
@export var slack := 28.0
## Vitesse de marche. Un peu moins vite que le héros : il le suit, il ne le double pas.
@export var speed := 190.0
## Vrai : il suit. Faux : il reste où il est (on peut l'arrêter le temps d'une scène).
@export var active := true
## Ce qu'il fait arrêté, et en marchant (un zébu : « graze » et « walk »).
@export var rest_action := &"idle"
@export var walk_action := &"walk"

## Celui qu'il suit (par défaut, le héros).
var leader: Node2D

@onready var _body: Node2D = get_parent()
@onready var _figure: Figure = Figure.of(get_parent())


func _physics_process(delta: float) -> void:
	if leader == null:
		leader = get_tree().get_first_node_in_group(Player.GROUP) as Node2D
	if leader == null or not active or _figure == null:
		return
	if _figure.is_performing():
		return
	var spot := leader.global_position + offset
	var to_spot := spot - _body.global_position
	if to_spot.length() <= slack:
		_figure.act(rest_action, Figure.facing_of(leader.global_position - _body.global_position))
		return
	var step := minf(speed * delta, to_spot.length())
	_body.global_position += to_spot.normalized() * step
	_figure.act(walk_action, Figure.facing_of(to_spot))
