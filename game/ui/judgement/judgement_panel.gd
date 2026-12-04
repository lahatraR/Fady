class_name JudgementPanel
extends PanelContainer
## L'écran du jugement des razana : le joueur coche, parmi ce que contient son carnet, les
## fady qu'il affirme peser sur la forêt, puis prononce son jugement.
##
## Comme les autres écrans, il ne contient aucune règle : il montre le carnet (Notebook),
## et confie les accusations au RunManager, qui juge et annonce la fin de la partie.

## Émis quand le joueur repart sans juger (possible seulement s'il n'est pas convoqué).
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
## Convoqué à la fin du temps : le joueur ne peut plus repartir sans juger.
var _summoned := false


func _ready() -> void:
	_judge_button.pressed.connect(_on_judge_pressed)
	_later_button.pressed.connect(close)
	hide()


func _unhandled_input(event: InputEvent) -> void:
	if visible and not _summoned and event.is_action_pressed(&"ui_cancel"):
		close()
		get_viewport().set_input_as_handled()


## Ouvre le jugement. summoned : le temps est écoulé, le joueur est convoqué.
func open(summoned: bool) -> void:
	_summoned = summoned
	var active_fady: Array[FadyDefinition] = FadyEngine.active_fady
	_slots = RunRules.accusation_slots(active_fady)
	_intro.text = GameText.JUDGEMENT_INTRO % [_slots, RunRules.FALSE_ACCUSATION_TODY]
	# Un dernier rappel : le hasina gardé est perdu. Sans convocation, il est encore temps
	# de repartir le dépenser (ombiasy, tombeau).
	var hasina: int = TodyManager.hasina
	if hasina > 0:
		_intro.text += "\n" + GameText.JUDGEMENT_HASINA % hasina
	_later_button.visible = not summoned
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
	# Le RunManager juge et annonce la fin de la partie (EventBus.run_ended) : c'est la
	# carte qui affichera l'écran de fin. Pas de signal « closed » : on ne reprend pas la main.
	RunManager.judge(accusations)


## Vide une liste (même méthode que le carnet).
func _clear(box: Container) -> void:
	for child: Node in box.get_children():
		box.remove_child(child)
		child.queue_free()
