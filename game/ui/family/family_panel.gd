class_name FamilyPanel
extends Control
## L'écran « La famille » (lot 7, maquette screen_family) : l'arbre de la famille du héros.
## Il se remplit à mesure qu'on retrouve chacun (Campaign.find_relative : en le saluant à
## l'arrivée au village, en lui parlant pendant le chapitre). Les autres restent des
## silhouettes, « ? ».
##
## Dadabe et le père sont des photos : on les connaît dès le début, on ne les retrouvera
## pas. Le héros a le cadre doré. Les pointillés : un lien supposé, à confirmer.
##
## Il s'ouvre depuis le menu pause, qui met le monde en pause ; Échap ou « Revenir » le
## referme.

## Le joueur referme l'écran.
signal closed

const FRAME_FILE := "res://ui/fady/family/portrait_frame_%s.png"
const UNKNOWN_FACE := preload("res://ui/fady/family/face_unknown.png")
const NAME_FONT := preload("res://ui/fady/fonts/AlegreyaSans-Bold.ttf")
## Le visage du héros.
const HERO := "hero_m"
## Un cadre (104 × 104) et le visage qu'il entoure (96 × 96, au bord de 4 pixels).
const FRAME_SIZE := 104.0
const FACE_INSET := 4.0
## Le nom sous le cadre : plus large que le cadre (« Nenitoa Voahangy »).
const NAME_WIDTH := 160.0
const NAME_SIZE := 15
## Épaisseur des traits de l'arbre ; longueur des pointillés.
const LINK_WIDTH := 3.0
const DASH := 5.0
## À l'ouverture, les cadres apparaissent l'un après l'autre (délai entre deux, en secondes).
const STAGGER := 0.03

## Les places de l'arbre, d'après la maquette (en pixels d'un écran 1152 × 648) : qui, et
## où (le milieu du haut de son cadre). « known » : connu dès le début ; « frame » : le
## cadre quand on le connaît (found par défaut) ; « face » : un autre visage que le sien.
const SLOTS: Array[Dictionary] = [
	{"key": "great_uncle", "at": Vector2(300, 60)},
	{"key": "grandpa_ranaivo_photo", "at": Vector2(520, 60), "known": true, "frame": "photo"},
	{"key": "grandma_soa", "at": Vector2(680, 60)},
	{"key": "uncle_haja", "at": Vector2(240, 200)},
	{"key": "father", "at": Vector2(420, 200), "known": true, "frame": "photo", "face": "father_old_photo"},
	{"key": "mother", "at": Vector2(560, 200)},
	{"key": "aunt_voahangy", "at": Vector2(760, 200)},
	{"key": "aunt_lalao", "at": Vector2(940, 200)},
	{"key": "brother_mamy", "at": Vector2(300, 344)},
	{"key": "sister_nirina", "at": Vector2(440, 344)},
	{"key": HERO, "at": Vector2(580, 344), "known": true, "frame": "current"},
	{"key": "cousin_fara", "at": Vector2(760, 344)},
	{"key": "cousin_toky", "at": Vector2(940, 344)},
	{"key": "niece_kanto", "at": Vector2(300, 488)},
	{"key": "nephew_tsiry", "at": Vector2(440, 488)},
	{"key": "baby_ony", "at": Vector2(580, 488)},
]

## Les traits de l'arbre (lignes brisées), d'après la maquette. « supposed » : en pointillés.
const LINKS: Array[Dictionary] = [
	# L'Ancien est le frère de Dadabe.
	{"points": [Vector2(300, 60), Vector2(300, 48), Vector2(520, 48), Vector2(520, 60)]},
	# Dadabe et Bebe Soa, et leurs enfants : Haja, le père, Voahangy, Lalao.
	{"points": [Vector2(572, 112), Vector2(628, 112)]},
	{"points": [Vector2(600, 112), Vector2(600, 192)]},
	{"points": [Vector2(240, 200), Vector2(240, 192), Vector2(940, 192), Vector2(940, 200)]},
	{"points": [Vector2(420, 192), Vector2(420, 200)]},
	{"points": [Vector2(760, 192), Vector2(760, 200)]},
	# Le père et la mère, et leurs enfants : Mamy, Nirina, le héros.
	{"points": [Vector2(472, 252), Vector2(508, 252)]},
	{"points": [Vector2(490, 252), Vector2(490, 334)]},
	{"points": [Vector2(300, 344), Vector2(300, 334), Vector2(580, 334), Vector2(580, 344)]},
	{"points": [Vector2(440, 334), Vector2(440, 344)]},
	# Fara serait la fille de Voahangy, Toky le fils de Lalao.
	{"points": [Vector2(760, 330), Vector2(760, 344)], "supposed": true},
	{"points": [Vector2(940, 330), Vector2(940, 344)], "supposed": true},
	# Les enfants de Nirina : Kanto, Tsiry, Ony.
	{"points": [Vector2(440, 474), Vector2(440, 480)]},
	{"points": [Vector2(300, 488), Vector2(300, 480), Vector2(580, 480), Vector2(580, 488)]},
]

