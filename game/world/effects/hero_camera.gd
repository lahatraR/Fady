class_name HeroCamera
extends Camera2D
## La caméra qui suit le héros : elle le suit en douceur et regarde un peu devant lui, dans le
## sens de sa marche, pour qu'on voie où l'on va. À l'arrêt, elle revient lentement sur lui.
##
## Le tremblement de l'écran (ScreenEffects) passe par « offset » ; l'avance passe par
## « position » : les deux s'ajoutent sans se gêner.

## De combien de pixels la caméra regarde devant le héros quand il marche.
const LEAD := 34.0
## La vitesse à laquelle l'avance suit la marche, et celle du retour sur le héros à l'arrêt
## (plus petit = plus lent). Le retour est plus lent : la caméra se pose, elle ne sursaute pas.
const LEAD_FOLLOW := 2.2
const LEAD_RETURN := 1.1
## Au-delà de ce saut d'un coup (en pixels), le héros a été déplacé (entrée dans un lieu,
## chargement) : la caméra le rejoint aussitôt, sans traverser la carte.
const JUMP := 160.0

var _last_target := Vector2.ZERO
var _has_last := false


func _ready() -> void:
	position_smoothing_enabled = true
	position_smoothing_speed = 4.5


func _physics_process(delta: float) -> void:
	var target := get_parent() as Node2D
	if target == null:
		return
	if _has_last and target.global_position.distance_to(_last_target) > JUMP:
		snap()
	_last_target = target.global_position
	_has_last = true
	var body := target as CharacterBody2D
	var moving := body != null and body.velocity.length() > 30.0
	var wanted := body.velocity.normalized() * LEAD if moving else Vector2.ZERO
	var follow := LEAD_FOLLOW if moving else LEAD_RETURN
	position = position.lerp(wanted, 1.0 - exp(-follow * delta))


## Rejoint le héros d'un coup (sans glisser ni regarder devant).
func snap() -> void:
	position = Vector2.ZERO
	reset_smoothing()
