class_name FadyTrigger
extends RefCounted
## Le déclencheur d'un fady : le « motif » d'acte qui le brise.
##
## Chaque champ renseigné doit correspondre à l'acte. Un champ vide veut dire « peu importe ».
## Exemple : { "verb": "WHISTLE", "circumstances": ["NIGHT"] }
##   = siffler la nuit, quels que soient la cible et l'objet porté.
##
## Le lieu n'en fait pas partie : un fady n'est tiré que dans ses régions, il est donc
## déjà actif uniquement là où il doit l'être.

var verb: PlayerAction.Verb
## Vide = n'importe quelle cible.
var target: StringName
## Vide = peu importe l'objet porté.
var item: StringName
## Toutes doivent être vraies au moment de l'acte (l'acte peut en avoir d'autres en plus).
var circumstances: Array[PlayerAction.Circumstance] = []


static func from_reader(reader: DataReader) -> FadyTrigger:
	var trigger := FadyTrigger.new()
	trigger.verb = reader.get_enum("verb", PlayerAction.Verb) as PlayerAction.Verb
	trigger.target = reader.get_string_name("target", false)
	trigger.item = reader.get_string_name("item", false)
	for value: int in reader.get_enum_list("circumstances", PlayerAction.Circumstance, false):
		trigger.circumstances.append(value as PlayerAction.Circumstance)
	reader.reject_unknown_keys()
	return trigger


## Vrai si cet acte brise le fady.
func matches(action: PlayerAction) -> bool:
	if action.verb != verb:
		return false
	if not target.is_empty() and action.target != target:
		return false
	if not item.is_empty() and action.item != item:
		return false
	for circumstance: PlayerAction.Circumstance in circumstances:
		if not action.circumstances.has(circumstance):
			return false
	return true
