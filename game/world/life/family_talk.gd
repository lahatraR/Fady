class_name FamilyTalk
extends Node
## Au village, pendant le chapitre : on peut parler à chaque parent (E près de lui). Il dit
## une chose, puis une autre la fois suivante (GameText.FAMILY_TALK), et ça recommence ;
## certaines rappellent le but. Lui parler l'ajoute à l'arbre « La famille » s'il n'y était
## pas encore : c'est ainsi qu'on retrouve chacun quand on a passé le prologue.
##
## Les habitants du village (lot 9 : le bouvier, les voisins de la rizière, la mère de Kiady)
## parlent de la même façon (GameText.VILLAGE_TALK), mais n'entrent pas dans l'arbre.
##
## Les quêtes passent d'abord : si ce parent a quelque chose à dire pour une quête (il en
## confie une, ou c'est lui qu'une étape demande d'aller voir), il dit ces répliques-là, et
## le journal des quêtes avance (QuestLog).
##
## Pendant la conversation, le héros est figé ; le reste du village continue de vivre (et le
## parent, qui s'est arrêté en voyant le héros approcher, le regarde).

## Une conversation commence ; elle est finie (key : à qui l'on a parlé).
signal talk_started
signal talk_ended(key: String)

const SPOT_SCENE := preload("res://world/prologue/spot.tscn")
## Combien de temps le parent parle des mains pendant une réplique, en secondes.
const TALK_GESTURE := 2.4
## Ceux qu'on retrouve en même temps qu'un parent : Ony est dans les bras de Nirina.
const FOUND_WITH := {"sister_nirina": ["baby_ony"]}

## Le panneau de dialogue (celui du HUD) et le héros : la carte les donne avant attach().
var dialogue: DialoguePanel
var player: Player

## La prochaine conversation de chacun (son rang dans FAMILY_TALK).
var _next: Dictionary[String, int] = {}
var _talking := false


## Donne une place « Parler » à chaque villageois sous ce nœud qui a quelque chose à dire (la
## famille, les habitants du village). Renvoie combien en ont une.
func attach(root: Node) -> int:
	var count := 0
	for node: Node in root.find_children("*", "Area2D", true, false):
		var villager := node as Villager
		if villager == null or not can_talk(villager.character):
			continue
		var spot := SPOT_SCENE.instantiate() as Interactable
		spot.name = "Talk"
		spot.prompt = GameText.TALK_PROMPT
		villager.add_child(spot)
		spot.interacted.connect(talk_to.bind(villager).unbind(1))
		count += 1
	return count


## Vrai si ce personnage a quelque chose à dire les jours ordinaires : un parent, ou un
## habitant du village.
static func can_talk(key: String) -> bool:
	return GameText.FAMILY_TALK.has(key) or GameText.VILLAGE_TALK.has(key)


## Vrai pendant une conversation.
func is_talking() -> bool:
	return _talking


## Parle à ce villageois : sa prochaine conversation, dans le dialogue, avec son visage.
func talk_to(villager: Villager) -> void:
	if _talking or dialogue == null:
		return
	var key := villager.character
	var lines: Array[Dictionary] = QuestLog.lines_for(key)
	var for_quest := not lines.is_empty()
	if not for_quest:
		var talks: Array = GameText.FAMILY_TALK.get(key, GameText.VILLAGE_TALK.get(key, []))
		if talks.is_empty():
			return
		var index: int = _next.get(key, 0)
		_next[key] = (index + 1) % talks.size()
		lines.assign(talks[index])
	await _converse(key, villager, lines, for_quest)


## Parle, pour une quête, à quelqu'un qui n'est pas un villageois (l'ombiasy, chez lui) : ses
## répliques de quête, s'il en a. Renvoie faux s'il n'a rien à dire pour une quête (la carte
## fait alors ce qu'elle fait d'habitude : le sikidy).
func talk_for_quest(key: String, body: Node2D) -> bool:
	if _talking or dialogue == null:
		return false
	var lines: Array[Dictionary] = QuestLog.lines_for(key)
	if lines.is_empty():
		return false
	_converse(key, body, lines, true)
	return true


## La conversation : le héros se tourne vers lui, il parle des mains à chaque réplique ; un
## parent rejoint l'arbre de la famille ; la quête avance quand tout a été dit.
func _converse(key: String, body: Node2D, lines: Array[Dictionary], for_quest: bool) -> void:
	_talking = true
	player.frozen = true
	player.look(body.global_position - player.global_position)
	talk_started.emit()
	var figure := Figure.of(body)
	for line: Dictionary in lines:
		if figure != null and not figure.is_seated() and not figure.is_performing():
			figure.gesture(&"talk", TALK_GESTURE)
		await dialogue.say_line(line)
	dialogue.close()
	# Un habitant du village n'entre pas dans l'arbre de la famille.
	if GameText.FAMILY_TALK.has(key):
		for relative: String in [key] + FOUND_WITH.get(key, []):
			if not Campaign.has_found(relative):
				Campaign.find_relative(relative)
	# Après les répliques : la quête avance (ou commence) quand le joueur a tout entendu.
	if for_quest:
		QuestLog.talked_to(key)
	player.frozen = false
	_talking = false
	talk_ended.emit(key)
