class_name SikidyColumn
extends VBoxContainer
## Une colonne de la grille du sikidy : un titre, un menu de choix, et la réponse en graines.
##
## La même scène sert trois fois dans l'écran du sikidy (ACTE, SUR QUOI, QUAND) : c'est une
## scène réutilisable, l'équivalent d'un composant. On la configure avec setup().

## Motif de graines et couleur de chaque réponse.
const SEED_PATTERNS := {
	SikidyRules.Answer.NOT_ASKED: "",
	SikidyRules.Answer.FORBIDDEN: "●  ●",
	SikidyRules.Answer.ALLOWED: "●",
	SikidyRules.Answer.UNKNOWN: "·  ·  ·",
}
## Les couleurs de la palette FADY : rouge fady « interdit », vert riz « permis »,
## gris cendre « inconnu » (Design/FADY_prototypes_DA/palette/palette.md).
const ANSWER_COLORS := {
	SikidyRules.Answer.NOT_ASKED: Palette.ASH_GREY,
	SikidyRules.Answer.FORBIDDEN: Palette.FADY_RED,
	SikidyRules.Answer.ALLOWED: Palette.RICE_GREEN,
	SikidyRules.Answer.UNKNOWN: Palette.ASH_GREY,
}

# « %Nom » désigne un nœud marqué « nom unique » dans la scène : le chemin reste valable
# même si on réorganise l'arbre. @onready attend que les nœuds existent avant de les lire.
@onready var _header: Label = %Header
@onready var _choice: ChoiceMenu = %Choice
@onready var _answer: Label = %Answer


func _ready() -> void:
	# Changer de choix efface l'ancienne réponse : ce qui est affiché correspond toujours
	# à ce qui a été demandé.
	_choice.item_selected.connect(func(_index: int) -> void: show_answer(SikidyRules.Answer.NOT_ASKED))


## Configure la colonne. options : valeur -> texte affiché (par exemple GameText.VERBS).
func setup(title: String, options: Dictionary) -> void:
	_header.text = title
	_choice.setup(options)
	reset()


## Revient à « (rien) », sans réponse affichée.
func reset() -> void:
	_choice.reset()
	show_answer(SikidyRules.Answer.NOT_ASKED)


## Donne le focus clavier au menu de choix (navigation aux flèches, Entrée pour ouvrir).
func focus_choice() -> void:
	_choice.grab_focus()


## La valeur choisie, ou null si la colonne n'est pas interrogée.
func selected_value() -> Variant:
	return _choice.selected_value()


func show_answer(answer: SikidyRules.Answer) -> void:
	var pattern: String = SEED_PATTERNS[answer]
	var word: String = GameText.SIKIDY_ANSWERS[answer]
	_answer.text = ("%s\n%s" % [pattern, word]) if not word.is_empty() else ""
	_answer.add_theme_color_override("font_color", ANSWER_COLORS[answer])
