class_name Narrator
extends Control
## Le Conteur : une voix qui raconte l'histoire et explique les règles, comme le narrateur
## d'un anime. Il parle en bas de l'écran, dans un bandeau sculpté, entre deux bandes noires
## de cinéma (lot 7, maquette screen_conteur).
##
## Pendant qu'il parle, le monde s'arrête (pause) : le joueur ne perd ni temps ni souffle à
## l'écouter. Espace, E, Entrée ou un clic : la phrase s'affiche d'un coup, puis on passe à
## la suivante. Échap passe tout ce qu'il reste à dire.
##
## Il ne décide pas QUAND parler : c'est NarrationCues qui le lui demande (tell).

## Le Conteur commence à parler : le HUD s'efface pour lui laisser la place.
signal started
## Il a fini (ou le joueur a passé) : le jeu reprend.
signal finished

## Vitesse d'écriture du texte, en lettres par seconde.
const LETTERS_PER_SECOND := 55.0
## Durée d'entrée et de sortie des bandes de cinéma, en secondes.
const SLIDE_TIME := 0.4

var _lines: Array[String] = []
var _index := 0
var _typing: Tween
var _slide: Tween
## Le jeu était-il déjà en pause avant que le Conteur parle ? (On le laisse alors en pause.)
var _was_paused := false

@onready var _top_bar: Control = %TopBar
@onready var _band: Control = %Band
@onready var _name: Label = %SpeakerName
@onready var _text: Label = %Text
@onready var _next_hint: Label = %NextHint
@onready var _skip_hint: Label = %SkipHint
@onready var _title_card: Control = %TitleCard
@onready var _chapter_title: Label = %ChapterTitle
@onready var _chapter_name: Label = %ChapterName


func _ready() -> void:
	# Le Conteur parle pendant la pause qu'il a lui-même demandée.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_name.text = GameText.CONTEUR_NAME
	_next_hint.text = GameText.CONTEUR_NEXT
	_skip_hint.text = GameText.CONTEUR_SKIP
	hide()


## Raconte ces phrases, une à une. title et subtitle : un carton de chapitre au centre de
## l'écran pendant la première phrase (« Chapitre 1 », « La forêt de l'Est »).
func tell(lines: Array[String], title: String = "", subtitle: String = "") -> void:
	if lines.is_empty():
		return
	_lines = lines.duplicate()
	_index = 0
	_was_paused = get_tree().paused
	get_tree().paused = true
	_chapter_title.text = title
	_chapter_name.text = subtitle
	_title_card.visible = not title.is_empty()
	_title_card.modulate.a = 1.0
	show()
	_slide_bars(true)
	Sfx.play(&"ui_open")
	started.emit()
	_show_line()


func is_telling() -> bool:
	return visible


## Le texte affiché en ce moment (pour les tests).
func current_line() -> String:
	return _text.text


func _input(event: InputEvent) -> void:
	# Pendant la sortie des bandes, il n'y a plus rien à dire : on laisse passer.
	if not visible or _lines.is_empty():
		return
	# Le viewport d'abord : finir peut faire quitter la scène (voir HelpPanel).
	var viewport := get_viewport()
	if event.is_action_pressed(&"ui_cancel"):
		_finish()
	elif _is_advance(event):
		_advance()
	else:
		return
	viewport.set_input_as_handled()


func _is_advance(event: InputEvent) -> bool:
	if event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"interact"):
		return true
	var click := event as InputEventMouseButton
	return click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT


## Première pression : la phrase en cours s'affiche en entier. Deuxième : la suivante.
func _advance() -> void:
	if _typing != null and _typing.is_running():
		_typing.kill()
		_text.visible_ratio = 1.0
		_next_hint.show()
		return
	_index += 1
	if _index >= _lines.size():
		_finish()
		return
	# Le carton de chapitre ne reste que le temps de la première phrase.
	if _title_card.visible:
		var fade := create_tween()
		fade.tween_property(_title_card, "modulate:a", 0.0, 0.4)
		fade.tween_callback(_title_card.hide)
	Sfx.play(&"ui_click")
	_show_line()


func _show_line() -> void:
	_text.text = _lines[_index]
	_text.visible_ratio = 0.0
	_next_hint.hide()
	if _typing != null:
		_typing.kill()
	_typing = create_tween()
	_typing.tween_property(_text, "visible_ratio", 1.0, _text.text.length() / LETTERS_PER_SECOND)
	_typing.tween_callback(_next_hint.show)


## Se tait sur-le-champ, sans émettre « finished » : ce qu'il racontait ne compte plus (le
## prologue vient d'être passé). Le jeu reprend comme avant qu'il parle.
func hush() -> void:
	if not visible:
		return
	for tween: Tween in [_typing, _slide]:
		if tween != null:
			tween.kill()
	_lines.clear()
	hide()
	get_tree().paused = _was_paused


func _finish() -> void:
	if _typing != null:
		_typing.kill()
	_lines.clear()
	_slide_bars(false)
	get_tree().paused = _was_paused
	finished.emit()


## Les bandes de cinéma entrent (ou sortent) par le haut et par le bas de l'écran.
func _slide_bars(entering: bool) -> void:
	if _slide != null:
		_slide.kill()
	_slide = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var top_height := _top_bar.size.y
	var band_height := _band.size.y
	if entering:
		_top_bar.position.y = -top_height
		_band.position.y = size.y
		_slide.tween_property(_top_bar, "position:y", 0.0, SLIDE_TIME)
		_slide.tween_property(_band, "position:y", size.y - band_height, SLIDE_TIME)
	else:
		_slide.tween_property(_top_bar, "position:y", -top_height, SLIDE_TIME)
		_slide.tween_property(_band, "position:y", size.y, SLIDE_TIME)
		_slide.tween_property(_title_card, "modulate:a", 0.0, SLIDE_TIME)
		_slide.chain().tween_callback(hide)