@onready var _page: Control = %Page
@onready var _links: Control = %Links
@onready var _slots: Control = %Slots
@onready var _count: Label = %Count
@onready var _close_button: Button = %CloseButton


func _ready() -> void:
	# Il s'ouvre pendant la pause du menu : il doit, lui, continuer à vivre.
	process_mode = Node.PROCESS_MODE_ALWAYS
	(%Title as Label).text = GameText.FAMILY_TITLE
	(%Note as Label).text = GameText.FAMILY_NOTE
	_close_button.text = GameText.FAMILY_CLOSE
	_close_button.pressed.connect(close)
	_links.draw.connect(_draw_links)
	hide()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		# D'abord : fermer peut faire quitter la scène (voir HelpPanel).
		get_viewport().set_input_as_handled()
		close()


## Ouvre l'arbre, tel qu'il est maintenant.
func open() -> void:
	_build()
	show()
	UiAnim.pop_in(_page)
	Sfx.play(&"ui_open")
	_close_button.grab_focus()


func close() -> void:
	hide()
	Sfx.play(&"ui_close")
	closed.emit()


## Vrai si cette personne a sa photo dans l'arbre (connue dès le début, ou retrouvée).
static func is_found(slot: Dictionary) -> bool:
	return slot.get("known", false) or Campaign.has_found(str(slot["key"]))


## Combien de places sont remplies.
static func found_count() -> int:
	var count := 0
	for slot: Dictionary in SLOTS:
		if is_found(slot):
			count += 1
	return count


## Ce qui est écrit sous chaque cadre, dans l'ordre de SLOTS (pour les tests).
func names() -> Array[String]:
	var result: Array[String] = []
	for slot: Control in _slots.get_children():
		result.append((slot.get_node(^"Name") as Label).text)
	return result


func _build() -> void:
	for old: Node in _slots.get_children():
		_slots.remove_child(old)
		old.queue_free()
	for index: int in SLOTS.size():
		var slot := _make_slot(SLOTS[index])
		_slots.add_child(slot)
		# Les cadres apparaissent l'un après l'autre, du haut de l'arbre vers le bas.
		slot.modulate.a = 0.0
		create_tween().tween_property(slot, "modulate:a", 1.0, 0.2).set_delay(STAGGER * index)
	_count.text = GameText.FAMILY_COUNT % [found_count(), SLOTS.size()]
	_links.queue_redraw()


func _make_slot(slot: Dictionary) -> Control:
	var found := is_found(slot)
	var key := str(slot["key"])
	var at: Vector2 = slot["at"]
	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.position = at - Vector2(FRAME_SIZE / 2.0, 0.0)
	root.size = Vector2.ONE * FRAME_SIZE
	var face := TextureRect.new()
	face.name = "Face"
	face.texture = Portraits.of(str(slot.get("face", key))) if found else UNKNOWN_FACE
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.position = Vector2.ONE * FACE_INSET
	face.size = Vector2.ONE * (FRAME_SIZE - 2.0 * FACE_INSET)
	root.add_child(face)
	var frame := TextureRect.new()
	frame.name = "Frame"
	frame.texture = load(FRAME_FILE % (str(slot.get("frame", "found")) if found else "unknown")) as Texture2D
	frame.size = Vector2.ONE * FRAME_SIZE
	root.add_child(frame)
	var label := Label.new()
	label.name = "Name"
	label.text = GameText.person(key) if found else GameText.FAMILY_UNKNOWN
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_override(&"font", NAME_FONT)
	label.add_theme_font_size_override(&"font_size", NAME_SIZE)
	label.add_theme_color_override(&"font_color", Palette.INK)
	label.add_theme_constant_override(&"outline_size", 0)
	label.position = Vector2((FRAME_SIZE - NAME_WIDTH) / 2.0, FRAME_SIZE + 1.0)
	label.size = Vector2(NAME_WIDTH, 22.0)
	root.add_child(label)
	for picture: TextureRect in [face, frame]:
		picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return root


func _draw_links() -> void:
	for link: Dictionary in LINKS:
		var points := PackedVector2Array(link["points"])
		if link.get("supposed", false):
			for index: int in points.size() - 1:
				_links.draw_dashed_line(points[index], points[index + 1], Palette.LATERITE, LINK_WIDTH, DASH)
		else:
			_links.draw_polyline(points, Palette.LATERITE, LINK_WIDTH)
