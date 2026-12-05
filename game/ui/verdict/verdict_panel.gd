class_name VerdictPanel
extends PanelContainer
## L'écran du verdict des razana, après le jugement : ce qu'ils ont entendu, et ce qui vient
## ensuite.
##
## - Tous les fady nommés : le chapitre est terminé. Le joueur peut continuer d'explorer.
## - Des fady restent dans l'ombre : les razana attendront. Le joueur reprend l'enquête et
##   pourra revenir devant l'Arbre un autre jour. Rien n'est perdu de ce qu'il a appris.
##
## Il n'affiche que le bilan (JudgementReport) qu'on lui donne. Les fady restés dans l'ombre ne
## sont jamais nommés, seulement comptés : le savoir se gagne (GDD, section 8).

## Le joueur reprend la main (continuer d'explorer, ou reprendre l'enquête).
signal continue_requested
## Le joueur retourne à l'écran titre.
signal title_screen_requested

## Couleur du titre selon le verdict.
const TITLE_COLORS := {
	ChapterRules.Ending.ALL_NAMED: Palette.FOREST_GREEN,
	ChapterRules.Ending.SOME_HIDDEN: Palette.LATERITE,
}

@onready var _title: Label = %Title
@onready var _story: Label = %Story
@onready var _details: VBoxContainer = %Details
@onready var _tale: Label = %Tale
@onready var _next_soon: Label = %NextSoon
@onready var _continue_button: Button = %ContinueButton
@onready var _title_button: Button = %TitleButton


func _ready() -> void:
	_title_button.text = GameText.END_TITLE_SCREEN
	_continue_button.pressed.connect(_on_continue_pressed)
	_title_button.pressed.connect(title_screen_requested.emit)
	hide()


func open(report: JudgementReport) -> void:
	_title.text = GameText.ENDING_TITLES[report.ending]
	_title.add_theme_color_override("font_color", TITLE_COLORS[report.ending])
	_story.text = GameText.ENDING_TEXTS[report.ending]
	_fill_details(report)
	# Le Conteur conclut, et dit ce qui vient ensuite.
	_tale.text = GameText.END_TALE[report.ending]
	_next_soon.text = GameText.END_NEXT_SOON
	_next_soon.visible = report.ending == ChapterRules.Ending.ALL_NAMED
	_continue_button.text = GameText.END_CONTINUE[report.ending]
	show()
	UiAnim.pop_in(self)
	_continue_button.grab_focus()


func _on_continue_pressed() -> void:
	hide()
	Sfx.play(&"ui_close")
	continue_requested.emit()


func _fill_details(report: JudgementReport) -> void:
	for child: Node in _details.get_children():
		_details.remove_child(child)
		child.queue_free()
	_add_line(GameText.END_DAY[report.ending] % report.day)
	if not report.judgement.named.is_empty():
		_add_line(GameText.END_NAMED)
		for fady: FadyDefinition in report.judgement.named:
			_add_line("•  " + fady.description, Palette.FOREST_GREEN)
	match report.hidden_count:
		0:
			_add_line(GameText.END_NONE_HIDDEN)
		1:
			_add_line(GameText.END_HIDDEN_ONE, Palette.LATERITE)
		_:
			_add_line(GameText.END_HIDDEN_MANY % report.hidden_count, Palette.LATERITE)
	if report.judgement.wrong_count > 0:
		_add_line(GameText.END_WRONG % [report.judgement.wrong_count, report.false_accusation_tody], Palette.FADY_RED)
	_add_line(GameText.END_BROKEN % [report.broken_by_ignorance, report.broken_deliberately])
	var spent := report.hasina_earned - report.hasina
	_add_line(GameText.END_HASINA % [report.hasina_earned, spent, report.hasina])
	_add_line(GameText.END_TODY % [report.tody_before, report.tody_after, TodyRules.tier_name(TodyRules.tier_for(report.tody_after))])


## Ajoute une ligne de bilan, à la couleur de l'encre ou dans une couleur précise.
func _add_line(text: String, color: Color = Color.TRANSPARENT) -> void:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if color != Color.TRANSPARENT:
		label.add_theme_color_override("font_color", color)
	_details.add_child(label)
