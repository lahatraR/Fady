class_name Figure
extends AnimatedSprite2D
## Un personnage (lots 1 et 3), un animal (lot 4) ou un adversaire (lot 8b), animé à partir de
## sa planche d'images.
##
## Chaque planche range ses images en grille : une ligne par animation et par direction
## (« walk » vers le bas, vers la gauche...), une colonne par image. Le JSON dit où est
## chaque ligne, combien elle a d'images, à quelle vitesse les jouer, et où sont les pieds
## (l'ancre). On en tire des SpriteFrames nommées « walk_down », « walk_left »...
##
## Les figures du village du lot 1 (l'ombiasy, l'épicier) n'ont pas encore de planche : elles
## n'ont qu'un dessin par direction. Elles deviennent une animation « idle » d'une image, et
## tout le reste du jeu les traite comme les autres.
##
## Les passants du lot 4 sont rangés à part, dans characters/crowd/ : leur clé dit aussi le
## dossier (« crowd/city_03 »). Leurs planches ont le même format que celles du lot 3.
##
## Un geste à deux du lot 3 (s'étreindre, se serrer la main) se joue avec perform() : la
## figure prend le temps du geste une autre planche, puis revient à la sienne.
##
## Les adversaires du lot 8b ont leur dossier, foes/<nom>/ : leur fiche (FoeSheet) a le même
## format, avec en plus leurs zones de combat.
##
## Les pieds sont posés sur l'origine du nœud, comme pour le héros : dans un monde trié en Y
## (y_sort), une figure passe devant ou derrière les autres au bon moment.

## Les planches déjà lues, par chemin : dix villageois du même modèle partagent les mêmes
## images au lieu de relire dix fois le fichier.
static var _frames_cache: Dictionary[String, SpriteFrames] = {}
static var _anchor_cache: Dictionary[String, Vector2] = {}
## Les pieds de certaines animations, quand leur case n'a pas la taille des autres (le pilleur
## frappe dans une case de 64 × 64) : par planche, puis par animation (« attack_left »).
static var _animation_anchors: Dictionary[String, Dictionary] = {}
## La distance au sol d'un cycle de marche ou de course (« stride_px » du lot 10c), par
## planche puis par animation (« walk »).
static var _strides: Dictionary[String, Dictionary] = {}
static var _animals: Dictionary = {}

## Les pixels du dessin sont affichés en carrés de 2 × 2, comme tout le jeu.
const DISPLAY_SCALE := 2
const CHARACTERS_DIR := "res://characters/%s/%s"
const ANIMALS_JSON := "res://animals/animals.json"
const ANIMAL_ATLAS := "res://animals/%s_atlas.png"
## Dans le cache des planches, la clé d'un adversaire commence par ce préfixe.
const FOE_PREFIX := "foe:"
## Les planches qui s'ajoutent à celle du lot 3, dans cet ordre (« <clé>_moves.json »...).
const EXTRA_SHEETS: Array[String] = ["_moves", "_combat"]
const DIRECTIONS: Array[StringName] = [&"down", &"left", &"right", &"up"]
## Les animations où l'on est assis ou couché : on n'y fait pas de geste (pas de « parler
## avec les mains » assis, les planches ne l'ont pas). « lie » : Kiady couché ; « laptop » :
## Miantra assise devant son ordinateur (lot 9).
const SEATED_PREFIXES: Array[String] = ["sit", "sleep", "lie", "laptop"]
## Coupe le dessin sous la ligne des pieds (une figure dans l'eau), ou le fait virer à une
## seule couleur un instant (un coup reçu).
const FIGURE_SHADER := preload("res://world/life/figure.gdshader")

## Un personnage (dossier characters/), par exemple « grandma_soa ».
@export var character := ""
## Ou un animal (animals/animals.json), par exemple « zebu_peau1 ».
@export var animal := ""
## Ou un adversaire (foes/<nom>/), par exemple « wild_boar ».
@export var foe := ""
## L'animation et la direction jouées au départ.
@export var action := &"idle"
@export var facing := &"down"

