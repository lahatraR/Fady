class_name Figure
extends AnimatedSprite2D
## Un personnage de la famille (lot 3) ou un animal (lot 4), animé à partir de sa planche
## d'images et de son fichier JSON.
##
## Chaque planche range ses images en grille : une ligne par animation et par direction
## (« walk » vers le bas, vers la gauche...), une colonne par image. Le JSON dit où est
## chaque ligne, combien elle a d'images, à quelle vitesse les jouer, et où sont les pieds
## (l'ancre). On en tire des SpriteFrames nommées « walk_down », « walk_left »...
##
## Les pieds sont posés sur l'origine du nœud, comme pour le héros : dans un monde trié en Y
## (y_sort), une figure passe devant ou derrière les autres au bon moment.

## Les planches déjà lues, par chemin : dix villageois du même modèle partagent les mêmes
## images au lieu de relire dix fois le fichier.
static var _frames_cache: Dictionary[String, SpriteFrames] = {}
static var _anchor_cache: Dictionary[String, Vector2] = {}
static var _animals: Dictionary = {}

## Les pixels du dessin sont affichés en carrés de 2 × 2, comme tout le jeu.
const DISPLAY_SCALE := 2
const CHARACTERS_DIR := "res://characters/%s/%s"
const ANIMALS_JSON := "res://animals/animals.json"
const ANIMAL_ATLAS := "res://animals/%s_atlas.png"
const DIRECTIONS: Array[StringName] = [&"down", &"left", &"right", &"up"]

## Un membre de la famille (dossier characters/), par exemple « grandma_soa ».
@export var character := ""
## Ou un animal (animals/animals.json), par exemple « zebu_peau1 ».
@export var animal := ""
## L'animation et la direction jouées au départ.
@export var action := &"idle"
@export var facing := &"down"


func _ready() -> void:
	centered = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	scale = Vector2.ONE * DISPLAY_SCALE
	var key := animal if character.is_empty() else character
	if not key.is_empty():
		show_model(key, not character.is_empty())


## Change de modèle (personnage ou animal) et rejoue l'animation en cours.
func show_model(key: String, is_character: bool) -> void:
	sprite_frames = character_frames(key) if is_character else animal_frames(key)
	var anchor: Vector2 = _anchor_cache.get(_path_for(key, is_character), Vector2.ZERO)
	# Les pieds (l'ancre) sur l'origine du nœud.
	offset = -anchor
	act(action, facing)


## Joue une animation dans une direction : act(&"walk", &"left").
func act(new_action: StringName, new_facing: StringName = facing) -> void:
	action = new_action
	facing = new_facing
	var animation_name := StringName("%s_%s" % [action, facing])
	if sprite_frames == null or not sprite_frames.has_animation(animation_name):
		push_warning("Figure %s : pas d'animation « %s »" % [name, animation_name])
		return
	play(animation_name)


## Vrai si ce modèle sait jouer cette animation (les enfants ont « peekaboo », pas les
## adultes ; les zébus « graze », pas les oiseaux).
func can(new_action: StringName) -> bool:
	return sprite_frames != null and sprite_frames.has_animation(StringName("%s_down" % new_action))


## Les animations d'un membre de la famille (lot 3).
static func character_frames(key: String) -> SpriteFrames:
	var path := _path_for(key, true)
	if not _frames_cache.has(path):
		var data := _read_json(CHARACTERS_DIR % [key, key + "_animations.json"])
		var atlas: Texture2D = load(CHARACTERS_DIR % [key, key + "_atlas.png"])
		_store(path, atlas, data)
	return _frames_cache[path]


## Les animations d'un animal (lot 4).
static func animal_frames(key: String) -> SpriteFrames:
	var path := _path_for(key, false)
	if not _frames_cache.has(path):
		if _animals.is_empty():
			_animals = _read_json(ANIMALS_JSON)
		var data: Dictionary = _animals.get(key, {})
		if data.is_empty():
			push_error("Animal inconnu dans %s : « %s »" % [ANIMALS_JSON, key])
		_store(path, load(ANIMAL_ATLAS % key) as Texture2D, data)
	return _frames_cache[path]


## Le contenu d'un fichier JSON du lot, ou un dictionnaire vide (l'erreur s'affiche en rouge
## dans le débogueur : un personnage sans images se voit tout de suite).
static func _read_json(path: String) -> Dictionary:
	var errors: Array[String] = []
	var reader := DataReader.from_json_file(path, errors)
	DataReader.report(errors, path)
	return {} if reader == null else reader.raw()


static func _path_for(key: String, is_character: bool) -> String:
	return ("character:" if is_character else "animal:") + key


## Découpe la planche en animations, une par action et par direction.
static func _store(path: String, atlas: Texture2D, data: Dictionary) -> void:
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	var cell_size: Array = data.get("cell", [32, 32])
	var cell := Vector2(float(cell_size[0]), float(cell_size[1]))
	var anchor: Array = data.get("anchor", [cell.x / 2.0, cell.y])
	_anchor_cache[path] = Vector2(float(anchor[0]), float(anchor[1]))
	var animations: Dictionary = data.get("animations", {})
	for action_name: String in animations:
		var animation: Dictionary = animations[action_name]
		var rows: Dictionary = animation.get("rows", {})
		for direction: String in rows:
			var animation_name := StringName("%s_%s" % [action_name, direction])
			frames.add_animation(animation_name)
			frames.set_animation_speed(animation_name, float(animation.get("fps", 6)))
			frames.set_animation_loop(animation_name, animation.get("loop", true) == true)
			var row := int(rows[direction])
			for column: int in int(animation.get("frames", 1)):
				var image := AtlasTexture.new()
				image.atlas = atlas
				image.region = Rect2(Vector2(column, row) * cell, cell)
				frames.add_frame(animation_name, image)
	_frames_cache[path] = frames
