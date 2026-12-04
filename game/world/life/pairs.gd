class_name Pairs
extends RefCounted
## Les gestes à deux du lot 3 : s'étreindre (hug), se serrer la main (handshake), poser les
## mains sur le visage (face_hold).
##
## Chaque duo a une planche par acteur. L'acteur A regarde à droite, l'acteur B à gauche, et
## B se tient un peu à droite de A (« b_offset_px », en pixels du dessin). Ici, B est toujours
## le héros : A est le parent qu'il retrouve.
##
## Utilisation : find() le duo, placer les deux acteurs avec offset_of(), puis
## figure.perform(frames_of(duo, "a"), ANIMATION) pour chacun.

const FOLDER := "res://characters/pairs/"
const INDEX := FOLDER + "pairs.json"
## Le nom de l'animation dans les SpriteFrames d'un acteur.
const ANIMATION := &"pair"

static var _entries: Array[Dictionary] = []
static var _cache: Dictionary[String, SpriteFrames] = {}


## Le duo entre a (le parent) et b (le héros), le premier trouvé ; ou un dictionnaire vide
## s'ils n'en ont pas.
static func find(actor_a: String, actor_b: String) -> Dictionary:
	for entry: Dictionary in entries():
		if entry.get("actor_a", "") == actor_a and entry.get("actor_b", "") == actor_b:
			return entry
	return {}


## Tous les duos (pairs.json).
static func entries() -> Array[Dictionary]:
	if _entries.is_empty():
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(INDEX))
		if parsed is Array:
			for entry: Variant in parsed:
				if entry is Dictionary:
					_entries.append(entry)
		else:
			push_error("Duos illisibles : %s" % INDEX)
	return _entries


## Où se tient B par rapport à A, en pixels du monde.
static func offset_of(entry: Dictionary) -> Vector2:
	var offset: Array = entry.get("b_offset_px", [14, 0])
	return Vector2(float(offset[0]), float(offset[1])) * Figure.DISPLAY_SCALE


## Combien de temps dure le geste, en secondes.
static func duration_of(entry: Dictionary) -> float:
	return float(entry.get("frames", 4)) / maxf(float(entry.get("fps", 6)), 1.0)


## Les images d'un des deux acteurs (« a » ou « b ») : une animation « pair », jouée une fois.
static func frames_of(entry: Dictionary, actor: String) -> SpriteFrames:
	var path := "%s%s_actor_%s.png" % [FOLDER, entry.get("file", ""), actor]
	if not _cache.has(path):
		var frames := SpriteFrames.new()
		frames.remove_animation(&"default")
		frames.add_animation(ANIMATION)
		frames.set_animation_speed(ANIMATION, float(entry.get("fps", 6)))
		frames.set_animation_loop(ANIMATION, false)
		var sheet := load(path) as Texture2D
		if sheet == null:
			push_error("Planche de duo introuvable : %s" % path)
		else:
			var cell := Vector2(32.0, 32.0)
			for column: int in int(entry.get("frames", 4)):
				var image := AtlasTexture.new()
				image.atlas = sheet
				image.region = Rect2(Vector2(column * cell.x, 0.0), cell)
				frames.add_frame(ANIMATION, image)
		_cache[path] = frames
	return _cache[path]
