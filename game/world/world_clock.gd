class_name WorldClock
extends Node
## L'horloge du monde : alterne le jour et la nuit, compte les jours, et fait la lumière de
## chaque moment (le jour, l'heure dorée, le crépuscule, la nuit, l'aube). Certains jours du
## calendrier sont des jours fady.
##
## La lumière d'un moment, c'est deux choses : une teinte du monde (le CanvasModulate « tint »,
## qui baisse la lumière ; les lampes éclairent par-dessus) et une table de couleurs, appliquée
## à tout l'écran par ScreenEffects (l'or du soir, le violet du crépuscule, le bleu de lune). Le
## jour n'a pas de table : le monde est tel qu'il est peint. Entre deux moments, la lumière est
## un mélange des deux (voir light()).
##
## Les jours ne sont pas un compte à rebours : le chapitre dure le temps qu'il faut. Ils font
## vivre le monde (la nuit, certains gestes deviennent fady) et rythment le jugement (l'Arbre
## des razana n'écoute qu'une parole par jour).

## Le jour vient de laisser place à la nuit, ou l'inverse.
signal phase_changed(is_night: bool)

## Les moments de la journée, dans l'ordre des tables de couleurs (art/ambiance/hours_lut.png,
## dessinées par Design/FADY_lot10_paysages/source/paint_hours.py).
enum Moment { DAY, GOLDEN, DUSK, NIGHT, DAWN }

## La teinte du monde à chaque moment : surtout la lumière qui baisse. La couleur du moment, elle,
## vient de sa table (paint_hours.py lit ces teintes pour ses aperçus).
const DAY_COLOR := Color(1.0, 1.0, 1.0)
const GOLDEN_COLOR := Color(1.0, 0.95, 0.88)
const DUSK_COLOR := Color(0.74, 0.68, 0.78)
const NIGHT_COLOR := Color(0.46, 0.48, 0.58)
const DAWN_COLOR := Color(0.84, 0.81, 0.88)
const TINTS: Array[Color] = [DAY_COLOR, GOLDEN_COLOR, DUSK_COLOR, NIGHT_COLOR, DAWN_COLOR]
## Durée du fondu au début d'une phase (le crépuscule qui devient nuit, l'aube qui devient jour).
const FADE_DURATION := 25.0
## Au début de la nuit, le temps que la lumière dorée devienne celle du crépuscule (rose,
## violet), avant le fondu vers la nuit.
const DUSK_DURATION := 20.0
## Durée de la lumière qui change avant la fin d'une phase (l'heure dorée, l'aube qui pointe).
const TWILIGHT_DURATION := 35.0

## Durées en secondes. Réglables dans l'Inspecteur. Un jour et sa nuit : 9 minutes, pour avoir
## le temps de vivre la journée sans que la nuit tombe d'un coup.
@export var day_duration := 360.0
@export var night_duration := 180.0
## Un jour sur combien est un jour fady (3 = le 3e, le 6e, le 9e jour...).
@export var sacred_day_period := 3
## Le nœud qui teinte tout le monde (CanvasModulate) : blanc le jour, sombre la nuit.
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
## La lumière en ce moment : le poids de chaque moment (Moment), leur somme fait 1.
var _light := _only(Moment.DAY)
## La lumière au début de la phase : on part d'elle en douceur.
var _phase_start_light := _only(Moment.DAY)
## Vrai quand la phase a commencé à son heure (le jour s'est levé, la nuit est tombée) : la
## lumière passe en douceur de celle d'avant à la sienne. Faux quand on reprend une partie : la
## lumière est posée d'un coup.
var _arriving := true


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
## phase recommence à son début, et la lumière est posée d'un coup (pas de fondu à l'arrivée).
## Pas de phase_changed : rien n'a changé pour le joueur.
func set_time(p_day: int, p_is_night: bool) -> void:
	day = maxi(p_day, 1)
	is_night = p_is_night
	_timer.start(night_duration if is_night else day_duration)
	_arriving = false
	_update_light()


## Le héros a dormi (évanoui, veillé par Bebe Soa) : le jour suivant se lève.
func skip_to_dawn() -> void:
	is_night = false
	day += 1
	_start_phase()
	phase_changed.emit(is_night)


