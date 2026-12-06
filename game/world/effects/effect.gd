class_name Effect
extends AnimatedSprite2D
## Un effet dessiné (lot 8a, art/effects/) : une petite animation posée dans le monde.
##
##     Effect.spawn(monde, position, &"hit_spark")          # jouée une fois, puis effacée
##     Effect.spawn(monde, position, &"hasina_rise", 2.0)   # en boucle 2 secondes, puis s'efface
##     Effect.attach(joueur, &"hasina_rise", 2.0)           # pareil, mais elle suit le joueur
##
## Les planches, les cadences et les ancres sont lues dans art/effects/effects.json (écrit par
## Design/FADY_lot8a_combat/source/paint_effects.py). Comme les personnages, les images sont
## affichées × 2 (PixelArt.SCALE), en pixels nets, et l'ancre tombe sur la position du nœud.
##
## La traînée du bâton (swing_trail) y est aussi : une animation par coup et par direction,
## nommée « trail_attack_1_down »... (voir SwingTrail).

const FOLDER := "res://art/effects/"
const DATA := FOLDER + "effects.json"
## Le temps qu'un effet en boucle met à s'effacer à la fin de sa vie.
const FADE_TIME := 0.35
## lifetime = KEEP : l'effet reste (caché à la fin d'une animation jouée une fois) ; on le
## réutilise ou on l'efface soi-même.
const KEEP := -1.0

## Toutes les animations, chargées une seule fois pour tout le jeu.
static var _library: SpriteFrames
## L'ancre de chaque animation (le point de l'image posé sur la position du nœud).
static var _anchors := {}

## 0 : jouée une fois, puis effacée (une animation en boucle tourne alors jusqu'à ce qu'on
## l'efface) ; plus de 0 : le temps qu'elle reste avant de s'effacer en fondu ; KEEP : gardée.
var lifetime := 0.0
## L'agrandissement des images : PixelArt.SCALE, ou 1 si le parent est déjà agrandi (une
## figure de personnage, par exemple).
var display_scale := float(PixelArt.SCALE)


## Crée un effet dans parent (le monde), à cette position (en coordonnées du monde).
static func spawn(parent: Node, at: Vector2, effect: StringName, new_lifetime: float = 0.0) -> Effect:
	var node := make(effect, new_lifetime)
	parent.add_child(node)
	node.global_position = at
	return node


## Crée un effet attaché à parent (il le suit), posé sur son origine (ses pieds).
static func attach(parent: Node, effect: StringName, new_lifetime: float = 0.0) -> Effect:
	var node := make(effect, new_lifetime)
	parent.add_child(node)
	return node


## Crée un effet sans le placer (à ajouter soi-même à l'arbre).
static func make(effect: StringName, new_lifetime: float = 0.0) -> Effect:
	var node := Effect.new()
	node.sprite_frames = library()
	node.lifetime = new_lifetime
	node.show_effect(effect)
	return node


## Vrai si cette animation existe (l'effet est dessiné).
static func exists(effect: StringName) -> bool:
	return library().has_animation(effect)


## La durée d'une animation jouée une fois, en secondes.
static func duration_of(effect: StringName) -> float:
	var frames := library()
	return frames.get_frame_count(effect) / frames.get_animation_speed(effect)


static func library() -> SpriteFrames:
	if _library == null:
		_library = _load()
	return _library


## Montre (et rejoue depuis le début) une autre animation.
func show_effect(effect: StringName) -> void:
	offset = -_anchors.get(effect, Vector2.ZERO) as Vector2
	play(effect)
	frame = 0


func _ready() -> void:
	centered = false
	scale = Vector2.ONE * display_scale
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# Au-dessus des personnages : un éclat ne se cache pas derrière celui qu'il touche.
	z_index = 20
	if lifetime == KEEP:
		animation_finished.connect(hide)
	elif lifetime > 0.0:
		var tween := create_tween()
		tween.tween_interval(lifetime)
		tween.tween_property(self, "modulate:a", 0.0, FADE_TIME)
		tween.tween_callback(queue_free)
	else:
		animation_finished.connect(queue_free)


static func _load() -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	var file := FileAccess.open(DATA, FileAccess.READ)
	if file == null:
		push_error("Effets introuvables : %s" % DATA)
		return frames
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	var effects: Dictionary = data["effects"]
	for effect_name: String in effects:
		var entry: Dictionary = effects[effect_name]
		var sheet: Texture2D = load(FOLDER + String(entry["file"]))
		var cell := _vector(entry["cell"])
		_add(frames, StringName(effect_name), sheet, cell, 0, int(entry["frames"]), entry)
		_anchors[StringName(effect_name)] = _vector(entry["anchor"])
	# La traînée du bâton : une ligne de la planche par coup et par direction.
	var trail: Dictionary = data["swing_trail"]
	var trail_sheet: Texture2D = load(FOLDER + String(trail["file"]))
	var trail_cell := _vector(trail["cell"])
	var animations: Dictionary = trail["animations"]
	for attack: String in animations:
		var entry: Dictionary = animations[attack]
		var rows: Dictionary = entry["rows"]
		for facing: String in rows:
			var animation_name := StringName("trail_%s_%s" % [attack, facing])
			_add(frames, animation_name, trail_sheet, trail_cell, int(rows[facing]), int(entry["frames"]), entry)
			_anchors[animation_name] = _vector(trail["anchor"])
	return frames


static func _add(frames: SpriteFrames, animation_name: StringName, sheet: Texture2D, cell: Vector2,
		row: int, count: int, entry: Dictionary) -> void:
	frames.add_animation(animation_name)
	frames.set_animation_speed(animation_name, float(entry["fps"]))
	frames.set_animation_loop(animation_name, bool(entry["loop"]))
	for i: int in count:
		var image := AtlasTexture.new()
		image.atlas = sheet
		image.region = Rect2(Vector2(i * cell.x, row * cell.y), cell)
		frames.add_frame(animation_name, image)


static func _vector(values: Variant) -> Vector2:
	var list: Array = values
	return Vector2(float(list[0]), float(list[1]))
