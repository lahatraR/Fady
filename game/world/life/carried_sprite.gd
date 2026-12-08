class_name CarriedSprite
extends Sprite2D
## L'objet que porte le héros, tenu au-dessus de sa tête (lot 9) : une offrande, le miel.
##
## Il est posé sur la Figure (son enfant : même agrandissement, même visibilité) et suit le
## haut de la tête, image après image : il monte et descend avec le pas, se baisse quand le
## héros se baisse. Le haut de la tête se lit dans l'image affichée, aux colonnes du milieu,
## une fois par image ; il est ensuite retenu. L'objet rattrape la tête d'un pixel par image
## du jeu : un bâton levé au-dessus de la tête le fait monter en douceur, sans saut.

## Le dessin de chaque objet porté (12 × 12, Design/FADY_lot9_intrigue/).
const ART := "res://art/offerings/carried_%s.png"
## La taille du dessin, en pixels.
const SIZE := 12
## L'écart entre le bas de l'objet et le haut de la tête, en pixels du dessin.
const GAP := 2
## On cherche la tête dans les colonnes à moins de ce nombre de pixels des pieds.
const HEAD_HALF_WIDTH := 4
## La ligne du haut de la tête quand l'image ne se lit pas.
const DEFAULT_HEAD_ROW := 3
## De combien de pixels (du dessin) l'objet peut se déplacer par image du jeu.
const CATCH_UP := 1.0
## La hauteur que prend l'objet au-dessus de la tête, en pixels du monde (pour remonter la
## bulle des pensées du héros quand il porte quelque chose).
const HEIGHT := float((SIZE + GAP) * Figure.DISPLAY_SCALE)

## Le haut de la tête dans chaque image déjà lue, et les planches déjà lues.
static var _head_rows: Dictionary[Texture2D, int] = {}
static var _sheets: Dictionary[Texture2D, Image] = {}

## L'objet porté (sa clé : « honey »), ou vide.
var item: StringName = &"":
	set(value):
		item = value
		_refresh()

var _figure: Figure


func _ready() -> void:
	_figure = get_parent() as Figure
	centered = true
	_refresh()
	if visible:
		position.y = target_y()


func _process(_delta: float) -> void:
	if visible:
		position.y = move_toward(position.y, target_y(), CATCH_UP)


## Où l'objet doit être (son centre, en pixels du dessin de la Figure) pour l'image affichée.
func target_y() -> float:
	if _figure == null:
		return 0.0
	return _figure.offset.y + head_row() - GAP - SIZE / 2.0


## La ligne du haut de la tête dans l'image affichée par la Figure.
func head_row() -> int:
	var frames := _figure.sprite_frames
	if frames == null or not frames.has_animation(_figure.animation):
		return DEFAULT_HEAD_ROW
	var texture := frames.get_frame_texture(_figure.animation, _figure.frame)
	if texture == null:
		return DEFAULT_HEAD_ROW
	if not _head_rows.has(texture):
		_head_rows[texture] = _read_head_row(texture, roundi(-_figure.offset.x))
	return _head_rows[texture]


func _refresh() -> void:
	# Un objet qu'on ne porte pas sur la tête (la corde du zébu, tenue à la main) n'a pas de dessin.
	var path := ART % item
	texture = null if item.is_empty() or not ResourceLoader.exists(path) else load(path) as Texture2D
	visible = texture != null
	if visible and is_inside_tree():
		position.y = target_y()


## La première ligne (en partant du haut) où une colonne proche des pieds n'est pas vide.
static func _read_head_row(texture: Texture2D, feet_x: int) -> int:
	var atlas_texture := texture as AtlasTexture
	var sheet_texture := atlas_texture.atlas if atlas_texture != null else texture
	var region := atlas_texture.region if atlas_texture != null else Rect2(Vector2.ZERO, texture.get_size())
	if not _sheets.has(sheet_texture):
		var image := sheet_texture.get_image()
		if image != null and image.is_compressed():
			image.decompress()
		_sheets[sheet_texture] = image if image != null else Image.new()
	var sheet := _sheets[sheet_texture]
	if sheet.is_empty():
		return DEFAULT_HEAD_ROW
	var left := maxi(feet_x - HEAD_HALF_WIDTH, 0)
	var right := mini(feet_x + HEAD_HALF_WIDTH, int(region.size.x))
	for y: int in int(region.size.y):
		for x: int in range(left, right):
			if sheet.get_pixel(int(region.position.x) + x, int(region.position.y) + y).a > 0.5:
				return y
	return DEFAULT_HEAD_ROW
