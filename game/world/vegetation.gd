class_name Vegetation
extends Node2D
## La végétation d'une carte (lot 10) : arbres, buissons, fougères, herbes hautes, posés d'après
## une liste écrite par l'outil de placement (Design/FADY_lot10_paysages/source/place_vegetation.py).
##
## Chaque plante est un élément de décor (Decor) : triée en profondeur avec les personnages, avec
## une petite empreinte au sol (ou aucune : on traverse les fougères), le vent dans le feuillage,
## et, pour les grands arbres, un feuillage qui devient transparent quand le héros passe derrière.
## Les plantes qu'on traverse s'écartent devant le héros : la végétation dit à leur matériau
## (Decor.WIND_PARTING, partagé) où il est, à chaque image.

const DECOR := preload("res://world/decor.tscn")
## Le dossier des dessins de plantes.
const ART_DIR := "res://art/objects/vegetation/"

## La liste des plantes (JSON : {"plants": [{"plant", "x", "y", "footprint", "sway", "fade"}]}).
@export_file("*.json") var layout := ""


var _hero: Node2D


func _ready() -> void:
	y_sort_enabled = true
	if layout.is_empty():
		return
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(layout))
	if not data is Dictionary:
		push_error("Végétation : liste illisible (%s)" % layout)
		return
	var textures := {}
	for entry: Dictionary in (data as Dictionary).get("plants", []):
		var plant := String(entry["plant"])
		if not textures.has(plant):
			textures[plant] = load(ART_DIR + plant + ".png")
		var decor := DECOR.instantiate() as Decor
		decor.name = "%s_%d" % [plant.to_pascal_case(), get_child_count()]
		decor.texture = textures[plant]
		var footprint: Array = entry.get("footprint", [0, 0])
		decor.footprint = Vector2(footprint[0], footprint[1])
		decor.sways_in_wind = bool(entry.get("sway", false))
		decor.fades_behind = bool(entry.get("fade", false))
		decor.position = Vector2(entry["x"], entry["y"])
		add_child(decor)


func _process(_delta: float) -> void:
	if _hero == null or not is_instance_valid(_hero):
		_hero = get_tree().get_first_node_in_group(Player.GROUP) as Node2D
		if _hero == null:
			return
	Decor.WIND_PARTING.set_shader_parameter(&"hero", _hero.global_position)
