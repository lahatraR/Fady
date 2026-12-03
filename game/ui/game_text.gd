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
