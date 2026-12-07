class_name Interior
extends Place
## L'intérieur d'une maison (la case de l'ombiasy, la maison de l'ancien). On y entre en
## marchant dans la porte, et on en sort en marchant sur la natte du seuil (Doorway), comme
## dans les RPG classiques.
##
## La pièce est dessinée par le lot 10d (Design/FADY_lot10d_village/source/paint_interiors.py)
## et décrite dans interiors.json, en pixels du dessin depuis son coin haut-gauche :
## - le contour du sol (on marche dedans), ce qui arrête (le lit, la jarre, le coffre) ;
## - les objets posés au milieu (le foyer, la table) : triés en profondeur avec les
##   personnages, on passe derrière eux ;
## - le seuil de sortie, où l'on arrive, où se tient l'habitant.
## La pièce est posée au milieu d'un écran noir.

const DATA := "res://world/interiors/interiors.json"
const ROOM := "res://world/interiors/%s/room_%s.png"
const PROP := "res://world/interiors/%s/prop_%s.png"
## Le noir déborde de l'écran : une fenêtre plus large que l'écran de base ne voit rien au-delà.
const BLACK_MARGIN := 400.0
const BLACK := Color(0.03, 0.024, 0.04)

## La pièce, dans interiors.json : « ombiasy_house » ou « elder_house ».
@export var interior := ""

## Le seuil de sortie (on y marche vers le bas pour sortir).
var exit_door: Doorway

var _data: Dictionary = {}
## Le coin haut-gauche de la pièce dans le lieu (elle est au milieu de l'écran).
var _origin := Vector2.ZERO


func _ready() -> void:
	y_sort_enabled = true
	_data = _read().get(interior, {})
	if _data.is_empty():
		push_error("Intérieur inconnu dans %s : « %s »" % [DATA, interior])
		return
	display_name = str(_data.get("name", interior))
	var room_size := _point(_data.get("size", [0, 0])) * PixelArt.SCALE
	_origin = ((SIZE - room_size) / 2.0 / PixelArt.SCALE).floor() * PixelArt.SCALE
	_add_backdrop()
	_add_room()
	_add_props()
	_add_walls()
	_add_exit()


func arrival_point() -> Vector2:
	return to_global(_room_point(_data.get("arrive", [0, 0])))


## On entre en regardant vers le fond de la pièce.
func arrival_facing() -> Vector2:
	return Vector2.UP


## Où se tient l'habitant de la maison, dans le monde.
func host_point() -> Vector2:
	return to_global(_room_point(_data.get("host", [0, 0])))


## Un point de la pièce (en pixels du dessin), dans le lieu.
func _room_point(values: Variant) -> Vector2:
	return _origin + _point(values) * PixelArt.SCALE


# --- La construction ------------------------------------------------------------------------


func _add_backdrop() -> void:
	var black := ColorRect.new()
	black.name = "Black"
	black.color = BLACK
	black.position = -Vector2.ONE * BLACK_MARGIN
	black.size = SIZE + Vector2.ONE * BLACK_MARGIN * 2.0
	black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	black.z_index = -2
	add_child(black)


func _add_room() -> void:
	var room := Sprite2D.new()
	room.name = "Room"
	room.texture = load(ROOM % [interior, interior]) as Texture2D
	room.centered = false
	room.position = _origin
	room.scale = Vector2.ONE * PixelArt.SCALE
	room.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	room.z_index = -1
	add_child(room)


## Les objets posés au milieu (le foyer, la table), par le milieu de leur bord du bas.
func _add_props() -> void:
	for prop: Dictionary in _data.get("props", []):
		var kind := str(prop.get("image", ""))
		var sprite := Sprite2D.new()
		sprite.name = kind.to_pascal_case()
		PixelArt.setup_sprite(sprite, load(PROP % [interior, kind]) as Texture2D)
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.position = _room_point(prop.get("feet", [0, 0]))
		add_child(sprite)


## Les murs (le contour du sol est une clôture : on marche dedans), les meubles contre les
## murs, et le pied des objets posés au milieu.
func _add_walls() -> void:
	var walls := StaticBody2D.new()
	walls.name = "Walls"
	var edge := CollisionPolygon2D.new()
	edge.build_mode = CollisionPolygon2D.BUILD_SEGMENTS
	var outline := PackedVector2Array()
	for point: Array in _data.get("walk", []):
		outline.append(_room_point(point))
	if not outline.is_empty():
		outline.append(outline[0])
	edge.polygon = outline
	walls.add_child(edge)
	for block: Array in _data.get("blocks", []):
		var top_left := _room_point([block[0], block[1]])
		var size := _point([block[2], block[3]]) * PixelArt.SCALE
		walls.add_child(_box(top_left + size / 2.0, size))
	for prop: Dictionary in _data.get("props", []):
		if prop.has("block"):
			var size := _point(prop["block"]) * PixelArt.SCALE
			walls.add_child(_box(_room_point(prop["feet"]) - Vector2(0.0, size.y / 2.0), size))
	add_child(walls)


## La natte du seuil : on y marche vers le bas pour sortir.
func _add_exit() -> void:
	var rect: Array = _data.get("exit", [0, 0, 1, 1])
	var top_left := _room_point([rect[0], rect[1]])
	var size := _point([rect[2], rect[3]]) * PixelArt.SCALE
	exit_door = Doorway.new()
	exit_door.name = "Exit"
	exit_door.direction = Vector2.DOWN
	exit_door.position = top_left + size / 2.0
	exit_door.set_size(size)
	exit_door.crossed.connect(exit_requested.emit)
	add_child(exit_door)


static func _box(center: Vector2, size: Vector2) -> CollisionShape2D:
	var rect := RectangleShape2D.new()
	rect.size = size
	var shape := CollisionShape2D.new()
	shape.shape = rect
	shape.position = center
	return shape


static func _point(values: Variant) -> Vector2:
	var pair: Array = values
	return Vector2(float(pair[0]), float(pair[1]))


static func _read() -> Dictionary:
	var errors: Array[String] = []
	var reader := DataReader.from_json_file(DATA, errors)
	DataReader.report(errors, DATA)
	return {} if reader == null else reader.raw()
