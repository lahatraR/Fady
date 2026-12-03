class_name SikidyPanel
extends PanelContainer
## L'écran du sikidy : le joueur choisit un élément par colonne, paie et lit la réponse.
##
## Cet écran ne contient AUCUNE règle : il demande au Sikidy (autoload) et affiche ce qu'il
## répond. On pourra donc changer les règles sans toucher à l'écran, et refaire l'écran
## sans toucher aux règles.

## Émis quand le joueur ferme l'écran.
signal closed

@onready var _seeds_label: Label = %Seeds
@onready var _act_column: SikidyColumn = %ActColumn
@onready var _subject_column: SikidyColumn = %SubjectColumn
@onready var _when_column: SikidyColumn = %WhenColumn
@onready var _consult_button: Button = %ConsultButton
@onready var _close_button: Button = %CloseButton


func _ready() -> void:
	# Les enfants sont prêts avant leur parent : les colonnes peuvent déjà être configurées.
	_act_column.setup("ACTE", GameText.VERBS)
	_subject_column.setup("SUR QUOI", GameText.SUBJECTS)
	_when_column.setup("QUAND", GameText.CIRCUMSTANCES)
	# Brancher un signal en code plutôt que dans l'éditeur : le lien se voit en lisant le script.
	_consult_button.pressed.connect(_on_consult_pressed)
	_close_button.pressed.connect(close)
	hide()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		close()
		# L'événement est traité : il ne descend pas jusqu'aux autres nœuds (Échap ne fait rien d'autre).
		get_viewport().set_input_as_handled()


func open() -> void:
	_act_column.reset()
	_subject_column.reset()
	_when_column.reset()
	_refresh()
	show()
	UiAnim.pop_in(self)
	Sfx.play(&"ui_open")
	_act_column.focus_choice()


func close() -> void:
	hide()
	Sfx.play(&"ui_close")
	closed.emit()


func _on_consult_pressed() -> void:
	var question := _build_question()
	if question.is_empty():
		_seeds_label.text = "Choisis au moins un élément à interroger."
		return
	var answers: Array[SikidyRules.Answer] = Sikidy.consult(question)
	_act_column.show_answer(answers[SikidyRules.Column.ACT])
	_subject_column.show_answer(answers[SikidyRules.Column.SUBJECT])
	_when_column.show_answer(answers[SikidyRules.Column.CIRCUMSTANCE])
	_refresh()


## Construit la question à partir des trois colonnes (une colonne sur « (rien) » est ignorée).
func _build_question() -> FadyPattern:
	var question := FadyPattern.new()
	var act: Variant = _act_column.selected_value()
	if act != null:
		question.about_act(act)
	var subject: Variant = _subject_column.selected_value()
	if subject != null:
		question.about_subject(subject)
	var circumstance: Variant = _when_column.selected_value()
	if circumstance != null:
		question.about_circumstance(circumstance)
	return question


## Met à jour le compteur de graines et le bouton selon ce qu'il reste.
func _refresh() -> void:
	var seeds: int = Sikidy.seeds
	var cost: int = Sikidy.next_cost()
	var can_consult: bool = Sikidy.can_consult()
	if can_consult:
		_seeds_label.text = "Graines : %d   —   cette consultation coûte %d" % [seeds, cost]
	else:
		_seeds_label.text = "Graines : %d   —   il en faut %d : plus assez pour consulter" % [seeds, cost]
	_consult_button.disabled = not can_consult
