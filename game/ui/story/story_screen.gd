class_name StoryScreen
extends Control
## L'histoire de FADY, une carte après l'autre : les images apparaissent, puis le texte
## s'écrit au rythme d'une voix qui raconte. La musique du conte, elle, est lancée par l'écran
## titre. La dernière carte montre le titre du jeu.
##
## Espace, Entrée ou clic : finir la phrase, puis passer à la carte suivante.
## Échap : passer toute l'histoire.
##
## Les textes sont dans GameText.STORY ; ici, seulement la mise en scène.

## L'histoire est finie (lue jusqu'au bout, ou passée).
signal finished

## Les images de chaque carte, dans l'ordre de GameText.STORY.
const IMAGES := [
	["res://art/places/props/prop_family_house.png", "res://characters/hero_m_abroad/hero_m_abroad_down.png"],
	["res://characters/great_uncle/great_uncle_down.png", "res://art/places/props/prop_tomb_on_hill.png"],
	["res://art/objects/altar.png", "res://art/characters/lemur.png", "res://art/icons/icon_night.png"],
	["res://art/objects/field.png", "res://art/characters/fosa.png"],
	["res://characters/hero_m_abroad/hero_m_abroad_down.png"],
	["res://characters/great_uncle/great_uncle_down.png", "res://characters/ombiasy/ombiasy_down.png", "res://art/icons/icon_seeds.png"],
	["res://art/objects/tree_giant.png"],
]
## Hauteur des images à l'écran. Le pixel art est agrandi d'un nombre ENTIER de fois (6 fois
## pour un dessin de 32 pixels) : sinon certains pixels seraient plus gros que d'autres.
const IMAGE_HEIGHT := 192
## Vitesse d'écriture du texte : celle d'une voix calme qui raconte.
const CHARACTERS_PER_SECOND := 36.0
## Durées des fondus, en secondes.
const CARD_FADE_OUT := 0.35
const IMAGE_FADE_IN := 0.6
## Délai entre deux images d'une même carte : elles arrivent l'une après l'autre.
const IMAGE_STAGGER := 0.25
const TITLE_FADE_IN := 1.6

@onready var _card: Control = %Card
@onready var _images: HBoxContainer = %Images
@onready var _text: Label = %Text
@onready var _title_card: Control = %TitleCard
@onready var _title: Label = %Title
@onready var _tagline: Label = %Tagline
@onready var _hint: Label = %Hint

## La carte affichée : de 0 à GameText.STORY.size() - 1, puis la carte du titre.
var _index := -1
## Vrai tant que la carte s'écrit : un appui la termine au lieu de passer à la suivante.
var _revealing := false
## Vrai pendant que la carte précédente s'efface : la nouvelle n'est pas encore remplie.
var _card_pending := false
var _tween: Tween


func _ready() -> void:
	assert(IMAGES.size() == GameText.STORY.size(), "Une liste d'images par carte de GameText.STORY")
	_title.text = GameText.TITLE
	_tagline.text = GameText.TAGLINE
	_hint.text = "%s     ·     %s" % [GameText.STORY_CONTINUE, GameText.STORY_SKIP]
	hide()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	# Le viewport d'abord : finir peut faire quitter la scène (voir HelpPanel).
	var viewport := get_viewport()
	if event.is_action_pressed(&"ui_cancel"):
		_finish()
	elif event.is_action_pressed(&"ui_accept"):
		_advance()
	else:
		return
	viewport.set_input_as_handled()


## Un clic n'importe où sur l'écran fait comme Espace. (Les clics passent par _gui_input :
## l'écran est un Control qui les reçoit avant _unhandled_input.)
func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
		_advance()
		accept_event()


## Raconte l'histoire depuis le début.
func play() -> void:
	show()
	_title_card.hide()
	_card.modulate.a = 0.0
	_show_card(0)


## Termine la carte qui s'écrit, ou passe à la suivante si elle est déjà lisible.
func _advance() -> void:
	if _revealing:
		_reveal_now()
	else:
		_show_card(_index + 1)


func _show_card(index: int) -> void:
	_index = index
	if _index > GameText.STORY.size():
		_finish()
		return
	_kill_tween()
	_revealing = true
	_card_pending = true
	_hint.modulate.a = 0.0
	_tween = create_tween()
	# La carte précédente s'efface, puis la nouvelle se prépare (en coulisse, invisible).
	_tween.tween_property(_card, "modulate:a", 0.0, CARD_FADE_OUT)
	_tween.tween_callback(_fill_card)


## Remplit la carte (images et texte, invisibles), puis la fait apparaître.
func _fill_card() -> void:
	_card_pending = false
	if _index == GameText.STORY.size():
		_show_title_card()
		return
	for old: Node in _images.get_children():
		_images.remove_child(old)
		old.queue_free()
	for path: String in IMAGES[_index]:
		var image := _make_image(load(path) as Texture2D)
		image.modulate.a = 0.0
		_images.add_child(image)
	_text.text = GameText.STORY[_index]
	_text.visible_ratio = 0.0
	_card.modulate.a = 1.0
	_tween = create_tween()
	# Les images arrivent l'une après l'autre (set_parallel + délai : elles se chevauchent)...
	_tween.set_parallel()
	var delay := 0.0
	for image: Control in _images.get_children():
		_tween.tween_property(image, "modulate:a", 1.0, IMAGE_FADE_IN).set_delay(delay)
		delay += IMAGE_STAGGER
	# ... puis le texte s'écrit, lettre après lettre, et l'indication apparaît à la fin.
	_tween.chain().tween_property(_text, "visible_ratio", 1.0, _text.text.length() / CHARACTERS_PER_SECOND)
	_tween.chain().tween_callback(_on_card_revealed)


func _show_title_card() -> void:
	_card.hide()
	_title_card.show()
	_title_card.modulate.a = 0.0
	_tween = create_tween()
	_tween.tween_property(_title_card, "modulate:a", 1.0, TITLE_FADE_IN)
	_tween.tween_callback(_on_card_revealed)


## Termine tout de suite l'apparition de la carte (le joueur lit plus vite que la voix).
func _reveal_now() -> void:
	if _card_pending:
		_fill_card()
	_kill_tween()
	_card.modulate.a = 1.0
	_title_card.modulate.a = 1.0
	for image: Control in _images.get_children():
		image.modulate.a = 1.0
	_text.visible_ratio = 1.0
	_on_card_revealed()


func _on_card_revealed() -> void:
	_revealing = false
	_kill_tween()
	_tween = create_tween()
	_tween.tween_property(_hint, "modulate:a", 1.0, 0.4)


func _finish() -> void:
	_kill_tween()
	hide()
	_card.show()
	finished.emit()


## Une image de pixel art, agrandie d'un nombre entier de fois et sans flou.
func _make_image(texture: Texture2D) -> TextureRect:
	var image := TextureRect.new()
	image.texture = texture
	image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var zoom := maxi(1, floori(float(IMAGE_HEIGHT) / texture.get_height()))
	image.custom_minimum_size = texture.get_size() * zoom
	return image


func _kill_tween() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