## L'animation à reprendre à la fin du geste en cours (vide : pas de geste en cours).
var _gesture_resume := &""
## Compte la durée du geste en cours. Il appartient à la figure : il s'arrête avec la pause
## du jeu, et disparaît avec elle (changement de scène).
var _gesture_tween: Tween
## De combien de pixels du dessin la figure est enfoncée dans l'eau (0 : sur la terre ferme).
var _sunk := 0
var _anchor := Vector2.ZERO
## Les pieds de la planche, et la planche elle-même (sa clé dans le cache).
var _model_anchor := Vector2.ZERO
var _model_path := ""
## Les images de son modèle, pour y revenir après un geste à deux.
var _model_frames: SpriteFrames
## Vrai pendant un geste à deux (perform) : les autres animations attendent la fin.
var _performing := false
## L'éclat d'un coup reçu, de 1 (tout de la couleur de l'éclat) à 0 (le dessin normal).
var _flash := 0.0
var _flash_color := Palette.CREAM
var _flash_tween: Tween
## Le matériau des effets (eau, éclat), créé à la première utilisation. Sans effet en cours,
## la figure n'en a pas : elle se dessine comme une image ordinaire.
var _effects: ShaderMaterial


func _ready() -> void:
	centered = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	scale = Vector2.ONE * DISPLAY_SCALE
	if not foe.is_empty():
		show_foe(foe)
		return
	var key := animal if character.is_empty() else character
	if not key.is_empty():
		show_model(key, not character.is_empty())


## Change de modèle (personnage ou animal) et rejoue l'animation en cours.
func show_model(key: String, is_character: bool) -> void:
	if is_character:
		character = key
	else:
		animal = key
	_use_model(character_frames(key) if is_character else animal_frames(key), _path_for(key, is_character))


## Prend le modèle d'un adversaire (lot 8b) et rejoue l'animation en cours.
func show_foe(key: String) -> void:
	foe = key
	_use_model(foe_frames(key), FOE_PREFIX + key)


func _use_model(frames: SpriteFrames, path: String) -> void:
	sprite_frames = frames
	_model_frames = frames
	_performing = false
	_model_path = path
	_model_anchor = _anchor_cache.get(path, Vector2.ZERO)
	_anchor = _model_anchor
	_place_feet()
	act(action, facing)


## Joue une animation dans une direction : act(&"walk", &"left"). Rejouer l'animation en
## cours ne la fait pas repartir du début : on peut l'appeler à chaque image.
func act(new_action: StringName, new_facing: StringName = facing) -> void:
	_gesture_resume = &""
	_play(new_action, new_facing)


## Se tourne sans changer ce qu'on fait (on peut parler ou rester assis en se tournant). Le
## geste garde son temps : se tourner ne le fait pas repartir du début.
func turn(new_facing: StringName) -> void:
	var was := animation
	var at_frame := frame
	var progress := frame_progress
	_play(action, new_facing)
	if animation != was and at_frame < sprite_frames.get_frame_count(animation):
		set_frame_and_progress(at_frame, progress)


## Un geste de quelques secondes (parler, saluer...), puis on reprend ce qu'on faisait.
## Sans effet si le modèle n'a pas ce geste, ou si on est assis.
func gesture(gesture_action: StringName, duration: float) -> void:
	if not can(gesture_action) or is_seated():
		return
	var resume := action if _gesture_resume.is_empty() else _gesture_resume
	_play(gesture_action, facing)
	_gesture_resume = resume
	# Un nouveau geste remplace la fin prévue de l'ancien.
	if _gesture_tween != null:
		_gesture_tween.kill()
	_gesture_tween = create_tween()
	_gesture_tween.tween_interval(duration)
	_gesture_tween.tween_callback(_end_gesture)


