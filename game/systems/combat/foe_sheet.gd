class_name FoeSheet
extends RefCounted
## La fiche d'un adversaire livrée par le lot 8b (foes/<nom>/<nom>.json, à côté de sa planche
## <nom>_atlas.png) : ses animations, que Figure découpe dans la planche, et pour chacune les
## zones de combat dessinées par l'artiste :
## - hurtbox : là où l'adversaire peut être touché ;
## - hitbox : la zone de son coup, sur les images actives de son attaque.
##
## Dans la fiche, ces rectangles sont en pixels du dessin, relatifs à l'ancre (les pieds).
## Ici, ils sont rendus en pixels du monde, toujours relatifs aux pieds : prêts à poser sur une
## zone de combat (Hurtbox, Hitbox) enfant de l'adversaire.

const FOES_DIR := "res://foes/%s/%s"

## Les fiches déjà lues, par adversaire : trois lolo du même modèle lisent un seul fichier.
static var _sheets: Dictionary[String, Dictionary] = {}


## Toute la fiche de l'adversaire (vide si le fichier manque : l'erreur s'affiche en rouge).
static func data(key: String) -> Dictionary:
	if not _sheets.has(key):
		var path := FOES_DIR % [key, key + ".json"]
		var errors: Array[String] = []
		var reader := DataReader.from_json_file(path, errors)
		DataReader.report(errors, path)
		_sheets[key] = {} if reader == null else reader.raw()
	return _sheets[key]


## La planche d'images de l'adversaire.
static func atlas(key: String) -> Texture2D:
	return load(FOES_DIR % [key, key + "_atlas.png"]) as Texture2D


## Là où l'adversaire peut être touché, pendant cette animation, tourné vers facing.
## Une animation sans zone prend celle de « idle ».
static func hurtbox(key: String, action: StringName, facing: StringName) -> Rect2:
	return _box(key, action, facing, "hurtbox")


## La zone du coup de l'adversaire pendant cette animation (vide si elle ne frappe pas).
static func hitbox(key: String, action: StringName, facing: StringName) -> Rect2:
	return _box(key, action, facing, "hitbox")


static func _box(key: String, action: StringName, facing: StringName, kind: String) -> Rect2:
	var animations: Dictionary = data(key).get("animations", {})
	var animation: Dictionary = animations.get(String(action), {})
	if not animation.has(kind):
		animation = animations.get("idle", {})
	var boxes: Dictionary = animation.get(kind, {})
	# Un tir (la fronde) donne un point de départ, pas un rectangle : pas de zone de coup.
	var box: Variant = boxes.get(String(facing), [])
	if not box is Array or (box as Array).size() != 4:
		return Rect2()
	var values: Array = box
	var scale := float(Figure.DISPLAY_SCALE)
	return Rect2(Vector2(float(values[0]), float(values[1])) * scale,
			Vector2(float(values[2]), float(values[3])) * scale)
