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
## « Jour 2/3 » : le jour en cours, sur le nombre de jours de la partie.
const DAY_NUMBER := "Jour %d/%d"
const SACRED_DAY_TAG := " (jour fady)"
const SHOES_ON := "Chaussé"
const SHOES_OFF := "Pieds nus"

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

const BREATH_LEFT := "Tu perds un souffle. Il t'en reste %d."
const BREATH_LAST := "Tu perds un souffle. C'est ton dernier : ne brise plus de fady par ignorance."
const LAST_NIGHT := "Dernière nuit. À l'aube, l'Arbre des razana te convoquera au jugement."
const SUMMONED := "L'aube se lève : l'Arbre des razana te convoque au jugement."
const WORLD_CHANGES := "Le monde change : %s"
const WORLD_CALMS := "Le monde s'apaise : %s"

const OMBIASY_HASINA := "Ton hasina : %d. L'ombiasy accepte de l'échanger."
const BUY_SEEDS := "+%d graines  (%d hasina)"
const BUY_BREATH := "+1 souffle  (%d hasina)"
const BREATH_FULL := "Souffle complet"

const OFFERING_ACCEPTED := "Tu déposes %d hasina sur le tombeau. Les razana s'apaisent (tody −%d)."
const OFFERING_NOTHING_TO_FORGIVE := "Les razana n'ont rien contre toi : garde ton hasina."
const OFFERING_NOT_ENOUGH := "Une offrande demande %d hasina. Tu n'en as que %d."

const JUDGEMENT_INTRO := "L'Arbre des razana attend %d noms. Désigne les fady qui pèsent sur cette forêt.
Chaque fausse accusation offense les ancêtres (+%d tody)."
const JUDGEMENT_COUNTER := "%d / %d noms choisis"
const JUDGEMENT_EMPTY := "Rien dans ton carnet."
const JUDGEMENT_HASINA := "Il te reste %d hasina : il retombera avec la fin de la partie."
const MAYBE := "Peut-être : %s"

const ENDING_TITLES := {
	RunRules.Ending.ALL_NAMED: "Les razana sont apaisés",
	RunRules.Ending.SOME_HIDDEN: "La forêt garde ses secrets",
	RunRules.Ending.BREATH_LOST: "Ton souffle s'éteint",
}
const ENDING_TEXTS := {
	RunRules.Ending.ALL_NAMED: "Tu as nommé chaque fady de la forêt. Les ancêtres t'ont entendu.",
	RunRules.Ending.SOME_HIDDEN: "Les ancêtres ont entendu ta parole, mais tout n'a pas été dit.",
	RunRules.Ending.BREATH_LOST: "À force de briser des fady sans les comprendre, tu t'es égaré. La forêt te rejette.",
}
const END_DAY := "Partie terminée au jour %d."
const END_NAMED := "Fady nommés devant l'Arbre des razana :"
## Le mot fady est malgache : il ne prend pas de « s » au pluriel.
const END_HIDDEN_ONE := "1 fady reste dans l'ombre."
const END_HIDDEN_MANY := "%d fady restent dans l'ombre."
const END_NONE_HIDDEN := "Aucun fady ne reste dans l'ombre."
const END_WRONG := "Fausses accusations : %d (+%d tody)."
const END_BROKEN := "Fady brisés : %d par ignorance, %d en connaissance de cause."
const END_HASINA := "Hasina : %d gagné, %d dépensé, %d perdu avec la fin de la partie. Ton savoir, lui, reste."
const END_TODY := "Tody de la forêt : %d → %d (%s)."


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
