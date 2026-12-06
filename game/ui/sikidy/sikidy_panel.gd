class_name SikidyPanel
extends PanelContainer
## L'écran de l'ombiasy : le sikidy (le joueur choisit un élément par colonne, paie et lit
## la réponse), et les échanges de hasina contre des graines ou un souffle.
##
## Cet écran ne contient AUCUNE règle : il demande au Sikidy et au ChapterManager (autoloads) et
## affiche ce qu'ils répondent. On pourra donc changer les règles sans toucher à l'écran, et
## refaire l'écran sans toucher aux règles.

## Émis quand le joueur ferme l'écran.
signal closed
## Émis après un échange de hasina (graines ou souffle) : la barre d'état doit suivre.
signal exchanged

@onready var _seeds_label: Label = %Seeds
@onready var _act_column: SikidyColumn = %ActColumn
@onready var _subject_column: SikidyColumn = %SubjectColumn
@onready var _when_column: SikidyColumn = %WhenColumn
@onready var _consult_button: Button = %ConsultButton
@onready var _close_button: Button = %CloseButton
@onready var _hasina_label: Label = %Hasina
@onready var _buy_seeds_button: Button = %BuySeedsButton
@onready var _buy_breath_button: Button = %BuyBreathButton


func _ready() -> void:
	# Les enfants sont prêts avant leur parent : les colonnes peuvent déjà être configurées.
	_act_column.setup("ACTE", GameText.VERBS)
	_subject_column.setup("SUR QUOI", GameText.SUBJECTS)
	_when_column.setup("QUAND", GameText.CIRCUMSTANCES)
	# Brancher un signal en code plutôt que dans l'éditeur : le lien se voit en lisant le script.
	_consult_button.pressed.connect(_on_consult_pressed)
	_close_button.pressed.connect(close)
	_buy_seeds_button.pressed.connect(_on_buy_seeds_pressed)
	_buy_breath_button.pressed.connect(_on_buy_breath_pressed)
	hide()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		# L'événement est traité : il ne descend pas jusqu'aux autres nœuds (Échap ne fait rien d'autre).
		# D'abord : fermer peut faire quitter la scène (voir HelpPanel).
		get_viewport().set_input_as_handled()
		close()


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


func _on_buy_seeds_pressed() -> void:
	if Sikidy.buy_seeds():
		Sfx.play(&"seeds")
		_refresh()
		exchanged.emit()


func _on_buy_breath_pressed() -> void:
	if ChapterManager.buy_breath():
		Sfx.play(&"breath_restored")
		_refresh()
		exchanged.emit()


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


## Met à jour les compteurs et les boutons selon ce qu'il reste (graines, hasina, souffle).
func _refresh() -> void:
	var seeds: int = Sikidy.seeds
	var cost: int = Sikidy.next_cost()
	var can_consult: bool = Sikidy.can_consult()
	if can_consult:
		_seeds_label.text = "Graines : %d   —   cette consultation coûte %d" % [seeds, cost]
	else:
		_seeds_label.text = "Graines : %d   —   il en faut %d : plus assez pour consulter" % [seeds, cost]
	_consult_button.disabled = not can_consult
	_refresh_trade()


## Les échanges : un bouton grisé dit qu'il manque du hasina, ou que le souffle est complet.
func _refresh_trade() -> void:
	var hasina: int = TodyManager.hasina
	var breath: int = ChapterManager.breath
	_hasina_label.text = GameText.OMBIASY_HASINA % hasina
	_buy_seeds_button.text = GameText.BUY_SEEDS % [HasinaRules.SEED_BUNDLE_SIZE, HasinaRules.SEED_BUNDLE_PRICE]
	_buy_seeds_button.disabled = not HasinaRules.can_afford(hasina, HasinaRules.SEED_BUNDLE_PRICE)
	if breath >= ChapterRules.MAX_BREATH:
		_buy_breath_button.text = GameText.BREATH_FULL
	else:
		_buy_breath_button.text = GameText.BUY_BREATH % HasinaRules.BREATH_PRICE
	_buy_breath_button.disabled = not HasinaRules.can_restore_breath(breath, hasina)
