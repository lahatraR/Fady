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
## La lumière dorée de la fin d'après-midi, puis le rose pâle de l'aube.
const GOLDEN_COLOR := Color(1.0, 0.84, 0.68)
const DAWN_COLOR := Color(0.86, 0.76, 0.86)
## Durée du fondu au début d'une phase (le soir qui devient nuit, l'aube qui devient jour).
const FADE_DURATION := 25.0
## Durée de la lumière qui change avant la fin d'une phase (l'heure dorée, l'aube qui pointe).
const TWILIGHT_DURATION := 35.0

## Durées en secondes. Réglables dans l'Inspecteur. Un jour et sa nuit : 9 minutes, pour avoir
## le temps de vivre la journée sans que la nuit tombe d'un coup.
@export var day_duration := 360.0
@export var night_duration := 180.0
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
## La teinte au début de la phase : on part d'elle en douceur (FADE_DURATION).
var _phase_start_color := DAY_COLOR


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
	_phase_start_color = NIGHT_COLOR if is_night else DAY_COLOR
	_update_tint()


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
		_phase_start_color = tint.color


func _process(_delta: float) -> void:
	_update_tint()


## Combien il fait nuit, d'après la teinte du monde : 0 en plein jour, 1 en pleine nuit, entre
## les deux au crépuscule et à l'aube (les lampes s'allument un peu dès l'heure dorée, les
## ombres des nuages s'effacent avec le soir).
func darkness() -> float:
	if tint == null:
		return 1.0 if is_night else 0.0
	return darkness_of(tint.color)


## Combien une teinte du monde est sombre : 0 pour celle du jour, 1 pour celle de la nuit.
static func darkness_of(color: Color) -> float:
	var day := _brightness(DAY_COLOR)
	var night := _brightness(NIGHT_COLOR)
	return clampf((day - _brightness(color)) / (day - night), 0.0, 1.0)


## La clarté perçue d'une couleur (le vert compte plus que le bleu pour l'œil).
static func _brightness(color: Color) -> float:
	return 0.3 * color.r + 0.59 * color.g + 0.11 * color.b


## La couleur du monde suit l'heure, sans à-coup : au début d'une phase, elle quitte en douceur
## la lumière d'avant ; à la fin, elle prend déjà celle qui vient (l'heure dorée avant la nuit,
## l'aube avant le jour).
func _update_tint() -> void:
	if tint == null:
		return
	var duration := night_duration if is_night else day_duration
	var left := _timer.time_left if not _timer.is_stopped() else duration
	var elapsed := duration - left
	var settled := NIGHT_COLOR if is_night else DAY_COLOR
	var coming := DAWN_COLOR if is_night else GOLDEN_COLOR
	var color := settled
	var twilight := minf(TWILIGHT_DURATION, duration * 0.3)
	if left < twilight:
		color = settled.lerp(coming, smoothstep(0.0, 1.0, 1.0 - left / twilight))
	var fade := minf(FADE_DURATION, duration * 0.3)
	if elapsed < fade:
		color = _phase_start_color.lerp(color, smoothstep(0.0, 1.0, elapsed / fade))
	tint.color = color
