class_name NightLights
extends Node2D
## Les lumières de la nuit (lot 10b) : les foyers de la cuisine, la porte de la maison, la lampe
## de l'épicerie... Elles s'allument quand le jour baisse (un peu dès l'heure dorée), brillent
## en pleine nuit et s'éteignent au matin.
##
## Chaque lumière est un PointLight2D enfant, posé dans la scène : son énergie dans la scène est
## celle de la pleine nuit. Les foyers (flickering) vacillent doucement.

## Un foyer vacille de ... (0,1 = 10 %), à ce rythme.
const FLICKER_AMOUNT := 0.1
const FLICKER_SPEED := 6.0

## L'horloge du monde : elle dit combien il fait nuit.
@export var clock: WorldClock
## Les lumières qui vacillent (un feu), par leur nom.
@export var flickering: Array[StringName] = []

## L'énergie de chaque lumière en pleine nuit (celle de la scène).
var _full: Dictionary[StringName, float] = {}
var _time := 0.0


func _ready() -> void:
	for light: PointLight2D in lights():
		_full[light.name] = light.energy
	_update()


func _process(delta: float) -> void:
	_time += delta
	_update()


func lights() -> Array[PointLight2D]:
	var result: Array[PointLight2D] = []
	for child: Node in get_children():
		if child is PointLight2D:
			result.append(child)
	return result


func _update() -> void:
	var dark := clock.darkness() if clock != null else 0.0
	for light: PointLight2D in lights():
		var energy: float = _full.get(light.name, 1.0) * dark
		if flickering.has(light.name):
			# Deux ondulations mêlées, décalées pour chaque foyer : jamais le même battement.
			var phase := float(light.name.hash() % 100)
			var wave := sin(_time * FLICKER_SPEED + phase) * 0.6 + sin(_time * FLICKER_SPEED * 2.3 + phase * 1.7) * 0.4
			energy *= 1.0 + FLICKER_AMOUNT * wave
		light.energy = energy
		light.visible = energy > 0.01