## Un geste à deux (Pairs) : la figure joue une autre planche que la sienne, une seule fois,
## et garde la dernière image jusqu'à end_performance(). Pendant ce temps, les demandes
## d'animation (act, turn) sont retenues : elles reprendront à la fin.
func perform(frames: SpriteFrames, animation_name: StringName) -> void:
	if _gesture_tween != null:
		_gesture_tween.kill()
	_gesture_resume = &""
	_performing = true
	sprite_frames = frames
	play(animation_name)


## Fin du geste à deux : retour à sa propre planche, et à ce qu'on lui a demandé entre-temps.
func end_performance() -> void:
	if not _performing:
		return
	_performing = false
	sprite_frames = _model_frames
	var animation_name := StringName("%s_%s" % [action, facing])
	if sprite_frames != null and sprite_frames.has_animation(animation_name):
		play(animation_name)


## Vrai pendant un geste à deux.
func is_performing() -> bool:
	return _performing


## Fin du geste : on reprend ce qu'on faisait, sauf si une autre animation (act) l'a déjà
## remplacé entre-temps.
func _end_gesture() -> void:
	if not _gesture_resume.is_empty():
		act(_gesture_resume)


## Vrai si la figure a un modèle (un personnage ou un animal) : sans lui, elle ne dessine rien.
func has_model() -> bool:
	return _model_frames != null


## Le corps animé d'un nœud (son enfant « Figure »), ou null s'il n'en a pas ou si ce corps
## est vide (un objet du monde dessiné par une image fixe garde une Figure vide).
static func of(owner_node: Node) -> Figure:
	var figure := owner_node.get_node_or_null(^"Figure") as Figure
	return figure if figure != null and figure.has_model() else null


## Vrai pendant un geste.
func is_gesturing() -> bool:
	return not _gesture_resume.is_empty()


## Vrai si la figure est assise ou couchée.
func is_seated() -> bool:
	for prefix: String in SEATED_PREFIXES:
		if String(action).begins_with(prefix):
			return true
	return false


## Vrai si ce modèle sait jouer cette animation (les enfants ont « peekaboo », pas les
## adultes ; les zébus « graze », pas les oiseaux).
func can(new_action: StringName) -> bool:
	return _model_frames != null and _model_frames.has_animation(StringName("%s_down" % new_action))


## Enfonce la figure de quelques pixels du dessin (dans l'eau jusqu'aux chevilles) : le corps
## descend d'autant, et ce qui passe sous la surface n'est pas dessiné. 0 : hors de l'eau.
func sink(depth: int) -> void:
	_sunk = depth
	_update_effects()
	_place_feet()


## Un coup reçu : le dessin vire un instant à une seule couleur (crème par défaut), puis
## revient. C'est ce qui fait « sentir » le choc.
func flash(color: Color = Palette.CREAM, duration: float = 0.12) -> void:
	_flash_color = color
	if _flash_tween != null:
		_flash_tween.kill()
	_set_flash(1.0)
	_flash_tween = create_tween()
	_flash_tween.tween_method(_set_flash, 1.0, 0.0, duration).set_ease(Tween.EASE_IN)


## Vrai pendant l'éclat d'un coup reçu.
func is_flashing() -> bool:
	return _flash > 0.0


func _set_flash(amount: float) -> void:
	_flash = amount
	_update_effects()


## Un seul matériau pour les deux effets ; aucun quand rien n'est en cours.
func _update_effects() -> void:
	if _sunk == 0 and _flash <= 0.0:
		material = null
		return
	if _effects == null:
		_effects = ShaderMaterial.new()
		_effects.shader = FIGURE_SHADER
	_effects.set_shader_parameter(&"wade", _sunk > 0)
	_effects.set_shader_parameter(&"flash", _flash)
	_effects.set_shader_parameter(&"flash_color", _flash_color)
	material = _effects


