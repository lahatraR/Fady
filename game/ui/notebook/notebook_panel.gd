class_name NotebookPanel
extends PanelContainer
## L'écran du carnet (GDD, section 6) : les fady confirmés, les hypothèses du joueur, les
## indices relevés et les réponses du sikidy du chapitre.
##
## Comme l'écran du sikidy, il ne contient aucune règle : le savoir est dans le Notebook
## (autoload). L'écran affiche, et transmet ce que le joueur note ou efface.

## Émis quand le joueur ferme le carnet.
signal closed

## Couleurs lisibles sur le papier crème du carnet (thème ui/theme/paper_theme.tres).
## Le texte ordinaire, lui, prend la couleur du thème : l'encre de bois.
const CONFIRMED_COLOR := Palette.FOREST_GREEN
const SUSPECTED_COLOR := Palette.LATERITE
const MUTED_COLOR := Palette.ASH_GREY

@onready var _confirmed_list: VBoxContainer = %ConfirmedList
@onready var _hypothesis_list: VBoxContainer = %HypothesisList
@onready var _clue_list: VBoxContainer = %ClueList
@onready var _reading_list: VBoxContainer = %ReadingList
@onready var _act_choice: ChoiceMenu = %ActChoice
@onready var _subject_choice: ChoiceMenu = %SubjectChoice
@onready var _when_choice: ChoiceMenu = %WhenChoice
@onready var _add_button: Button = %AddButton
@onready var _close_button: Button = %CloseButton


func _ready() -> void:
	_act_choice.setup(GameText.VERBS)
	_subject_choice.setup(GameText.SUBJECTS)
	_when_choice.setup(GameText.CIRCUMSTANCES)
	_add_button.pressed.connect(_on_add_pressed)
	_close_button.pressed.connect(close)
	hide()


## _input passe AVANT l'interface : sans ça, quand un menu du carnet a le focus, Godot
## utiliserait Tab pour passer au contrôle suivant, et le carnet ne se refermerait pas.
func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"open_notebook"):
		# D'abord : fermer peut faire quitter la scène (voir HelpPanel).
		get_viewport().set_input_as_handled()
		close()


## Échap, lui, passe d'abord par l'interface : il ferme un menu déroulant ouvert avant
## de fermer le carnet.
func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		# D'abord : fermer peut faire quitter la scène (voir HelpPanel).
		get_viewport().set_input_as_handled()
		close()


func open() -> void:
	_refresh()
	show()
	UiAnim.pop_in(self)
	Sfx.play(&"book_open")
	_act_choice.grab_focus()


func close() -> void:
	hide()
	Sfx.play(&"book_close")
	closed.emit()


func _on_add_pressed() -> void:
	var pattern := FadyPattern.new()
	var act: Variant = _act_choice.selected_value()
	if act != null:
		pattern.about_act(act)
	var subject: Variant = _subject_choice.selected_value()
	if subject != null:
		pattern.about_subject(subject)
	var circumstance: Variant = _when_choice.selected_value()
	if circumstance != null:
		pattern.about_circumstance(circumstance)
	if Notebook.add_hypothesis(pattern):
		Sfx.play(&"note_written")
		_act_choice.reset()
		_subject_choice.reset()
		_when_choice.reset()
	_refresh()


func _on_delete_pressed(index: int) -> void:
	Notebook.remove_hypothesis(index)
	_refresh()


## Reconstruit les trois listes à partir de ce que contient le Notebook.
func _refresh() -> void:
	_clear(_confirmed_list)
	var confirmed: Array[FadyDefinition] = Notebook.confirmed_fady()
	for fady: FadyDefinition in confirmed:
		# Une puce simple : un « ✔ » serait dessiné par Windows comme un emoji coloré,
		# hors de la palette.
		_add_colored_label(_confirmed_list, "•  " + fady.description, CONFIRMED_COLOR)
	if confirmed.is_empty():
		_add_colored_label(_confirmed_list, GameText.NOTEBOOK_EMPTY, MUTED_COLOR)

	_clear(_hypothesis_list)
	var hypotheses: Array[FadyPattern] = Notebook.hypotheses
	for index: int in hypotheses.size():
		_add_hypothesis_row(index, hypotheses[index])
	if hypotheses.is_empty():
		_add_colored_label(_hypothesis_list, GameText.NOTEBOOK_EMPTY, MUTED_COLOR)

	_clear(_clue_list)
	var clues: Array[String] = Notebook.clues_found
	for clue: String in clues:
		_add_label(_clue_list, "•  " + clue)
	if clues.is_empty():
		_add_colored_label(_clue_list, GameText.NOTEBOOK_EMPTY, MUTED_COLOR)

	_clear(_reading_list)
	var readings: Array[SikidyReading] = Notebook.readings
	for reading: SikidyReading in readings:
		_add_label(_reading_list, GameText.describe_reading(reading))
	if readings.is_empty():
		_add_colored_label(_reading_list, GameText.NOTEBOOK_EMPTY, MUTED_COLOR)


## Une ligne d'hypothèse : « peut-être : siffler + la nuit (soupçonné) » et un bouton Effacer.
func _add_hypothesis_row(index: int, pattern: FadyPattern) -> void:
	var confirmed: bool = Notebook.is_hypothesis_confirmed(pattern)
	var row := HBoxContainer.new()
	var status := GameText.HYPOTHESIS_CONFIRMED if confirmed else GameText.HYPOTHESIS_SUSPECTED
	var label := _add_colored_label(row, "Peut-être : %s  (%s)" % [GameText.describe_pattern(pattern), status],
			CONFIRMED_COLOR if confirmed else SUSPECTED_COLOR)
	# SIZE_EXPAND_FILL : le texte prend toute la place libre, le bouton reste à droite.
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var delete_button := Button.new()
	delete_button.text = "Effacer"
	delete_button.pressed.connect(_on_delete_pressed.bind(index))
	row.add_child(delete_button)
	_hypothesis_list.add_child(row)


## Ajoute une ligne de texte, à la couleur du thème (l'encre sur le papier).
func _add_label(box: Container, text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(label)
	return label


## Ajoute une ligne de texte dans une couleur précise (confirmé, soupçonné, vide...).
func _add_colored_label(box: Container, text: String, color: Color) -> Label:
	var label := _add_label(box, text)
	label.add_theme_color_override("font_color", color)
	return label


## Vide une liste. remove_child retire tout de suite de la mise en page,
## queue_free détruit proprement à la fin de l'image.
func _clear(box: Container) -> void:
	for child: Node in box.get_children():
		box.remove_child(child)
		child.queue_free()
