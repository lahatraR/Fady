class_name HelpPanel
extends PanelContainer
## L'aide « Comment jouer » : le but, la marche à suivre, les dangers et les touches, sur une
## seule page. Elle sert sur l'écran titre et en jeu (touche H).
##
## Les textes sont dans GameText (HELP_...) : on les réécrit sans toucher à cet écran. Ici,
## la mise en page : intertitres, listes en tableau (les lignes longues restent alignées sur
## leur texte, pas sous le numéro), couleurs de la palette et icônes de la barre d'état.

## Émis quand le joueur ferme l'aide.
signal closed

## La police des titres (petites capitales, lot 7).
const HEADING_FONT := "res://ui/fady/fonts/AlegreyaSC-Bold.ttf"
## Taille des icônes dans le texte : celle de la barre d'état.
const ICON_SIZE := 22
const ICONS := {
	"breath": "res://art/icons/icon_breath.png",
	"tody": "res://art/icons/icon_tody.png",
	"hasina": "res://art/icons/icon_hasina.png",
	"seeds": "res://art/icons/icon_seeds.png",
}

@onready var _text: RichTextLabel = %Text
@onready var _close_button: Button = %CloseButton


func _ready() -> void:
	# En jeu, l'aide met le monde en pause : elle doit, elle, continuer à vivre (boutons,
	# touches, animation d'ouverture).
	process_mode = Node.PROCESS_MODE_ALWAYS
	_text.text = build_text()
	_close_button.pressed.connect(close)
	hide()


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"open_help")):
		# La touche est prise AVANT de fermer : à la fin du prologue, fermer l'aide lance le
		# chapitre 1, et le prologue quitte aussitôt l'arbre de scènes. Après close(), l'aide n'a
		# plus de viewport (get_viewport() rendrait null). Tous les écrans suivent cet ordre.
		get_viewport().set_input_as_handled()
		close()


## Ouvre l'aide. button_text : « Compris ! » en jeu, « Commencer la partie » avant la
## première partie.
func open(button_text: String = GameText.HELP_CLOSE) -> void:
	_close_button.text = button_text
	show()
	UiAnim.pop_in(self)
	Sfx.play(&"ui_open")
	_close_button.grab_focus()


func close() -> void:
	hide()
	Sfx.play(&"ui_close")
	closed.emit()


## Le texte de l'aide en BBCode (le texte enrichi de Godot : [b]gras[/b], [table]...).
static func build_text() -> String:
	var text := "[center]{heading}%s{/heading}[/center]\n" % GameText.HELP_TITLE
	# D'abord ce qu'on cherche, comment on gagne et comment on perd : la première chose
	# qu'un joueur veut savoir.
	text += GameText.HELP_GOAL + "\n" + GameText.HELP_WIN + "\n" + GameText.HELP_LOSE + "\n\n"
	text += _section_title(GameText.HELP_STEPS_TITLE) + "[table=2]"
	for index: int in GameText.HELP_STEPS.size():
		text += _row("{key}%d{/key}" % (index + 1), GameText.HELP_STEPS[index])
	text += "[/table]\n\n"
	text += _section_title(GameText.HELP_DANGERS_TITLE) + "[table=2]"
	for icon: String in GameText.HELP_DANGERS:
		text += _row("{%s}" % icon, GameText.HELP_DANGERS[icon])
	text += "[/table]\n\n"
	text += _section_title(GameText.HELP_KEYS_TITLE) + GameText.HELP_KEYS
	return text.format(_tags())


static func _section_title(title: String) -> String:
	return "{title}%s{/title}\n" % title


## Une ligne de liste : la marque (numéro ou icône) dans une colonne étroite, le texte dans
## une colonne qui prend toute la place restante.
static func _row(mark: String, text: String) -> String:
	return "[cell padding=0,2,12,2]%s[/cell][cell expand=1 padding=0,2,0,2]%s[/cell]" % [mark, text]


## Les balises maison et leur BBCode : couleurs de la palette, lisibles sur le papier.
static func _tags() -> Dictionary:
	var tags := {
		"key": "[b][color=#%s]" % Palette.RED_EARTH.to_html(false),
		"/key": "[/color][/b]",
		"title": "[font_size=19][b][color=#%s]" % Palette.LATERITE.to_html(false),
		"/title": "[/color][/b][/font_size]",
		"goal": "[b][color=#%s]" % Palette.FOREST_GREEN.to_html(false),
		"/goal": "[/color][/b]",
		"lose": "[b][color=#%s]" % Palette.FADY_RED.to_html(false),
		"/lose": "[/color][/b]",
		"heading": "[font=%s][font_size=28][color=#%s]" % [HEADING_FONT, Palette.LATERITE.to_html(false)],
		"/heading": "[/color][/font_size][/font]",
	}
	for icon: String in ICONS:
		tags[icon] = "[img=%dx%d]%s[/img]" % [ICON_SIZE, ICON_SIZE, ICONS[icon]]
	return tags