## De combien de pixels du dessin la figure est enfoncée.
func sunk_depth() -> int:
	return _sunk


## La direction (« down », « left »...) la plus proche d'un mouvement ou d'un regard. L'axe
## le plus fort l'emporte : en diagonale, c'est le mouvement principal qui décide.
static func facing_of(direction: Vector2) -> StringName:
	if absf(direction.x) > absf(direction.y):
		return &"right" if direction.x > 0.0 else &"left"
	return &"down" if direction.y > 0.0 else &"up"


## Les animations d'un personnage : la planche du lot 3 s'il en a une, sinon ses quatre
## dessins fixes du lot 1. Le héros a en plus ses planches de mouvements (lot 10c,
## « <clé>_moves.json » : elles remplacent sa marche, sa course et sa respiration du lot 3) et
## de combat (lot 8a, « <clé>_combat.json ») : elles s'ajoutent dans cet ordre.
static func character_frames(key: String) -> SpriteFrames:
	var path := _path_for(key, true)
	if not _frames_cache.has(path):
		# La clé peut contenir un dossier (« crowd/city_03 ») : les fichiers portent son nom seul.
		var json_path := CHARACTERS_DIR % [key, key.get_file() + "_animations.json"]
		if FileAccess.file_exists(json_path):
			var atlas: Texture2D = load(CHARACTERS_DIR % [key, key.get_file() + "_atlas.png"])
			var data := _read_json(json_path)
			var extra_atlases := {}
			for suffix: String in EXTRA_SHEETS:
				var extra_path := CHARACTERS_DIR % [key, key.get_file() + suffix + ".json"]
				if not FileAccess.file_exists(extra_path):
					continue
				var extra := _read_json(extra_path)
				var animations: Dictionary = (data.get("animations", {}) as Dictionary).duplicate()
				# overwrite : une animation du même nom remplace celle du lot 3.
				animations.merge(extra.get("animations", {}) as Dictionary, true)
				data["animations"] = animations
				var sheets: Dictionary = extra.get("atlases", {})
				for sheet: String in sheets:
					extra_atlases[sheet] = load(CHARACTERS_DIR % [key, String(sheets[sheet])])
			_store(path, atlas, data, extra_atlases)
		else:
			_store_still(path, key)
	return _frames_cache[path]


## La vitesse (pixels du monde par seconde) à laquelle cette animation, jouée à sa cadence, fait
## avancer le corps sans que les pieds glissent : la planche dit la distance au sol d'un cycle
## (« stride_px », en pixels du dessin). 0 si elle ne le dit pas.
func natural_speed(action_name: StringName, direction: StringName = facing) -> float:
	var strides: Dictionary = _strides.get(_model_path, {})
	var animation_name := StringName("%s_%s" % [action_name, direction])
	if not strides.has(action_name) or sprite_frames == null or not sprite_frames.has_animation(animation_name):
		return 0.0
	var cycle := sprite_frames.get_frame_count(animation_name) / sprite_frames.get_animation_speed(animation_name)
	return float(strides[action_name]) * DISPLAY_SCALE / cycle


## Les animations d'un adversaire (lot 8b).
static func foe_frames(key: String) -> SpriteFrames:
	var path := FOE_PREFIX + key
	if not _frames_cache.has(path):
		_store(path, FoeSheet.atlas(key), FoeSheet.data(key), FoeSheet.extra_atlases(key))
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


func _play(new_action: StringName, new_facing: StringName) -> void:
	var animation_name := StringName("%s_%s" % [new_action, new_facing])
	if _performing:
		# Un geste à deux est en cours : on retient la demande pour la fin du geste.
		if _model_frames != null and _model_frames.has_animation(animation_name):
			action = new_action
			facing = new_facing
		return
	if sprite_frames == null or not sprite_frames.has_animation(animation_name):
		push_warning("Figure %s : pas d'animation « %s »" % [name, animation_name])
		return
	action = new_action
	facing = new_facing
	if animation != animation_name or not is_playing():
		play(animation_name)
	_fit_anchor(animation_name)


