class_name RunEndPanel
extends PanelContainer
## L'écran de fin de partie : comment elle s'est terminée, et ce que les razana en retiennent.
##
## Il n'affiche que le bilan (RunResult) qu'on lui donne. Les fady restés dans l'ombre ne
## sont jamais nommés, seulement comptés : le savoir se gagne (GDD, section 8).

## Le joueur veut réessayer (ou rejouer) le chapitre : les mêmes fady l'attendent.
signal retry_requested
## Le joueur retourne à l'écran titre.
signal title_screen_requested

## Couleur du titre selon la fin.
const TITLE_COLORS := {
	RunRules.Ending.ALL_NAMED: Palette.FOREST_GREEN,
	RunRules.Ending.SOME_HIDDEN: Palette.LATERITE,
	RunRules.Ending.BREATH_LOST: Palette.FADY_RED,
}

@onready var _title: Label = %Title
@onready var _story: Label = %Story
@onready var _details: VBoxContainer = %Details
@onready var _tale: Label = %Tale
@onready var _next_soon: Label = %NextSoon
@onready var _retry_button: Button = %RetryButton
@onready var _title_button: Button = %TitleButton


func _ready() -> void:
	_title_button.text = GameText.END_TITLE_SCREEN
	_retry_button.pressed.connect(retry_requested.emit)
	_title_button.pressed.connect(title_screen_requested.emit)
	hide()


func open(result: RunResult, day: int) -> void:
	_title.text = GameText.ENDING_TITLES[result.ending]
	_title.add_theme_color_override("font_color", TITLE_COLORS[result.ending])
	_story.text = GameText.ENDING_TEXTS[result.ending]
	_fill_details(result, day)
	# Le Conteur conclut, et dit ce qui vient ensuite.
	var won := result.ending == RunRules.Ending.ALL_NAMED
	_tale.text = GameText.END_TALE[result.ending]
	_next_soon.text = GameText.END_NEXT_SOON
	_next_soon.visible = won
	_retry_button.text = GameText.END_REPLAY if won else GameText.END_RETRY
	show()
	UiAnim.pop_in(self)
	_retry_button.grab_focus()


func _fill_details(result: RunResult, day: int) -> void:
	for child: Node in _details.get_children():
		_details.remove_child(child)
		child.queue_free()
	_add_line(GameText.END_DAY % day)
	if result.judgement != null and not result.judgement.named.is_empty():
		_add_line(GameText.END_NAMED)
		for fady: FadyDefinition in result.judgement.named:
			_add_line("•  " + fady.description, Palette.FOREST_GREEN)
	match result.hidden_count:
		0:
			_add_line(GameText.END_NONE_HIDDEN)
		1:
			_add_line(GameText.END_HIDDEN_ONE, Palette.LATERITE)
		_:
			_add_line(GameText.END_HIDDEN_MANY % result.hidden_count, Palette.LATERITE)
	if result.judgement != null and result.judgement.wrong_count > 0:
		_add_line(GameText.END_WRONG % [result.judgement.wrong_count, result.false_accusation_tody], Palette.FADY_RED)
	_add_line(GameText.END_BROKEN % [result.broken_by_ignorance, result.broken_deliberately])
	var spent := result.hasina_earned - result.hasina
	_add_line(GameText.END_HASINA % [result.hasina_earned, spent, result.hasina])
	_add_line(GameText.END_TODY % [result.tody_before, result.tody_after, TodyRules.tier_name(TodyRules.tier_for(result.tody_after))])


## Ajoute une ligne de bilan, à la couleur de l'encre ou dans une couleur précise.
func _add_line(text: String, color: Color = Color.TRANSPARENT) -> void:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if color != Color.TRANSPARENT:
		label.add_theme_color_override("font_color", color)
	_details.add_child(label)
