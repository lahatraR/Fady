class_name ChoiceMenu
extends OptionButton
## Un menu déroulant « (rien) + une liste de choix », qui rend la VALEUR choisie (un verbe,
## une chose...) plutôt qu'un numéro de ligne.
##
## Utilisé par le sikidy et par le carnet : la logique « ligne -> valeur » n'est écrite qu'ici.

const NOTHING := "(rien)"

## Les valeurs, dans l'ordre des lignes. La ligne 0 est « (rien) » : valeur null.
var _values: Array = []


## Remplit le menu. options : valeur -> texte affiché (par exemple GameText.VERBS).
func setup(options: Dictionary) -> void:
	clear()
	add_item(NOTHING)
	_values = [null]
	for value: Variant in options:
		add_item(options[value])
		_values.append(value)
	select(0)


## La valeur choisie, ou null si « (rien) ».
func selected_value() -> Variant:
	return _values[selected]


## Revient à « (rien) ».
func reset() -> void:
	select(0)
