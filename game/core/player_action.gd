class_name PlayerAction
extends RefCounted
## Un acte du joueur : un fait, comme une ligne dans un journal d'événements.
##
## C'est le contrat entre le gameplay (qui émet) et les systèmes (qui écoutent).
## Il décrit CE QUI s'est passé, jamais ce que ça signifie : le code du joueur
## ne sait pas que siffler la nuit en forêt peut être fady. C'est le FadyEngine
## qui comparera ce fait au catalogue de fady.
##
## Construction : seul le verbe est obligatoire, le reste se nomme explicitement.
##   var action := (
##       PlayerAction.new(PlayerAction.Verb.KILL)
##       .with_target(&"lemur")
##       .with_location(&"east_forest")
##       .with_circumstances([PlayerAction.Circumstance.NIGHT])
##   )
## Chaque valeur est nommée à l'appel : impossible de confondre la cible et le lieu.
##
## Règle : les with_...() servent à construire l'action AVANT de l'émettre.
## On ne modifie jamais une action reçue, d'autres systèmes la lisent aussi.

## Ce que fait le joueur. Ajouter un verbe = ajouter une ligne ici, TOUJOURS À LA FIN :
## les scènes enregistrent un verbe par son numéro (CROSS = 5). En insérer un au milieu
## décalerait les numéros et changerait en silence l'acte des zones déjà placées.
enum Verb {
	ENTER, ## Entrer dans un lieu.
	TOUCH, ## Toucher quelque chose.
	POINT_AT, ## Pointer du doigt.
	WHISTLE, ## Siffler.
	DIG, ## Creuser, travailler la terre.
	CROSS, ## Traverser (une rivière, un pont...).
	KILL, ## Tuer une créature.
	EAT, ## Manger.
	GIVE, ## Offrir, échanger.
	SAY, ## Prononcer un mot ou un nom.
	INTERRUPT, ## Couper la parole.
	TURN_BACK, ## Se retourner.
	TAKE, ## Prendre, ramasser.
}

## Ce qui était vrai au moment de l'acte.
## Ajouter une circonstance = ajouter une ligne ici ET le code de jeu qui la détecte.
enum Circumstance {
	NIGHT, ## Il fait nuit.
	SACRED_DAY, ## C'est un jour fady du calendrier.
	WEARING_SHOES, ## Le joueur est chaussé.
	LEFT_HAND, ## L'acte est fait de la main gauche.
	LEAVING_SACRED_PLACE, ## Le joueur est en train de sortir d'un lieu saint.
}

## Quoi : l'acte lui-même.
var verb: Verb
## Sur quoi ou qui porte l'acte : &"tomb", &"lemur"... Vide si aucune cible.
var target: StringName
## L'objet porté ou utilisé pendant l'acte : &"honey"... Vide si aucun.
var item: StringName
## Où : l'identifiant de la zone, par exemple &"east_forest".
var location: StringName
## Quand et comment : toutes les circonstances vraies au moment de l'acte.
var circumstances: Array[Circumstance] = []


func _init(p_verb: Verb) -> void:
	verb = p_verb


func with_target(p_target: StringName) -> PlayerAction:
	target = p_target
	return self


func with_item(p_item: StringName) -> PlayerAction:
	item = p_item
	return self


func with_location(p_location: StringName) -> PlayerAction:
	location = p_location
	return self


func with_circumstances(p_circumstances: Array[Circumstance]) -> PlayerAction:
	circumstances = p_circumstances
	return self


## Texte lisible pour les logs, par exemple : « KILL -> lemur @east_forest [NIGHT] ».
## Godot l'appelle automatiquement quand on fait print(action).
func _to_string() -> String:
	var text: String = Verb.keys()[verb]
	if not target.is_empty():
		text += " -> %s" % target
	if not item.is_empty():
		text += " (avec %s)" % item
	if not location.is_empty():
		text += " @%s" % location
	if not circumstances.is_empty():
		var names: PackedStringArray = []
		for circumstance: Circumstance in circumstances:
			names.append(Circumstance.keys()[circumstance])
		text += " [%s]" % ", ".join(names)
	return text
