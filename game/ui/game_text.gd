class_name GameText
extends RefCounted
## Les textes affichés au joueur, réunis au même endroit.
##
## Pour le prototype, ils sont en français et écrits ici. Plus tard, ils passeront par le
## système de traduction de Godot (français, anglais) : les écrans qui les utilisent
## n'auront pas à changer.

const VERBS := {
	PlayerAction.Verb.ENTER: "entrer",
	PlayerAction.Verb.TOUCH: "toucher",
	PlayerAction.Verb.POINT_AT: "pointer du doigt",
	PlayerAction.Verb.WHISTLE: "siffler",
	PlayerAction.Verb.DIG: "creuser",
	PlayerAction.Verb.CROSS: "traverser",
	PlayerAction.Verb.KILL: "tuer",
	PlayerAction.Verb.EAT: "manger",
	PlayerAction.Verb.GIVE: "offrir",
	PlayerAction.Verb.SAY: "prononcer",
	PlayerAction.Verb.INTERRUPT: "couper la parole",
	PlayerAction.Verb.TURN_BACK: "se retourner",
	PlayerAction.Verb.TAKE: "prendre",
}

## Les choses et les êtres que le joueur peut interroger. Liste provisoire : plus tard,
## ce seront ceux qu'il a réellement rencontrés pendant l'exploration.
const SUBJECTS := {
	&"lemur": "lémurien",
	&"fosa": "fosa",
	&"tomb": "tombeau",
	&"sacred_wood": "bois sacré",
	&"river": "rivière",
	&"honey": "miel",
	&"spirit_name": "nom d'un esprit",
	&"elder": "ancien",
	&"villager": "villageois",
	&"field": "rizière",
	&"altar": "autel",
}

const CIRCUMSTANCES := {
	PlayerAction.Circumstance.NIGHT: "la nuit",
	PlayerAction.Circumstance.SACRED_DAY: "un jour fady",
	PlayerAction.Circumstance.WEARING_SHOES: "chaussé",
	PlayerAction.Circumstance.LEFT_HAND: "main gauche",
	PlayerAction.Circumstance.LEAVING_SACRED_PLACE: "en sortant d'un lieu saint",
}

const PHASE_DAY := "Jour"
const PHASE_NIGHT := "Nuit"
const NIGHT_FALLS := "La nuit tombe sur la forêt."
const DAY_BREAKS := "Le jour se lève."
const SACRED_DAY_BREAKS := "Le jour se lève. Aujourd'hui est un jour fady."
const DAY_NUMBER := "Jour %d"
const SACRED_DAY_TAG := " (jour fady)"
const SHOES_ON := "Chaussé"
const SHOES_OFF := "Pieds nus"
const HANDS_FREE := "Mains libres"
const CARRYING := "Porte : %s"

const SIKIDY_ANSWERS := {
	SikidyRules.Answer.NOT_ASKED: "",
	SikidyRules.Answer.FORBIDDEN: "INTERDIT",
	SikidyRules.Answer.ALLOWED: "permis",
	SikidyRules.Answer.UNKNOWN: "inconnu",
}

const NOTEBOOK_EMPTY := "Rien pour l'instant."
const HYPOTHESIS_SUSPECTED := "soupçonné"
const HYPOTHESIS_CONFIRMED := "confirmé"
const FADY_NOTED := "Ce fady est maintenant dans ton carnet (Tab)."


## Un motif en clair : « siffler + la nuit ». Les colonnes vides sont omises.
static func describe_pattern(pattern: FadyPattern) -> String:
	var parts: PackedStringArray = []
	for label: String in element_labels(pattern):
		if not label.is_empty():
			parts.append(label)
	return " + ".join(parts)


## Le texte de chaque colonne d'un motif, dans l'ordre de SikidyRules.Column ("" si vide).
static func element_labels(pattern: FadyPattern) -> Array[String]:
	var act: String = VERBS[pattern.act] if pattern.has_act else ""
	var subject: String = SUBJECTS.get(pattern.subject, String(pattern.subject))
	var circumstance: String = CIRCUMSTANCES[pattern.circumstance] if pattern.has_circumstance else ""
	return [act, subject, circumstance]


## Une consultation en clair : « siffler : INTERDIT  ·  la nuit : inconnu ».
static func describe_reading(reading: SikidyReading) -> String:
	var parts: PackedStringArray = []
	var labels := element_labels(reading.question)
	for column: int in labels.size():
		if not labels[column].is_empty():
			parts.append("%s : %s" % [labels[column], SIKIDY_ANSWERS[reading.answers[column]]])
	return "  ·  ".join(parts)
