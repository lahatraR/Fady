class_name BattleSite
extends Node2D
## Un lieu de combat du lot 8b (la clairière du bois sacré, la berge de la rivière), monté dans
## la carte, à l'écart du village : on y entre par un passage (SitePassage), et la caméra ne
## montre plus que lui. Le monde ne change pas de scène : l'horloge, le HUD, les quêtes
## continuent comme ailleurs.
##
## Il se construit à partir de world/sites/layout.json :
## - le sol (le calque du fond) sous tout le reste, les feuillages du premier plan par-dessus ;
## - chaque décor à part (l'arbre, les buissons, les rochers...), trié en profondeur avec les
##   combattants : on passe derrière l'arbre, devant le rocher ;
## - les bords de ce qui se parcourt (la clairière, la rive), et les décors qui arrêtent ;
## - les lucioles, la nuit : un calque à part, que la teinte de la nuit n'assombrit pas.
##
## Le jour, la nuit et le « monde en colère » sont rendus comme dans le reste de la carte (la
## teinte de l'horloge, les effets d'écran du tody) : le lieu garde ses dessins de jour.

## Le joueur veut repartir par le passage du lieu.
signal exit_requested

const LAYOUT := "res://world/sites/layout.json"
const LAYER := "res://world/sites/%s/%s_day_%s.png"
const LIGHTS := "res://world/sites/%s/%s_night_lights.png"
const PROP := "res://world/sites/props/prop_%s.png"
const PROPS_DATA := "res://world/sites/sites.json"
const SPOT_SCENE := preload("res://world/prologue/spot.tscn")
## La taille d'un lieu, en pixels du monde : un écran.
const SIZE := Vector2(1152, 648)
## Les feuillages du premier plan passent devant les combattants (et les noms, les « E »
## restent devant tout : Interactable.LABEL_Z_INDEX).
const FRONT_Z := 5
## Le nombre de côtés du bord d'une clairière ronde.
const ELLIPSE_SIDES := 40

## Le lieu, dans layout.json : « sacred_grove » ou « riverbank ».
@export var site := ""
## L'horloge du monde : les lucioles s'allument la nuit.
@export var clock: WorldClock

## Le nom du lieu (« Clairière du bois sacré »).
var display_name := ""
## Les buissons du lieu (les cachettes du kalanoro), dans l'ordre du fichier.
var bushes: Array[AnimatedSprite2D] = []

var _layout: Dictionary = {}
var _lights: CanvasLayer
var _exit: Interactable


func _ready() -> void:
	y_sort_enabled = true
	_layout = _read(LAYOUT).get(site, {})
	if _layout.is_empty():
		push_error("Lieu inconnu dans %s : « %s »" % [LAYOUT, site])
		return
	display_name = str(_layout.get("name", site))
	_add_layer("bg", -1)
	_add_layer("fg", FRONT_Z)
	_add_props()
	_add_walls()
	_add_lights()
	_add_exit()


## Le rectangle du lieu dans le monde (pour la caméra).
func bounds() -> Rect2:
	return Rect2(global_position, SIZE)


## Où le héros arrive dans le lieu, dans le monde.
func arrival_point() -> Vector2:
	return to_global(_point(_layout.get("arrive", [SIZE.x / 2.0, SIZE.y / 2.0])))


## Vrai si ce point du monde est dans le lieu.
func contains(world_point: Vector2) -> bool:
	return bounds().has_point(world_point)


# --- La construction ------------------------------------------------------------------------


func _add_layer(layer: String, z: int) -> void:
	var sprite := Sprite2D.new()
	sprite.name = layer.capitalize()
	sprite.texture = load(LAYER % [site, site, layer]) as Texture2D
	sprite.centered = false
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.z_index = z
	add_child(sprite)


func _add_props() -> void:
	var props_data: Dictionary = _read(PROPS_DATA).get("props", {})
	var middle := load(LAYER % [site, site, "mid"]) as Texture2D
	for prop: Dictionary in _layout.get("props", []):
		var kind := str(prop.get("kind", ""))
		var feet := _point(prop.get("feet", [0, 0]))
		var node: Node2D
		if kind == "crop":
			node = _crop(middle, prop, feet)
		else:
			node = _prop(kind, props_data.get(kind, {}), feet)
		node.name = str(prop.get("what", kind)).capitalize().replace(" ", "")
		add_child(node, true)
		if kind == "bush":
			bushes.append(node as AnimatedSprite2D)


## Un morceau du calque du milieu (l'arbre sacré, la pirogue), les pieds sur feet.
func _crop(middle: Texture2D, prop: Dictionary, feet: Vector2) -> Sprite2D:
	var rect: Array = prop.get("rect", [0, 0, 1, 1])
	var region := Rect2(float(rect[0]), float(rect[1]), float(rect[2]), float(rect[3]))
	var sprite := Sprite2D.new()
	sprite.texture = middle
	sprite.region_enabled = true
	sprite.region_rect = region
	sprite.centered = false
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.position = feet
	sprite.offset = region.position - feet
	return sprite


