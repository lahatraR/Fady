class_name Accusation
extends RefCounted
## Une accusation du jugement des razana : « cette forêt interdit de... ».
##
## Le joueur accuse avec ce qu'il a dans son carnet, de deux façons :
## - un fady CONFIRMÉ (il le connaît, mais pèse-t-il sur la forêt cette fois-ci ?) ;
## - une HYPOTHÈSE (« peut-être : siffler + la nuit »), qui doit être exacte pour compter.

## Le fady confirmé accusé, ou vide.
var fady_id: StringName
## L'hypothèse accusée, ou null.
var pattern: FadyPattern


static func of_confirmed(fady: FadyDefinition) -> Accusation:
	var accusation := Accusation.new()
	accusation.fady_id = fady.id
	return accusation


static func of_hypothesis(hypothesis: FadyPattern) -> Accusation:
	var accusation := Accusation.new()
	accusation.pattern = hypothesis
	return accusation


## Vrai si cette accusation désigne ce fady. Une hypothèse doit le décrire EXACTEMENT
## (même acte, même chose, même circonstance) : « siffler » seul ne désigne pas « siffler
## la nuit ». C'est ce qui empêche de gagner avec des hypothèses vagues.
func designates(fady: FadyDefinition) -> bool:
	if not fady_id.is_empty():
		return fady_id == fady.id
	return pattern != null and pattern.matches_trigger(fady.trigger)
