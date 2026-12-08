class_name QuestDefinition
extends RefCounted
## Une quête, telle qu'elle est écrite dans data/quests.json : qui la confie, ce qu'elle
## raconte, ses étapes, et ce qu'elle rapporte.
##
## Ce n'est que de la donnée : où en est le joueur, c'est le journal (QuestLog) qui le retient.

enum Kind {
	MAIN, ## Le fil de l'histoire, chapitre par chapitre.
	FAMILY, ## Aider un parent : elle complète l'arbre de la famille.
	VILLAGE, ## Aider un habitant du village (lot 9) : elle rattache le village à l'intrigue.
}

## Comment elle commence.
enum Start {
	CHAPTER, ## Dès que le joueur entre dans son chapitre.
	TALK, ## Quand le joueur parle à celui qui la confie : il dit alors « offer ».
}

const KIND_NAMES := {"main": Kind.MAIN, "family": Kind.FAMILY, "village": Kind.VILLAGE}
const START_NAMES := {"chapter": Start.CHAPTER, "talk": Start.TALK}

var id: StringName
var kind := Kind.FAMILY
## Le chapitre où elle se joue (indice dans Campaign.CHAPTERS).
var chapter := 0
var title := ""
## Qui la confie (sa clé : « uncle_haja »...).
var giver := ""
var starts := Start.TALK
## Ce que le journal en dit, avant même la première étape.
var summary := ""
## Ce que dit celui qui la confie, quand elle commence en lui parlant.
var offer: Array[Dictionary] = []
var steps: Array[QuestStep] = []
## Ce que le journal en garde une fois accomplie.
var done_text := ""
## Ce qu'elle rapporte : de l'argent (ariary), du hasina, et des parents retrouvés.
var reward_money := 0
var reward_hasina := 0
var reward_found: Array[String] = []


static func from_reader(reader: DataReader) -> QuestDefinition:
	var quest := QuestDefinition.new()
	quest.id = reader.get_string_name("id")
	var kind := reader.get_string("kind")
	if KIND_NAMES.has(kind):
		quest.kind = KIND_NAMES[kind]
	else:
		reader.add_error("kind", "« %s » inconnu (attendu : %s)" % [kind, ", ".join(KIND_NAMES.keys())])
	quest.chapter = reader.get_int("chapter")
	quest.title = reader.get_string("title")
	quest.giver = reader.get_string("giver")
	var starts := reader.get_string("starts")
	if START_NAMES.has(starts):
		quest.starts = START_NAMES[starts]
	else:
		reader.add_error("starts", "« %s » inconnu (attendu : %s)" % [starts, ", ".join(START_NAMES.keys())])
	quest.summary = reader.get_string("summary")
	if quest.starts == Start.TALK:
		quest.offer = QuestStep.read_lines(reader, "offer")
	for entry: DataReader in reader.get_object_list("steps"):
		quest.steps.append(QuestStep.from_reader(entry))
	if quest.steps.is_empty():
		reader.add_error("steps", "il faut au moins une étape")
	quest.done_text = reader.get_string("done")
	if reader.keys().has("reward"):
		quest._read_reward(reader.get_object("reward"))
	reader.reject_unknown_keys()
	return quest


func _read_reward(reader: DataReader) -> void:
	if reader == null:
		return
	if reader.keys().has("money"):
		reward_money = reader.get_int("money")
	if reader.keys().has("hasina"):
		reward_hasina = reader.get_int("hasina")
	for key: StringName in reader.get_string_name_list("find", false):
		reward_found.append(String(key))
	reader.reject_unknown_keys()
