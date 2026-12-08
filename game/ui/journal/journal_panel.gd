class_name JournalPanel
extends PanelContainer
## L'écran du journal des quêtes (touche L, ou le menu pause) : la quête principale du
## chapitre, puis celles de la famille, puis celles du village. Pour chacune : qui l'a confiée, ce qu'elle raconte, les
## étapes déjà faites, et ce qu'il reste à faire. Une quête accomplie garde ce qu'elle a
## appris au héros (une lettre, une parole...).
##
## Comme le carnet, il ne contient aucune règle : il affiche ce que retient le QuestLog.

## Émis quand le joueur ferme le journal.
signal closed

## Couleurs lisibles sur le papier crème (thème ui/theme/paper_theme.tres). Le texte
## ordinaire prend la couleur du thème : l'encre de bois.
const DONE_COLOR := Palette.FOREST_GREEN
const CURRENT_COLOR := Palette.LATERITE
const MUTED_COLOR := Palette.ASH_GREY
## Les rubriques prennent le style des titres (comme « Ton but ») ; le récit d'une quête est
## un peu plus petit que son titre et ses étapes, pour qu'on lise d'abord ce qu'il faut faire.
const SECTION_SIZE := 24
const QUEST_TITLE_SIZE := 21
const SUMMARY_SIZE := 17
const NOTE_SIZE := 14

@onready var _content: VBoxContainer = %Content
@onready var _close_button: Button = %CloseButton


func _ready() -> void:
	%Title.text = GameText.JOURNAL_TITLE
	_close_button.text = GameText.JOURNAL_CLOSE
	_close_button.pressed.connect(close)
	hide()


## _input passe AVANT l'interface, comme pour le carnet : L referme le journal même quand
## un bouton a le focus.
func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"open_journal"):
		# D'abord : fermer peut faire quitter la scène (voir HelpPanel).
		get_viewport().set_input_as_handled()
		close()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func open() -> void:
	refresh()
	show()
	UiAnim.pop_in(self)
	Sfx.play(&"book_open")
	_close_button.grab_focus()


func close() -> void:
	hide()
	Sfx.play(&"book_close")
	closed.emit()


## Reconstruit le journal à partir de ce que retient le QuestLog.
func refresh() -> void:
	for child: Node in _content.get_children():
		_content.remove_child(child)
		child.queue_free()
	var quests: Array[QuestDefinition] = QuestLog.started_quests()
	var fady_count: int = FadyEngine.active_fady.size()
	var sections: Array[Array] = [
		[QuestDefinition.Kind.MAIN, GameText.JOURNAL_MAIN, GameText.JOURNAL_EMPTY],
		[QuestDefinition.Kind.FAMILY, GameText.JOURNAL_FAMILY, GameText.JOURNAL_EMPTY],
		[QuestDefinition.Kind.VILLAGE, GameText.JOURNAL_VILLAGE, GameText.JOURNAL_EMPTY_VILLAGE],
	]
	for section: Array in sections:
		_add_label(section[1], Color.TRANSPARENT, SECTION_SIZE).theme_type_variation = &"Heading"
		var shown := 0
		for quest: QuestDefinition in quests:
			if quest.kind == section[0]:
				_add_quest(quest, fady_count)
				shown += 1
		if shown == 0:
			_add_label(section[2], MUTED_COLOR)


## Le texte de tout le journal (pour les tests).
func text() -> String:
	var lines: Array[String] = []
	for child: Node in _content.find_children("*", "Label", true, false):
		lines.append((child as Label).text)
	return "\n".join(lines)


## Une quête : son titre (et « Accomplie »), qui l'a confiée, son histoire, ses étapes.
func _add_quest(quest: QuestDefinition, fady_count: int) -> void:
	var done: bool = QuestLog.is_done(quest.id)
	var title := quest.title
	if done:
		title += "  ·  " + GameText.JOURNAL_DONE
	_add_label(title, DONE_COLOR if done else Color.TRANSPARENT, QUEST_TITLE_SIZE)
	_add_label(GameText.JOURNAL_FROM % GameText.person(quest.giver), MUTED_COLOR, NOTE_SIZE)
	_add_label(quest.summary, Color.TRANSPARENT, SUMMARY_SIZE)
	var reached: int = quest.steps.size() if done else QuestLog.step_index(quest.id)
	# Les étapes faites, en gris : le chemin parcouru.
	for index: int in reached:
		_add_label("•  " + GameText.quest_goal(quest.steps[index].goal, Vector2i(-1, -1), fady_count), MUTED_COLOR)
	if done:
		_add_label(quest.done_text, DONE_COLOR)
	else:
		var goal := GameText.quest_goal(quest.steps[reached].goal, QuestLog.progress(quest), fady_count)
		_add_label("▸  " + goal, CURRENT_COLOR)


## Ajoute une ligne de texte : à la couleur du thème (l'encre) si color est transparente.
func _add_label(text_value: String, color: Color = Color.TRANSPARENT, size: int = 0) -> Label:
	var label := Label.new()
	label.text = text_value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if color != Color.TRANSPARENT:
		label.add_theme_color_override("font_color", color)
	if size > 0:
		label.add_theme_font_size_override("font_size", size)
	_content.add_child(label)
	return label
