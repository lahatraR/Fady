class_name WorldClock
extends Node
## L'horloge du monde : alterne le jour et la nuit, compte les jours, et assombrit l'écran
## la nuit. Certains jours du calendrier sont des jours fady.
##
## Les jours ne sont pas un compte à rebours : le chapitre dure le temps qu'il faut. Ils font
## vivre le monde (la nuit, certains gestes deviennent fady) et rythment le jugement (l'Arbre
## des razana n'écoute qu'une parole par jour).

## Le jour vient de laisser place à la nuit, ou l'inverse.
signal phase_changed(is_night: bool)

const DAY_COLOR := Color(1.0, 1.0, 1.0)
const NIGHT_COLOR := Color(0.35, 0.4, 0.65)
## Durée du fondu entre le jour et la nuit, en secondes.
const FADE_DURATION := 2.0

## Durées en secondes. Réglables dans l'Inspecteur. Un jour et sa nuit : 3 minutes.
@export var day_duration := 120.0
@export var night_duration := 60.0
## Un jour sur combien est un jour fady (3 = le 3e, le 6e, le 9e jour...).
@export var sacred_day_period := 3
## Le nœud qui teinte tout le monde (CanvasModulate) : blanc le jour, bleu sombre la nuit.
@export var tint: CanvasModulate

var is_night := false
## Numéro du jour en cours. Il augmente à chaque lever du soleil.
var day := 1
## Vrai pendant tout un jour fady, nuit comprise. Une propriété calculée : on la lit comme
## une variable, mais sa valeur vient de « get ».
var is_sacred_day: bool:
	get:
		return sacred_day_period > 0 and day % sacred_day_period == 0

var _timer := Timer.new()
## Le fondu de la teinte en cours, s'il y en a un.
var _fade: Tween


func _ready() -> void:
	# Un Timer est un nœud : il faut l'ajouter à l'arbre pour qu'il compte le temps.
	_timer.one_shot = true
	_timer.timeout.connect(_on_timer_timeout)
	add_child(_timer)
	_start_phase()


## Suspend le temps (paused vrai), ou le laisse reprendre là où il s'était arrêté. Devant
## le verdict des razana, la nuit ne tombe pas.
func set_paused(paused: bool) -> void:
	_timer.paused = paused


## Vrai quand le temps est suspendu.
func is_paused() -> bool:
	return _timer.paused


## Le chapitre reprend là où le joueur l'avait laissé : ce jour-là, de jour ou de nuit. La
## phase recommence à son début, et la teinte est posée d'un coup (pas de fondu à l'arrivée).
## Pas de phase_changed : rien n'a changé pour le joueur.
func set_time(p_day: int, p_is_night: bool) -> void:
	day = maxi(p_day, 1)
	is_night = p_is_night
	_timer.start(night_duration if is_night else day_duration)
	if _fade != null:
		_fade.kill()
	if tint != null:
		tint.color = NIGHT_COLOR if is_night else DAY_COLOR


## Le héros a dormi (évanoui, veillé par Bebe Soa) : le jour suivant se lève.
func skip_to_dawn() -> void:
	is_night = false
	day += 1
	_start_phase()
	phase_changed.emit(is_night)


func _on_timer_timeout() -> void:
	is_night = not is_night
	if not is_night:
		day += 1
	_start_phase()
	phase_changed.emit(is_night)


func _start_phase() -> void:
	_timer.start(night_duration if is_night else day_duration)
	if tint != null:
		# Un Tween fait varier une propriété progressivement : ici, la couleur de la teinte.
		_fade = create_tween()
		_fade.tween_property(tint, "color", NIGHT_COLOR if is_night else DAY_COLOR, FADE_DURATION)
