class_name LocationBackdrop
extends Node2D
## Un lieu du lot 5, dessiné en trois calques qui couvrent tout l'écran :
##   - le fond (le sol, le ciel, les lointains), derrière tout ;
##   - le plan du milieu (bâtiments, bus, étals), derrière les personnages ;
##   - le premier plan (auvents, fils électriques, arbres), devant les personnages.
## La nuit, les halos des lampes s'ajoutent par-dessus.
##
## Les personnages se trient en Y entre le milieu et le premier plan : ils doivent rester
## devant les décors du plan du milieu (les murs et obstacles du tableau y veillent).
##
## Le jour et la nuit sont deux jeux de calques superposés : la nuit, posée sur le jour,
## apparaît ou s'efface en fondu (le soir tombe, l'aube se lève).
##
## Fichiers : art/places/<lieu>/<lieu>_bg.png, ..._night_bg.png, ..._night_lights.png.

const FILE := "res://art/places/%s/%s_%s.png"
## Les calques passent derrière (ou devant) tout ce qui est trié en Y : on joue sur le z.
const BACK_Z := -100
const MIDDLE_Z := -90
## Devant les personnages, mais derrière les noms et les indications (Interactable).
const FRONT_Z := 5
## La taille du lieu dans le monde (le dessin, 576 × 324, affiché × 2).
const SIZE := Vector2(1152.0, 648.0)
## Les calques et leur profondeur, dans l'ordre où ils se superposent.
const LAYERS := {
	"bg": BACK_Z, "night_bg": BACK_Z + 1,
	"mid": MIDDLE_Z, "night_mid": MIDDLE_Z + 1,
	"fg": FRONT_Z, "night_fg": FRONT_Z, "night_lights": FRONT_Z,
}

## Le lieu (dossier art/places/), par exemple « airport ».
@export var place := "airport"
## Vrai : la version de nuit, avec ses lampes allumées.
@export var night := false

var _layers: Dictionary[String, Sprite2D] = {}
var _night_tween: Tween
var _time := 0.0


func _ready() -> void:
	for layer_name: String in LAYERS:
		_add(layer_name, LAYERS[layer_name])
	_layers["night_lights"].material = _additive()
	_set_night_alpha(1.0 if night else 0.0)


func _process(delta: float) -> void:
	# Les lampes vacillent comme des flammes (deux ondulations, pour ne pas battre la mesure).
	_time += delta
	var lights := _layers["night_lights"]
	lights.self_modulate.a = 0.85 + 0.15 * (sin(_time * 2.3) * 0.7 + sin(_time * 7.1) * 0.3)


## Le calque (« bg », « mid », « fg », « night_bg »..., « night_lights »), ou null.
func layer(layer_name: String) -> Sprite2D:
	return _layers.get(layer_name)


## Passe à la nuit (ou au jour) en fondu, sur duration secondes (0 : tout de suite).
func set_night(to_night: bool, duration: float = 0.0) -> void:
	night = to_night
	if _night_tween != null:
		_night_tween.kill()
	var target := 1.0 if to_night else 0.0
	if duration <= 0.0:
		_set_night_alpha(target)
		return
	_night_tween = create_tween()
	_night_tween.tween_method(_set_night_alpha, _layers["night_bg"].modulate.a, target, duration)


## À quel point il fait nuit (0 : plein jour, 1 : nuit noire).
func night_amount() -> float:
	return _layers["night_bg"].modulate.a


func _set_night_alpha(amount: float) -> void:
	for layer_name: String in _layers:
		if layer_name.begins_with("night_"):
			_layers[layer_name].modulate.a = amount
			_layers[layer_name].visible = amount > 0.0


func _add(layer_name: String, z: int) -> void:
	var sprite := Sprite2D.new()
	sprite.name = layer_name.to_pascal_case()
	sprite.texture = load(FILE % [place, place, layer_name]) as Texture2D
	sprite.centered = false
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale = Vector2.ONE * Figure.DISPLAY_SCALE
	sprite.z_index = z
	add_child(sprite)
	_layers[layer_name] = sprite


static func _additive() -> CanvasItemMaterial:
	var material := CanvasItemMaterial.new()
	material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return material