## Une animation dont la case n'a pas la taille des autres a ses propres pieds : on les pose
## sur l'origine, pour que la figure ne saute pas en changeant d'animation.
func _fit_anchor(animation_name: StringName) -> void:
	var anchors: Dictionary = _animation_anchors.get(_model_path, {})
	var anchor: Vector2 = anchors.get(animation_name, _model_anchor)
	if anchor != _anchor:
		_anchor = anchor
		_place_feet()


## Les pieds (l'ancre) sur l'origine du nœud ; dans l'eau, le corps descend de _sunk pixels.
func _place_feet() -> void:
	offset = -_anchor + Vector2(0.0, _sunk)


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
##
## Une animation peut avoir sa propre taille de case et ses propres pieds (« cell »,
## « anchor »), et être rangée sur une autre planche (« atlas » : une clé de extra_atlases ;
## « main », ou rien, c'est la planche principale).
static func _store(path: String, atlas: Texture2D, data: Dictionary, extra_atlases: Dictionary = {}) -> void:
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	var animations: Dictionary = data.get("animations", {})
	var model_cell := _vector(data.get("cell", [32, 32]))
	# Sans pieds communs, ceux de la première animation (« idle »).
	var first: Dictionary = animations.values()[0] if not animations.is_empty() else {}
	var model_anchor := _vector(data.get("anchor", first.get("anchor", [model_cell.x / 2.0, model_cell.y])))
	_anchor_cache[path] = model_anchor
	var anchors: Dictionary[StringName, Vector2] = {}
	var strides: Dictionary[StringName, float] = {}
	for action_name: String in animations:
		var animation_data: Dictionary = animations[action_name]
		if animation_data.has("stride_px"):
			strides[StringName(action_name)] = float(animation_data["stride_px"])
		var cell := _vector(animation_data.get("cell", data.get("cell", [32, 32])))
		var anchor := _vector(animation_data.get("anchor", [model_anchor.x, model_anchor.y]))
		var sheet: Texture2D = extra_atlases.get(animation_data.get("atlas", "main"), atlas)
		var rows: Dictionary = animation_data.get("rows", {})
		for direction: String in rows:
			var animation_name := StringName("%s_%s" % [action_name, direction])
			frames.add_animation(animation_name)
			frames.set_animation_speed(animation_name, float(animation_data.get("fps", 6)))
			frames.set_animation_loop(animation_name, animation_data.get("loop", true) == true)
			if anchor != model_anchor:
				anchors[animation_name] = anchor
			var row := int(rows[direction])
			for column: int in int(animation_data.get("frames", 1)):
				var image := AtlasTexture.new()
				image.atlas = sheet
				image.region = Rect2(Vector2(column, row) * cell, cell)
				frames.add_frame(animation_name, image)
	_frames_cache[path] = frames
	_animation_anchors[path] = anchors
	_strides[path] = strides


## Un couple [x, y] d'un JSON, en Vector2.
static func _vector(values: Variant) -> Vector2:
	var pair: Array = values
	return Vector2(float(pair[0]), float(pair[1]))


## Un personnage du lot 1 sans planche : une animation « idle » d'une image par direction.
static func _store_still(path: String, key: String) -> void:
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	for direction: StringName in DIRECTIONS:
		var image_path := CHARACTERS_DIR % [key, "%s_%s.png" % [key.get_file(), direction]]
		if not ResourceLoader.exists(image_path):
			push_error("Personnage inconnu : « %s » (ni planche, ni %s)" % [key, image_path])
			continue
		var animation_name := StringName("idle_%s" % direction)
		frames.add_animation(animation_name)
		frames.add_frame(animation_name, load(image_path) as Texture2D)
	_anchor_cache[path] = PixelArt.FOOT_ANCHOR
	_frames_cache[path] = frames
