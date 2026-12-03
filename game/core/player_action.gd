class_name PlayerAction
extends RefCounted
## Un acte du joueur : un fait, comme une ligne dans un journal d'événements.
##
## C'est le contrat entre le gameplay (qui émet) et les systèmes (qui écoutent).
## Il décrit CE QUI s'est passé, jamais ce que ça signifie : le code du joueur
## ne sait pas que siffler la nuit en forêt peut être fady. C'est le FadyEngine
## qui comparera ce fait au catalogue de fady.
##
## Règle : on ne modifie jamais une action reçue, d'autres systèmes la lisent aussi.

## Ce que fait le joueur. Ajouter un verbe = ajouter une ligne ici.
enum Verb {
	ENTER, ## Entrer dans un lieu.
	TOUCH, ## Toucher quelque chose.
	POINT_AT, ## Pointer du doigt.
	WHISTLE, ## Siffler.
	KILL, ## Tuer une créature.
	EAT, ## Manger.
	GIVE, ## Offrir, échanger.
	TURN_BACK, ## Se retourner.
}

## Moment de la journée (sera déplacé dans l'horloge du monde quand elle existera).
enum TimeOfDay { DAY, NIGHT }

## Quoi : l'acte lui-même.
var verb: Verb
## Où : l'identifiant de la zone, par exemple &"east_forest".
var location: StringName
## Quand : jour ou nuit au moment de l'acte.
var time_of_day: TimeOfDay
## Sur quoi ou qui porte l'acte : &"tomb", &"lemur"... Vide si l'acte n'a pas de cible.
var target: StringName


func _init(
		p_verb: Verb,
		p_location: StringName,
		p_time_of_day: TimeOfDay,
		p_target: StringName = &"",
) -> void:
	verb = p_verb
	location = p_location
	time_of_day = p_time_of_day
	target = p_target


## Texte lisible pour les logs, par exemple : « WHISTLE @east_forest (NIGHT) ».
## Godot l'appelle automatiquement quand on fait print(action).
func _to_string() -> String:
	var text := "%s @%s (%s)" % [Verb.keys()[verb], location, TimeOfDay.keys()[time_of_day]]
	if not target.is_empty():
		text += " -> %s" % target
	return text
