class_name DialoguePanel
extends Control
## Un dialogue avec quelqu'un (lot 7, maquette screen_dialogue) : son visage dans un cadre
## en bois, son nom sur une plaque, ce qu'il dit entre guillemets, ce qu'il fait en dessous,
## et parfois ce que le héros peut répondre.
##
## On l'utilise comme une conversation qu'on attend, réplique par réplique :
##     var answer := await dialogue.speak("Bebe Soa", visage, "« Tonga soa, zafiko. »",
##             "Elle prend ton visage dans ses mains.", ["La serrer dans tes bras", "Baisser les yeux"])
##     ...
##     dialogue.close()
## Les répliques écrites dans GameText ({"who", "mood", "say", "gloss", "do"}) passent par
## say_line(), qui trouve le nom et le visage tout seul.
##
## Le monde continue de vivre derrière (les passants, les bruits) : c'est à la scène de figer
## le héros pendant qu'il parle. Quand le jeu est en pause (menu, aide, Conteur), le
## dialogue attend, lui aussi.
##
## Espace, E, Entrée ou un clic : la phrase s'affiche d'un coup, puis on passe à la suite.
## Avec des réponses : flèches pour choisir, Espace, E ou Entrée pour répondre.

## Le joueur a fini de lire la réplique, ou a choisi une réponse (son rang, -1 sans réponse).
signal answered(choice: int)
## Le dialogue est fermé.
signal closed

## Vitesse d'écriture, en lettres par seconde (comme le Conteur).
const LETTERS_PER_SECOND := 55.0
## Durée d'entrée et de sortie du panneau, en secondes.
const SLIDE_TIME := 0.25

var _typing: Tween
var _slide: Tween
var _choices: Array[Button] = []
var _choice_texts: Array[String] = []

@onready var _panel: Control = %Panel
@onready var _frame: Control = %Frame
@onready var _face: TextureRect = %Face
@onready var _name: Label = %SpeakerName
@onready var _line: Label = %Line
@onready var _narration: Label = %Narration
@onready var _choice_list: VBoxContainer = %Choices
@onready var _next_hint: Label = %NextHint


func _ready() -> void:
	_next_hint.text = GameText.CONTEUR_NEXT
	hide()


## Affiche une réplique et attend que le joueur l'ait lue (ou ait répondu). Renvoie le rang
## de la réponse choisie, ou -1 s'il n'y avait pas de réponse à donner.
## portrait : le visage (null : pas de cadre, seulement le nom). narration : ce que fait la
## personne (en dessous).
func speak(speaker: String, portrait: Texture2D, line: String, narration: String = "", choices: Array[String] = []) -> int:
	_show_panel()
	_name.text = speaker
	_frame.visible = portrait != null
	_face.texture = portrait
	_line.text = line
	_line.visible = not line.is_empty()
	_narration.text = narration
	_narration.visible = not narration.is_empty()
	_set_choices(choices)
	_next_hint.hide()
	# Le texte s'écrit : la réplique, puis ce qu'elle fait.
	_line.visible_ratio = 0.0
	_narration.visible_ratio = 0.0
	if _typing != null:
		_typing.kill()
	_typing = create_tween()
	_typing.tween_property(_line, "visible_ratio", 1.0, _line.text.length() / LETTERS_PER_SECOND)
	_typing.tween_property(_narration, "visible_ratio", 1.0, _narration.text.length() / LETTERS_PER_SECOND)
	_typing.tween_callback(_on_typed)
	var choice: int = await answered
	return choice


## Une réplique écrite dans GameText : qui parle (« who », une clé de GameText.PEOPLE), son
## expression (« mood »), ce qu'il dit (« say »), sa traduction s'il parle malgache
## (« gloss ») et ce qu'il fait (« do »). Renvoie comme speak() le rang de la réponse.
func say_line(line: Dictionary, choices: Array[String] = []) -> int:
	var who := str(line.get("who", ""))
	var mood: StringName = line.get("mood", &"neutral")
	var notes := PackedStringArray()
	if line.has("gloss"):
		notes.append("(%s)" % line["gloss"])
	if line.has("do"):
		notes.append(str(line["do"]))
	var narration := "\n".join(notes)
	var choice: int = await speak(GameText.person(who), Portraits.of(who, mood), str(line.get("say", "")), narration, choices)
	return choice


