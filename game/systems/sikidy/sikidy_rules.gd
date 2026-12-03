class_name SikidyRules
extends RefCounted
## Les règles du sikidy (GDD, section 6). Uniquement des calculs, aucun état.
## Toutes les valeurs d'équilibrage du sikidy sont réunies ici.
##
## Principe : chaque colonne est jugée SEULE. « siffler : interdit » et « la nuit : interdit »
## ne prouvent pas que « siffler la nuit » est un fady : ces éléments peuvent venir de deux
## fady différents. Le sikidy ne révèle donc jamais un fady entier, et c'est au joueur de croiser.

## Les trois colonnes de la grille, dans l'ordre d'affichage.
enum Column { ACT, SUBJECT, CIRCUMSTANCE }

## Ce qu'une colonne peut répondre.
enum Answer {
	NOT_ASKED, ## La colonne n'a pas été interrogée.
	FORBIDDEN, ## Interdit : cet élément fait partie d'au moins un fady actif.
	ALLOWED, ## Permis : cet élément ne fait partie d'aucun fady actif.
	UNKNOWN, ## Inconnu : colonne brouillée par le tody. Jamais fausse, seulement illisible.
}

## Graines au début de chaque partie (en attendant la récolte pendant l'exploration).
const STARTING_SEEDS := 12
## Prix de la première consultation, puis hausse à chaque consultation suivante : 2, 3, 4...
const BASE_COST := 2
const COST_STEP := 1
## Chance qu'une colonne soit brouillée, selon le palier de tody (dans l'ordre de TodyRules.Tier).
## GDD : au palier « Regard des ancêtres », « le sikidy se brouille parfois ».
const BLUR_CHANCE_BY_TIER: Array[float] = [0.0, 0.0, 0.25, 0.5, 0.75]


## Prix d'une consultation, sachant combien ont déjà été faites dans la partie.
static func cost_of(consultations_done: int) -> int:
	return BASE_COST + consultations_done * COST_STEP


static func blur_chance(tier: TodyRules.Tier) -> float:
	return BLUR_CHANCE_BY_TIER[tier]


## La vraie réponse d'une colonne, avant tout brouillage.
static func true_answer(question: SikidyQuestion, column: Column, active_fady: Array[FadyDefinition]) -> Answer:
	if not _is_asked(question, column):
		return Answer.NOT_ASKED
	for fady: FadyDefinition in active_fady:
		if _involves(fady.trigger, question, column):
			return Answer.FORBIDDEN
	return Answer.ALLOWED


static func _is_asked(question: SikidyQuestion, column: Column) -> bool:
	match column:
		Column.ACT:
			return question.has_act
		Column.SUBJECT:
			return not question.subject.is_empty()
		Column.CIRCUMSTANCE:
			return question.has_circumstance
	return false


## Vrai si l'élément demandé dans cette colonne fait partie du déclencheur de ce fady.
static func _involves(trigger: FadyTrigger, question: SikidyQuestion, column: Column) -> bool:
	match column:
		Column.ACT:
			return trigger.verb == question.act
		Column.SUBJECT:
			# La colonne SUR QUOI couvre à la fois la cible (le lémurien) et l'objet porté (le miel).
			return trigger.target == question.subject or trigger.item == question.subject
		Column.CIRCUMSTANCE:
			return trigger.circumstances.has(question.circumstance)
	return false
