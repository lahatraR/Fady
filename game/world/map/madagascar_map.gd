class_name MadagascarMap
extends Node2D
## La carte de Madagascar (lot 6) : le relief, les 23 régions et leurs 6 anciennes provinces,
## les routes nationales et les villes.
##
## Chaque région a trois états, dessinés par-dessus le relief :
##   - « unknown » (inconnue) : un parchemin tramé cache le relief ;
##   - « discovered » (découverte) : un simple liseré, le terrain se voit ;
##   - « named » (tous ses fady nommés) : un liseré ocre et deux graines rouges.
##
## La carte est dessinée en 1152 × 648 (la version « zoom » du lot 6, ramenée à sa taille
## native) : à l'échelle 1, elle montre toute l'île ; à l'échelle 2, une région de près.
## Les positions (routes, villes, régions) sont en pixels de ce dessin, dans
## art/map/map_data.json.
##
## Elle ne retient rien : ce que le joueur a découvert est gardé par Campaign.

const FOLDER := "res://art/map/"
const DATA_PATH := FOLDER + "map_data.json"
const STATES: Array[StringName] = [&"unknown", &"discovered", &"named"]
const SIZE := Vector2(1152.0, 648.0)
## Les calques posés au-dessus des régions, dans l'ordre.
const OVERLAYS: Array[String] = ["regions_borders", "roads", "cities_dots", "cities_names"]

var _data: Dictionary = {}
var _regions: Dictionary[String, Sprite2D] = {}
var _states: Dictionary[String, StringName] = {}
## Les masques des régions (le dessin « inconnue », opaque partout dans la région).
var _masks: Dictionary[String, Image] = {}


func _ready() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
	if parsed is Dictionary:
		_data = parsed
	else:
		push_error("Carte illisible : %s" % DATA_PATH)
		return
	_add_layer("base")
	var regions: Dictionary = _data.get("regions", {})
	for slug: String in regions:
		var sprite := Sprite2D.new()
		sprite.name = slug.to_pascal_case()
		sprite.centered = false
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var offset: Array = regions[slug].get("offset", [0, 0])
		sprite.position = Vector2(float(offset[0]), float(offset[1]))
		add_child(sprite)
		_regions[slug] = sprite
		set_state(slug, &"unknown")
	for layer_name: String in OVERLAYS:
		_add_layer(layer_name)


## Les régions (leurs clés : « analamanga », « atsinanana »...).
func region_slugs() -> Array[String]:
	var slugs: Array[String] = []
	for slug: String in _regions:
		slugs.append(slug)
	return slugs


## Le nom d'une région (« Alaotra-Mangoro »).
func region_name(slug: String) -> String:
	return str(_data.get("regions", {}).get(slug, {}).get("name", slug))


## L'ancienne province d'une région (« Toamasina »), ou rien.
func province_of(slug: String) -> String:
	return str(_data.get("regions", {}).get(slug, {}).get("province", ""))


## Où écrire le nom d'une région, en pixels de la carte.
func region_label(slug: String) -> Vector2:
	var label: Array = _data.get("regions", {}).get(slug, {}).get("label", [0, 0])
	return Vector2(float(label[0]), float(label[1]))


func state_of(slug: String) -> StringName:
	return _states.get(slug, &"unknown")


## Change l'état d'une région (« unknown », « discovered », « named »).
func set_state(slug: String, state: StringName) -> void:
	if not _regions.has(slug) or not STATES.has(state):
		push_error("Région ou état inconnu : %s, %s" % [slug, state])
		return
	_states[slug] = state
	_regions[slug].texture = load("%sregions/%s_%s.png" % [FOLDER, slug, state]) as Texture2D


## Le sprite d'une région (pour la faire briller quand on la découvre).
func region_sprite(slug: String) -> Sprite2D:
	return _regions.get(slug)


## La région sous ce point de la carte, ou "" (la mer).
func region_at(point: Vector2) -> String:
	for slug: String in _regions:
		var mask := _mask_of(slug)
		if mask == null:
			continue
		var local := Vector2i((point - _regions[slug].position).floor())
		if local.x >= 0 and local.y >= 0 and local.x < mask.get_width() and local.y < mask.get_height():
			if mask.get_pixelv(local).a > 0.0:
				return slug
	return ""


## La position d'une ville (« Antananarivo »), en pixels de la carte.
func city(city_name: String) -> Vector2:
	var xy: Array = _data.get("cities", {}).get(city_name, [0, 0])
	return Vector2(float(xy[0]), float(xy[1]))


## Le tracé d'une route nationale (« RN2 »), en pixels de la carte.
func road(road_name: String) -> Curve2D:
	var curve := Curve2D.new()
	for point: Array in _data.get("roads", {}).get(road_name, []):
		curve.add_point(Vector2(float(point[0]), float(point[1])))
	return curve


func _mask_of(slug: String) -> Image:
	if not _masks.has(slug):
		var texture := load("%sregions/%s_unknown.png" % [FOLDER, slug]) as Texture2D
		_masks[slug] = texture.get_image() if texture != null else null
	return _masks[slug]


func _add_layer(layer_name: String) -> void:
	var sprite := Sprite2D.new()
	sprite.name = layer_name.to_pascal_case()
	sprite.texture = load("%smap_%s.png" % [FOLDER, layer_name]) as Texture2D
	sprite.centered = false
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)
