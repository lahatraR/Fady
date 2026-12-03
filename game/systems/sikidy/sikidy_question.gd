class_name SikidyQuestion
extends RefCounted
## Une question posée au sikidy : au plus un élément par colonne (acte, chose, circonstance).
## Une colonne laissée vide n'est pas interrogée.
##
##   var question := (
##       SikidyQuestion.new()
##       .about_act(PlayerAction.Verb.WHISTLE)
##       .about_circumstance(PlayerAction.Circumstance.NIGHT)
##   )

## Colonne ACTE : le verbe interrogé (seulement si has_act).
var has_act := false
var act: PlayerAction.Verb
## Colonne SUR QUOI : une cible ou un objet (&"lemur", &"honey"...). Vide = non interrogée.
var subject: StringName
## Colonne CIRCONSTANCE : la circonstance interrogée (seulement si has_circumstance).
var has_circumstance := false
var circumstance: PlayerAction.Circumstance


func about_act(p_act: PlayerAction.Verb) -> SikidyQuestion:
	act = p_act
	has_act = true
	return self


func about_subject(p_subject: StringName) -> SikidyQuestion:
	subject = p_subject
	return self


func about_circumstance(p_circumstance: PlayerAction.Circumstance) -> SikidyQuestion:
	circumstance = p_circumstance
	has_circumstance = true
	return self


## Vrai si aucune colonne n'est interrogée.
func is_empty() -> bool:
	return not has_act and subject.is_empty() and not has_circumstance