## Le dialogue est fini : le panneau s'en va.
func close() -> void:
	if not visible:
		return
	if _typing != null:
		_typing.kill()
	_set_choices([])
	if _slide != null:
		_slide.kill()
	_slide = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_slide.tween_property(self, "modulate:a", 0.0, SLIDE_TIME)
	_slide.tween_callback(hide)
	closed.emit()


## Vrai pendant une conversation.
func is_open() -> bool:
	return visible and modulate.a > 0.0


## Ce qui est écrit en ce moment (pour les tests).
func current_line() -> String:
	return _line.text


## Les réponses proposées (pour les tests).
func choice_texts() -> Array[String]:
	return _choice_texts.duplicate()


## Répond comme si le joueur avait choisi (pour les tests).
func choose(index: int) -> void:
	if index >= 0 and index < _choices.size():
		answered.emit(index)


func _input(event: InputEvent) -> void:
	if not visible or not _is_advance(event):
		return
	# Le viewport d'abord : répondre peut faire quitter la scène (voir HelpPanel).
	var viewport := get_viewport()
	if _typing != null and _typing.is_running():
		# Première pression : tout s'affiche d'un coup.
		_typing.kill()
		_line.visible_ratio = 1.0
		_narration.visible_ratio = 1.0
		_on_typed()
	elif _choices.is_empty():
		answered.emit(-1)
	elif event.is_action_pressed(&"interact"):
		# E répond aussi (Espace et Entrée passent par le bouton qui a le focus).
		var focused := viewport.gui_get_focus_owner() as Button
		if focused != null and _choices.has(focused):
			focused.pressed.emit()
	else:
		return
	viewport.set_input_as_handled()


func _is_advance(event: InputEvent) -> bool:
	if event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"interact"):
		return true
	var click := event as InputEventMouseButton
	return click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT and _choices.is_empty()


func _show_panel() -> void:
	if visible and modulate.a == 1.0:
		return
	if _slide != null:
		_slide.kill()
	show()
	modulate.a = 0.0
	_slide = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_slide.tween_property(self, "modulate:a", 1.0, SLIDE_TIME)
	Sfx.play(&"ui_open")


func _on_typed() -> void:
	if _choices.is_empty():
		_next_hint.show()
	else:
		_choice_list.show()
		_choices[0].grab_focus()


func _set_choices(texts: Array[String]) -> void:
	for button: Button in _choices:
		button.queue_free()
	_choices.clear()
	_choice_texts = texts.duplicate()
	_choice_list.hide()
	for index: int in texts.size():
		var button := Button.new()
		button.text = "   " + texts[index]
		button.flat = true
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		# Une réponse, c'est du texte sur le parchemin : en latérite, et à l'encre quand on
		# la choisit (une flèche la désigne).
		button.add_theme_color_override(&"font_color", Palette.LATERITE)
		button.add_theme_color_override(&"font_hover_color", Palette.INK)
		button.add_theme_color_override(&"font_focus_color", Palette.INK)
		button.add_theme_color_override(&"font_pressed_color", Palette.INK)
		button.add_theme_constant_override(&"outline_size", 0)
		button.add_theme_font_size_override(&"font_size", 21)
		for state: StringName in [&"normal", &"hover", &"pressed", &"focus"]:
			button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		button.focus_entered.connect(_mark.bind(button, texts[index], true))
		button.focus_exited.connect(_mark.bind(button, texts[index], false))
		button.mouse_entered.connect(button.grab_focus)
		button.pressed.connect(_on_choice.bind(index))
		_choice_list.add_child(button)
		_choices.append(button)


func _mark(button: Button, text: String, chosen: bool) -> void:
	button.text = ("▸ " if chosen else "   ") + text


func _on_choice(index: int) -> void:
	if _choice_list.visible:
		Sfx.play(&"ui_click")
		answered.emit(index)
