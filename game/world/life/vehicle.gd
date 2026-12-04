class_name Vehicle
extends AnimatedSprite2D
## Un véhicule du lot 4 : taxi-brousse, taxi-be, vieux taxi, moto, pousse-pousse...
##
## Chaque planche a 4 lignes (face, profil gauche, profil droit, dos) de 4 images : les roues
## tournent, la carrosserie rebondit un peu, l'échappement fume. À l'arrêt, on garde la
## première image. Les roues sont posées sur l'origine du nœud : dans un monde trié en Y, un
## véhicule passe devant ou derrière les passants au bon moment.
##
## Le véhicule ne décide pas où il va : une voie (TrafficLane) ou une scène le déplace, et lui
## dit seulement vers où il regarde (head) et s'il roule (drive).

const DATA_PATH := "res://vehicles/vehicles.json"
const ATLAS_PATH := "res://vehicles/%s_move.png"

static var _data: Dictionary = {}
static var _frames_cache: Dictionary[String, SpriteFrames] = {}

## Le véhicule (vehicles/vehicles.json), par exemple « taxi_brousse ».
@export var model := "taxi_brousse"
## Vers où il regarde : « down », « left », « right » ou « up ».
@export var facing := &"right"
## Vrai s'il roule (les roues tournent), faux s'il est garé.
@export var driving := true


func _ready() -> void:
	centered = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	scale = Vector2.ONE * Figure.DISPLAY_SCALE
	show_model(model)


func show_model(key: String) -> void:
	model = key
	sprite_frames = frames_of(key)
	var anchor: Array = description(key).get("anchor", [0, 0])
	offset = -Vector2(float(anchor[0]), float(anchor[1]))
	_refresh()


## Regarde dans la direction d'un mouvement.
func head(direction: Vector2) -> void:
	if direction.length_squared() < 0.0001:
		return
	var new_facing := Figure.facing_of(direction)
	if new_facing != facing:
		facing = new_facing
		_refresh()


## Roule (les roues tournent) ou s'arrête (première image).
func drive(on: bool) -> void:
	if on != driving:
		driving = on
		_refresh()


func _refresh() -> void:
	if sprite_frames == null:
		return
	var animation_name := StringName("move_%s" % facing)
	if not sprite_frames.has_animation(animation_name):
		push_warning("Véhicule %s : pas d'animation « %s »" % [model, animation_name])
		return
	animation = animation_name
	if driving:
		play(animation_name)
	else:
		stop()
		frame = 0


## La description d'un véhicule dans vehicles.json (taille d'une case, ancre, animations).
static func description(key: String) -> Dictionary:
	if _data.is_empty():
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
		if parsed is Dictionary:
			_data = parsed
		else:
			push_error("Véhicules illisibles : %s" % DATA_PATH)
	var found: Variant = _data.get(key, {})
	if not found is Dictionary or (found as Dictionary).is_empty():
		push_error("Véhicule inconnu : « %s »" % key)
		return {}
	return found


## Les animations d'un véhicule : « move_down », « move_left »...
static func frames_of(key: String) -> SpriteFrames:
	if _frames_cache.has(key):
		return _frames_cache[key]
	var data := description(key)
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	var atlas := load(ATLAS_PATH % key) as Texture2D
	var cell_size: Array = data.get("cell", [32, 32])
	var cell := Vector2(float(cell_size[0]), float(cell_size[1]))
	var animations: Dictionary = data.get("animations", {})
	for action_name: String in animations:
		var animation_data: Dictionary = animations[action_name]
		var rows: Dictionary = animation_data.get("rows", {})
		for direction: String in rows:
			var animation_name := StringName("%s_%s" % [action_name, direction])
			frames.add_animation(animation_name)
			frames.set_animation_speed(animation_name, float(animation_data.get("fps", 8)))
			frames.set_animation_loop(animation_name, true)
			for column: int in int(animation_data.get("frames", 1)):
				var image := AtlasTexture.new()
				image.atlas = atlas
				image.region = Rect2(Vector2(column, int(rows[direction])) * cell, cell)
				frames.add_frame(animation_name, image)
	_frames_cache[key] = frames
	return frames
