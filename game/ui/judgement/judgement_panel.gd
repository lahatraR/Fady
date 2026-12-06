class_name JudgementPanel
extends PanelContainer
## L'écran du jugement des razana : le joueur coche, parmi ce que contient son carnet, les
## fady qu'il affirme peser sur la forêt, puis prononce son jugement.
##
## Comme les autres écrans, il ne contient aucune règle : il montre le carnet (Notebook), et
## annonce les accusations choisies (accused). La carte les confie au ChapterManager, qui juge.

## Le joueur a prononcé son jugement : ces accusations, dans l'ordre de l'écran.
signal accused(accusations: Array[Accusation])
## Émis quand le joueur repart sans juger.
signal closed

@onready var _intro: Label = %Intro
@onready var _known_list: VBoxContainer = %KnownList
@onready var _suspected_list: VBoxContainer = %SuspectedList
@onready var _counter: Label = %Counter
@onready var _judge_button: Button = %JudgeButton
@onready var _later_button: Button = %LaterButton

## Les cases à cocher et l'accusation que chacune porte, dans le même ordre.
var _boxes: Array[CheckBox] = []
var _accusations: Array[Accusation] = []
## Le nombre de noms que l'Arbre des razana attend.
var _slots := 0


func _ready() -> void:
	_judge_button.pressed.connect(_on_judge_pressed)
	_later_button.pressed.connect(close)
	hide()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		# D'abord : fermer peut faire quitter la scène (voir HelpPanel).
		get_viewport().set_input_as_handled()
		close()


## Ouvre le jugement. Le joueur peut toujours repartir sans juger (« Plus tard », Échap).
func open() -> void:
	var active_fady: Array[FadyDefinition] = FadyEngine.active_fady
	_slots = ChapterRules.accusation_slots(active_fady)
	_intro.text = GameText.JUDGEMENT_INTRO % [_slots, ChapterRules.FALSE_ACCUSATION_TODY]
	_build_choices()
	_refresh_counter()
	show()
	UiAnim.pop_in(self)
	Sfx.play(&"ui_open")
	_judge_button.grab_focus()


func close() -> void:
	hide()
	Sfx.play(&"ui_close")
	closed.emit()


## Une case par fady confirmé, puis une par hypothèse du carnet.
func _build_choices() -> void:
	_clear(_known_list)
	_clear(_suspected_list)
	_boxes.clear()
	_accusations.clear()
	var confirmed: Array[FadyDefinition] = Notebook.confirmed_fady()
	for fady: FadyDefinition in confirmed:
		_add_choice(_known_list, fady.description, Accusation.of_confirmed(fady))
	var hypotheses: Array[FadyPattern] = Notebook.hypotheses
	for pattern: FadyPattern in hypotheses:
		# Une hypothèse qui décrit un fady déjà confirmé ferait doublon avec lui.
		if Notebook.is_hypothesis_confirmed(pattern):
			continue
		_add_choice(_suspected_list, GameText.MAYBE % GameText.describe_pattern(pattern), Accusation.of_hypothesis(pattern))
	for list: VBoxContainer in [_known_list, _suspected_list]:
		if list.get_child_count() == 0:
			var empty := Label.new()
			empty.text = GameText.JUDGEMENT_EMPTY
			empty.add_theme_color_override("font_color", Palette.ASH_GREY)
			list.add_child(empty)


func _add_choice(list: VBoxContainer, text: String, accusation: Accusation) -> void:
	var box := CheckBox.new()
	box.text = text
	box.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.toggled.connect(_on_box_toggled)
	list.add_child(box)
	_boxes.append(box)
	_accusations.append(accusation)


## Les accusations des cases cochées, dans l'ordre de l'écran.
func chosen_accusations() -> Array[Accusation]:
	var chosen: Array[Accusation] = []
	for index: int in _boxes.size():
		if _boxes[index].button_pressed:
			chosen.append(_accusations[index])
	return chosen


func _on_box_toggled(_pressed: bool) -> void:
	_refresh_counter()


## Met le compteur à jour. Une fois le nombre de noms atteint, les autres cases se grisent :
## pour en choisir une autre, il faut d'abord en décocher une.
func _refresh_counter() -> void:
	var count := chosen_accusations().size()
	_counter.text = GameText.JUDGEMENT_COUNTER % [count, _slots]
	for box: CheckBox in _boxes:
		box.disabled = count >= _slots and not box.button_pressed


func _on_judge_pressed() -> void:
	var accusations := chosen_accusations()
	hide()
	# La carte fait juger (ChapterManager), puis montre le verdict. Pas de signal « closed » :
	# le joueur ne reprend la main qu'en quittant le verdict.
	accused.emit(accusations)


## Vide une liste (même méthode que le carnet).
func _clear(box: Container) -> void:
	for child: Node in box.get_children():
		box.remove_child(child)
		child.queue_free()