## Le héros a guetté jusqu'au soir (la pierre de limite, lot 9) : la nuit tombe tout de suite.
## Rien ne change s'il fait déjà nuit.
func skip_to_night() -> void:
	if is_night:
		return
	is_night = true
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
	_phase_start_light = _light
	_arriving = true


func _process(_delta: float) -> void:
	_update_light()


## La lumière en ce moment : le poids de chaque moment de la journée, dans l'ordre de Moment
## (leur somme fait 1). Au crépuscule, par exemple : un peu d'heure dorée, beaucoup de
## crépuscule. ScreenEffects y lit le mélange de tables de couleurs à appliquer.
func light() -> PackedFloat32Array:
	return _light


## Combien il fait nuit, d'après la teinte du monde : 0 en plein jour, 1 en pleine nuit, entre
## les deux au crépuscule et à l'aube (les lampes s'allument un peu dès l'heure dorée, les
## ombres des nuages s'effacent avec le soir).
func darkness() -> float:
	if tint == null:
		return 1.0 if is_night else 0.0
	return darkness_of(tint.color)


## La couleur qui annule la teinte du monde : ce qui brille de sa propre lumière (une fenêtre
## éclairée) la prend, pour ne pas s'assombrir avec la nuit.
func unlit() -> Color:
	if tint == null:
		return Color.WHITE
	var color := tint.color
	return Color(1.0 / maxf(color.r, 0.05), 1.0 / maxf(color.g, 0.05), 1.0 / maxf(color.b, 0.05))


## Combien une teinte du monde est sombre : 0 pour celle du jour, 1 pour celle de la nuit.
static func darkness_of(color: Color) -> float:
	var day := _brightness(DAY_COLOR)
	var night := _brightness(NIGHT_COLOR)
	return clampf((day - _brightness(color)) / (day - night), 0.0, 1.0)


## La clarté perçue d'une couleur (le vert compte plus que le bleu pour l'œil).
static func _brightness(color: Color) -> float:
	return 0.3 * color.r + 0.59 * color.g + 0.11 * color.b


## La lumière suit l'heure, sans à-coup. Le jour : il quitte en douceur la lumière d'avant
## (l'aube), puis prend l'heure dorée à sa fin. La nuit : la lumière dorée passe au crépuscule,
## puis à la nuit ; à sa fin, l'aube pointe.
func _update_light() -> void:
	var duration := night_duration if is_night else day_duration
	var left := _timer.time_left if not _timer.is_stopped() else duration
	var elapsed := duration - left
	var light_now := _only(Moment.NIGHT if is_night else Moment.DAY)
	var twilight := minf(TWILIGHT_DURATION, duration * 0.3)
	if left < twilight:
		light_now = _mix(light_now, _only(Moment.DAWN if is_night else Moment.GOLDEN), 1.0 - left / twilight)
	if _arriving:
		var fade := minf(FADE_DURATION, duration * 0.3)
		if is_night:
			# Le crépuscule d'abord, puis le fondu vers la nuit.
			var dusk := minf(DUSK_DURATION, duration * 0.15)
			light_now = _mix(_only(Moment.DUSK), light_now, (elapsed - dusk) / fade)
			fade = dusk
		if elapsed < fade:
			light_now = _mix(_phase_start_light, light_now, elapsed / fade)
	_light = light_now
	if tint != null:
		var color := Color(0.0, 0.0, 0.0, 0.0)
		for moment: int in TINTS.size():
			color += TINTS[moment] * _light[moment]
		tint.color = color


## La lumière d'un seul moment.
static func _only(moment: Moment) -> PackedFloat32Array:
	var weights := PackedFloat32Array()
	weights.resize(Moment.size())
	weights[moment] = 1.0
	return weights


## Le mélange de deux lumières, en douceur : weight de 0 (toute la première) à 1 (la seconde).
static func _mix(from: PackedFloat32Array, to: PackedFloat32Array, weight: float) -> PackedFloat32Array:
	var t := smoothstep(0.0, 1.0, weight)
	var weights := PackedFloat32Array()
	weights.resize(from.size())
	for moment: int in from.size():
		weights[moment] = lerpf(from[moment], to[moment], t)
	return weights
