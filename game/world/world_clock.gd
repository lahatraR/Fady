class_name WorldClock
extends Node
## L'horloge du monde : alterne le jour et la nuit, et assombrit l'écran la nuit.

## Le jour vient de laisser place à la nuit, ou l'inverse.
signal phase_changed(is_night: bool)

const DAY_COLOR := Color(1.0, 1.0, 1.0)
const NIGHT_COLOR := Color(0.35, 0.4, 0.65)
## Durée du fondu entre le jour et la nuit, en secondes.
const FADE_DURATION := 2.0

## Durées en secondes. Réglables dans l'Inspecteur.
@export var day_duration := 40.0
@export var night_duration := 25.0
## Le nœud qui teinte tout le monde (CanvasModulate) : blanc le jour, bleu sombre la nuit.
@export var tint: CanvasModulate

var is_night := false
var _timer := Timer.new()


func _ready() -> void:
	# Un Timer est un nœud : il faut l'ajouter à l'arbre pour qu'il compte le temps.
	_timer.one_shot = true
	_timer.timeout.connect(_on_timer_timeout)
	add_child(_timer)
	_start_phase()


func _on_timer_timeout() -> void:
	is_night = not is_night
	_start_phase()
	phase_changed.emit(is_night)


func _start_phase() -> void:
	_timer.start(night_duration if is_night else day_duration)
	if tint != null:
		# Un Tween fait varier une propriété progressivement : ici, la couleur de la teinte.
		create_tween().tween_property(tint, "color", NIGHT_COLOR if is_night else DAY_COLOR, FADE_DURATION)
