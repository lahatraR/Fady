class_name WalletPopup
extends Control
## Le porte-monnaie (lot 7, maquette screen_items) : il s'ouvre un moment chaque fois que
## l'argent change (Campaign.money_changed). Les billets de la somme reçue ou payée tombent
## un à un à côté du porte-monnaie, puis le total s'affiche. Il ne bloque rien.
##
## Il écoute Campaign tout seul : il suffit de le poser dans une interface (le prologue).
## Les billets et les pièces du lot 7 sont stylisés : aucun vrai billet n'est reproduit.

## Les billets et les pièces dessinés (en ariary), du plus gros au plus petit.
const NOTES: Array[int] = [20000, 10000, 5000, 2000, 1000, 500, 200, 100]
const COINS: Array[int] = [50, 20, 10, 5, 2, 1]
const NOTE_FILE := "res://ui/fady/money/note_%d.png"
const COIN_FILE := "res://ui/fady/money/coin_%d.png"
## Au plus autant de billets dessinés : au-delà, le paquet ne grossit plus (la somme écrite,
## elle, reste juste).
const MAX_NOTES := 6
const MAX_COINS := 6
## L'écart entre deux billets du paquet, en pixels.
const NOTE_STEP := Vector2(40.0, 3.0)
## De combien un billet tombe en arrivant, en pixels, et le délai entre deux billets.
const NOTE_DROP := 18.0
const NOTE_DELAY := 0.12
## Combien de temps le porte-monnaie reste ouvert, et sa disparition, en secondes.
const HOLD_TIME := 3.6
const FADE_TIME := 0.5

var _tween: Tween

@onready var _panel: Control = %Panel
@onready var _notes: Control = %Notes
@onready var _coins: HBoxContainer = %Coins
@onready var _change: Label = %Change
@onready var _total: Label = %Total


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	(%Title as Label).text = GameText.WALLET_TITLE
	(%Caption as Label).text = GameText.WALLET_CAPTION
	Campaign.money_changed.connect(present)
	hide()


## Les billets et les pièces qui font cette somme, du plus gros au plus petit
## (37 500 : 20 000, 10 000, 5 000, 2 000, 500).
static func split(amount: int) -> Array[int]:
	var parts: Array[int] = []
	var left := absi(amount)
	for values: Array[int] in [NOTES, COINS]:
		for value: int in values:
			while left >= value:
				parts.append(value)
				left -= value
	return parts


## Ouvre le porte-monnaie : total, ce qu'il contient maintenant ; change, ce qui vient
## d'entrer (positif) ou de sortir (négatif).
func present(total: int, change: int) -> void:
	_change.text = (GameText.MONEY_GAINED if change >= 0 else GameText.MONEY_SPENT) % GameText.ariary(absi(change))
	_total.text = GameText.ariary(total)
	if _tween != null:
		_tween.kill()
	show()
	UiAnim.pop_in(_panel)
	# Le Conteur peut prendre la parole juste après (il met le monde en pause) : le
	# porte-monnaie finit quand même de s'animer et se range.
	_tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_tween.set_parallel()
	_fill(split(change))
	_tween.chain().tween_interval(HOLD_TIME)
	_tween.chain().tween_property(self, "modulate:a", 0.0, FADE_TIME)
	_tween.chain().tween_callback(hide)
	modulate.a = 1.0


## Vrai tant que le porte-monnaie est ouvert.
func is_showing() -> bool:
	return visible


## Ce qui est écrit (pour les tests) : le changement, le total.
func change_text() -> String:
	return _change.text


func total_text() -> String:
	return _total.text


## Combien de billets sont dessinés (pour les tests).
func note_count() -> int:
	return _notes.get_child_count()


## Les billets et les pièces de la somme : les billets tombent en paquet, l'un après l'autre.
func _fill(parts: Array[int]) -> void:
	for holder: Node in [_notes, _coins]:
		for old: Node in holder.get_children():
			holder.remove_child(old)
			old.queue_free()
	var notes := 0
	var coins := 0
	for value: int in parts:
		if NOTES.has(value) and notes < MAX_NOTES:
			var note := _picture(NOTE_FILE % value)
			var place := NOTE_STEP * notes
			note.position = place - Vector2(0.0, NOTE_DROP)
			note.modulate.a = 0.0
			_notes.add_child(note)
			var delay := NOTE_DELAY * notes
			_tween.tween_property(note, "position", place, 0.25).set_delay(delay) \
					.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			_tween.tween_property(note, "modulate:a", 1.0, 0.15).set_delay(delay)
			notes += 1
		elif COINS.has(value) and coins < MAX_COINS:
			_coins.add_child(_picture(COIN_FILE % value))
			coins += 1
	_coins.visible = coins > 0


static func _picture(path: String) -> TextureRect:
	var picture := TextureRect.new()
	picture.texture = load(path) as Texture2D
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return picture
