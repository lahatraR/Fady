class_name NightLights
extends Node2D
## Les lumières de la nuit (lot 10b) : les foyers de la cuisine, la porte de la maison, la lampe
## de l'épicerie, les fenêtres des maisons... Elles s'allument quand le jour baisse (un peu dès
## l'heure dorée), brillent en pleine nuit et s'éteignent au matin.
##
## Chaque lumière est un PointLight2D enfant, posé dans la scène : son énergie dans la scène est
## celle de la pleine nuit. Les fenêtres, elles, sont des dessins posés sur les maisons (voir
## Decor.night_texture, groupe GLOW_GROUP) : la nuit ne les assombrit pas, elles sont la lumière.
## Les foyers (flickering, par le nom de la lumière ou de la maison) vacillent doucement.

## Le groupe des fenêtres allumées (les dessins de nuit des maisons).
const GLOW_GROUP := &"night_glow"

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


## Les fenêtres allumées des maisons.
func glows() -> Array[Sprite2D]:
	var result: Array[Sprite2D] = []
	for node: Node in get_tree().get_nodes_in_group(GLOW_GROUP):
		result.append(node as Sprite2D)
	return result


func lights() -> Array[PointLight2D]:
	var result: Array[PointLight2D] = []
	for child: Node in get_children():
		if child is PointLight2D:
			result.append(child)
	return result


func _update() -> void:
	var dark := clock.darkness() if clock != null else 0.0
	for light: PointLight2D in lights():
		var energy: float = _full.get(light.name, 1.0) * dark * _flicker(light.name)
		light.energy = energy
		light.visible = energy > 0.01
	# Une fenêtre garde sa couleur la nuit (unlit : la teinte du monde est annulée) ; elle
	# s'allume avec le soir.
	var unlit := clock.unlit() if clock != null else Color.WHITE
	for glow: Sprite2D in glows():
		# La fenêtre est posée sur le dessin de la maison : son grand-parent est la maison.
		var house := glow.get_parent().get_parent().name
		glow.self_modulate = Color(unlit, clampf(dark * _flicker(house), 0.0, 1.0))
		glow.visible = glow.self_modulate.a > 0.01


## Le battement d'un foyer (1 pour une lumière qui ne vacille pas) : deux ondulations mêlées,
## décalées pour chaque foyer, jamais le même battement.
func _flicker(light_name: StringName) -> float:
	if not flickering.has(light_name):
		return 1.0
	var phase := float(light_name.hash() % 100)
	var wave := sin(_time * FLICKER_SPEED + phase) * 0.6 + sin(_time * FLICKER_SPEED * 2.3 + phase * 1.7) * 0.4
	return 1.0 + FLICKER_AMOUNT * wave
