class_name FamilyTalk
extends Node
## Au village, pendant le chapitre : on peut parler à chaque parent (E près de lui). Il dit
## une chose, puis une autre la fois suivante (GameText.FAMILY_TALK), et ça recommence ;
## certaines rappellent le but. Lui parler l'ajoute à l'arbre « La famille » s'il n'y était
## pas encore : c'est ainsi qu'on retrouve chacun quand on a passé le prologue.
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


## Donne une place « Parler » à chaque villageois de la famille sous ce nœud. Renvoie
## combien en ont une.
func attach(root: Node) -> int:
	var count := 0
	for node: Node in root.find_children("*", "Area2D", true, false):
		var villager := node as Villager
		if villager == null or not GameText.FAMILY_TALK.has(villager.character):
			continue
		var spot := SPOT_SCENE.instantiate() as Interactable
		spot.name = "Talk"
		spot.prompt = GameText.TALK_PROMPT
		villager.add_child(spot)
		spot.interacted.connect(talk_to.bind(villager).unbind(1))
		count += 1
	return count


## Vrai pendant une conversation.
func is_talking() -> bool:
	return _talking


## Parle à ce parent : sa prochaine conversation, dans le dialogue, avec son visage.
func talk_to(villager: Villager) -> void:
	if _talking or dialogue == null:
		return
	_talking = true
	player.frozen = true
	player.look(villager.global_position - player.global_position)
	talk_started.emit()
	var key := villager.character
	var lines: Array[Dictionary] = QuestLog.lines_for(key)
	var for_quest := not lines.is_empty()
	if not for_quest:
		var talks: Array = GameText.FAMILY_TALK[key]
		var index: int = _next.get(key, 0)
		_next[key] = (index + 1) % talks.size()
		lines.assign(talks[index])
	var figure := Figure.of(villager)
	for line: Dictionary in lines:
		if figure != null and not figure.is_seated() and not figure.is_performing():
			figure.gesture(&"talk", TALK_GESTURE)
		await dialogue.say_line(line)
	dialogue.close()
	for relative: String in [key] + FOUND_WITH.get(key, []):
		if not Campaign.has_found(relative):
			Campaign.find_relative(relative)
	# Après les répliques : la quête avance (ou commence) quand le joueur a tout entendu.
	if for_quest:
		QuestLog.talked_to(key)
	player.frozen = false
	_talking = false
	talk_ended.emit(key)
