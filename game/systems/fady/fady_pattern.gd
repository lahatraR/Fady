class_name FadyPattern
extends RefCounted
## Un motif de fady : au plus un élément par colonne (acte, chose, circonstance), chacun
## facultatif. Par exemple « siffler + la nuit », ou « tuer + lémurien ».
##
## Deux usages, une seule structure :
## - la question posée au sikidy (une colonne vide n'est pas interrogée) ;
## - une hypothèse notée dans le carnet (« peut-être : ne pas siffler la nuit »).
##
##   var pattern := (
##       FadyPattern.new()
##       .about_act(PlayerAction.Verb.WHISTLE)
##       .about_circumstance(PlayerAction.Circumstance.NIGHT)
##   )

## Colonne ACTE : le verbe (seulement si has_act).
var has_act := false
var act: PlayerAction.Verb
## Colonne SUR QUOI : une cible ou un objet (&"lemur", &"honey"...). Vide = colonne vide.
var subject: StringName
## Colonne CIRCONSTANCE (seulement si has_circumstance).
var has_circumstance := false
var circumstance: PlayerAction.Circumstance


func about_act(p_act: PlayerAction.Verb) -> FadyPattern:
	act = p_act
	has_act = true
	return self


func about_subject(p_subject: StringName) -> FadyPattern:
	subject = p_subject
	return self


func about_circumstance(p_circumstance: PlayerAction.Circumstance) -> FadyPattern:
	circumstance = p_circumstance
	has_circumstance = true
	return self


## Vrai si aucune colonne n'est remplie.
func is_empty() -> bool:
	return not has_act and subject.is_empty() and not has_circumstance


## Vrai si ce motif décrit ce déclencheur de fady : le même acte, une chose qu'il concerne
## (sa cible ou l'objet porté), et la même circonstance (ou aucune des deux côtés).
## Sert à reconnaître une hypothèse juste dans le carnet.
func matches_trigger(trigger: FadyTrigger) -> bool:
	if not has_act or act != trigger.verb:
		return false
	var trigger_subjects: Array[StringName] = []
	for trigger_subject: StringName in [trigger.target, trigger.item]:
		if not trigger_subject.is_empty():
			trigger_subjects.append(trigger_subject)
	if subject.is_empty() != trigger_subjects.is_empty():
		return false
	if not subject.is_empty() and not trigger_subjects.has(subject):
		return false
	if has_circumstance == trigger.circumstances.is_empty():
		return false
	return not has_circumstance or trigger.circumstances.has(circumstance)


## Le motif en données simples, pour la sauvegarde. Les enums sont écrits par leur NOM
## (« WHISTLE ») et non par leur numéro : la sauvegarde reste juste même si l'enum s'allonge.
func to_dict() -> Dictionary:
	var data := {}
	if has_act:
		data["act"] = PlayerAction.Verb.keys()[act]
	if not subject.is_empty():
		data["subject"] = String(subject)
	if has_circumstance:
		data["circumstance"] = PlayerAction.Circumstance.keys()[circumstance]
	return data


## Deux motifs sont égaux s'ils remplissent les mêmes colonnes avec les mêmes éléments.
func equals(other: FadyPattern) -> bool:
	return to_dict() == other.to_dict()


## Relit un motif écrit par to_dict().
static func from_reader(reader: DataReader) -> FadyPattern:
	var pattern := FadyPattern.new()
	var act_value := reader.get_optional_enum("act", PlayerAction.Verb)
	if act_value >= 0:
		pattern.about_act(act_value as PlayerAction.Verb)
	pattern.subject = reader.get_string_name("subject", false)
	var circumstance_value := reader.get_optional_enum("circumstance", PlayerAction.Circumstance)
	if circumstance_value >= 0:
		pattern.about_circumstance(circumstance_value as PlayerAction.Circumstance)
	reader.reject_unknown_keys()
	return pattern
