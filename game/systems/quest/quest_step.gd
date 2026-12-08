class_name QuestStep
extends RefCounted
## Une étape d'une quête : ce que le journal demande au joueur (goal), et ce qui la termine.
##
## Une étape se termine de l'une de deux façons :
## - en parlant à quelqu'un (talk) : il dit alors les répliques de l'étape (lines) au lieu de
##   ses mots de tous les jours ;
## - toute seule, quand une condition devient vraie (until, voir QuestCondition).

## Ce que le joueur doit faire, tel que l'affichent le journal et le panneau « Ton but ».
## « {fady} » y devient le nombre de fady du chapitre.
var goal := ""
## La personne à qui parler (sa clé : « grandma_soa »...), ou "" si l'étape a une condition.
var talk := ""
## Ce qu'elle dit alors : des répliques du dialogue ({who, mood, say, do}).
var lines: Array[Dictionary] = []
## La condition qui termine l'étape, ou null si l'étape se termine en parlant.
var until: QuestCondition
## Ce que dit celui qui a confié la quête si on lui parle pendant cette étape, quand elle se
## joue ailleurs : il la rappelle (« La route, près du parc. Regarde par terre. »). Vide : il
## dit ses mots de tous les jours.
var reminder: Array[Dictionary] = []
## Vrai pendant l'enquête du chapitre : le panneau « Ton but » montre alors aussi le carnet
## et le conseil de la prochaine étape (Guidance).
var investigate := false


static func from_reader(reader: DataReader) -> QuestStep:
	var step := QuestStep.new()
	step.goal = reader.get_string("goal")
	var keys := reader.keys()
	if keys.has("talk") == keys.has("until"):
		reader.add_error("goal", "une étape a soit « talk » (une personne à qui parler), soit « until » (une condition)")
	if keys.has("talk"):
		step.talk = reader.get_string("talk")
		step.lines = read_lines(reader, "lines")
	if keys.has("until"):
		step.until = QuestCondition.parse(reader.get_string("until"), reader, "until")
	if keys.has("reminder"):
		step.reminder = read_lines(reader, "reminder")
	step.investigate = reader.get_bool("investigate", false)
	reader.reject_unknown_keys()
	return step


## Lit une liste de répliques du dialogue. L'humeur devient un StringName, comme dans GameText.
static func read_lines(reader: DataReader, key: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for entry: DataReader in reader.get_object_list(key):
		var line := {
			"who": entry.get_string("who"),
			"mood": entry.get_string_name("mood"),
			"say": entry.get_string("say"),
		}
		if entry.keys().has("do"):
			line["do"] = entry.get_string("do")
		entry.reject_unknown_keys()
		result.append(line)
	if result.is_empty():
		reader.add_error(key, "il faut au moins une réplique")
	return result