## Un décor de props/ (dessiné à 1 pour 1, affiché ×2), animé s'il a plusieurs images.
func _prop(kind: String, data: Dictionary, feet: Vector2) -> Node2D:
	var size := _point(data.get("size", [16, 16]))
	var anchor := _point(data.get("anchor", [size.x / 2.0, size.y]))
	var strip := load(PROP % kind) as Texture2D
	var frame_count := int(data.get("frames", 1))
	var sprite := AnimatedSprite2D.new()
	var frames := SpriteFrames.new()
	# Un décor immobile a une cadence « null » dans le fichier.
	var fps: Variant = data.get("fps")
	frames.set_animation_speed(&"default", 4.0 if fps == null else float(fps))
	for column: int in frame_count:
		var image := AtlasTexture.new()
		image.atlas = strip
		image.region = Rect2(Vector2(column * size.x, 0.0), size)
		frames.add_frame(&"default", image)
	sprite.sprite_frames = frames
	sprite.centered = false
	sprite.offset = -anchor
	sprite.scale = Vector2.ONE * Figure.DISPLAY_SCALE
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.position = feet
	if frame_count > 1:
		# Chacun à son rythme : deux buissons ne remuent pas ensemble.
		sprite.play(&"default")
		sprite.frame = randi() % frame_count
	return sprite


## Les bords : on reste dans la clairière (ou sur la rive), et l'on bute sur les décors qui
## arrêtent (l'arbre, les rochers, le tronc couché).
func _add_walls() -> void:
	var walls := StaticBody2D.new()
	walls.name = "Walls"
	var edge := CollisionPolygon2D.new()
	# En « segments », le contour est une clôture : on se déplace dedans, on ne la franchit pas.
	edge.build_mode = CollisionPolygon2D.BUILD_SEGMENTS
	var outline := PackedVector2Array()
	if _layout.has("walk_ellipse"):
		var ellipse: Array = _layout["walk_ellipse"]
		var center := Vector2(float(ellipse[0]), float(ellipse[1]))
		var radii := Vector2(float(ellipse[2]), float(ellipse[3]))
		for i: int in ELLIPSE_SIDES + 1:
			var angle := TAU * i / ELLIPSE_SIDES
			outline.append(center + Vector2(cos(angle), sin(angle)) * radii)
	else:
		for point: Array in _layout.get("walk_polygon", []):
			outline.append(_point(point))
		if not outline.is_empty():
			outline.append(outline[0])
	edge.polygon = outline
	walls.add_child(edge)
	for prop: Dictionary in _layout.get("props", []):
		if not prop.has("block"):
			continue
		var size := _point(prop["block"])
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = size
		shape.shape = rect
		shape.position = _point(prop["feet"]) - Vector2(0.0, size.y / 2.0)
		walls.add_child(shape)
	add_child(walls)


## Les lucioles de la nuit, sur un calque à part : la teinte bleue de la nuit ne les éteint pas.
## Le calque suit la caméra comme le monde (follow_viewport).
func _add_lights() -> void:
	var path := LIGHTS % [site, site]
	if not ResourceLoader.exists(path):
		return
	_lights = CanvasLayer.new()
	_lights.name = "Lights"
	_lights.follow_viewport_enabled = true
	var sprite := Sprite2D.new()
	sprite.texture = load(path) as Texture2D
	sprite.centered = false
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.position = global_position
	_lights.add_child(sprite)
	add_child(_lights)
	_lights.visible = false


## Les lucioles suivent l'horloge (la nuit qui tombe, ou un chapitre repris de nuit).
func _process(_delta: float) -> void:
	if _lights != null:
		_lights.visible = clock != null and clock.is_night


## Le passage pour repartir : « E : ... », à l'endroit d'où l'on est venu.
func _add_exit() -> void:
	_exit = SPOT_SCENE.instantiate() as Interactable
	_exit.name = "Exit"
	_exit.prompt = GameText.SITE_LEAVE
	_exit.position = _point(_layout.get("exit", [0, 0]))
	# Le passage est au bord bas du lieu : son « E » s'écrit au-dessus, pas sous les touches.
	var prompt := _exit.get_node(^"Prompt") as Control
	prompt.position.y = -prompt.size.y - 40.0
	_exit.interacted.connect(func(_player: Player) -> void: exit_requested.emit())
	add_child(_exit)


static func _point(values: Variant) -> Vector2:
	var pair: Array = values
	return Vector2(float(pair[0]), float(pair[1]))


static func _read(path: String) -> Dictionary:
	var errors: Array[String] = []
	var reader := DataReader.from_json_file(path, errors)
	DataReader.report(errors, path)
	return {} if reader == null else reader.raw()
