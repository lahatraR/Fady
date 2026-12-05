class_name SikidyReading
extends RefCounted
## Une consultation du sikidy : la question posée et la réponse de chaque colonne.
## Le carnet en garde la liste pendant le chapitre.

var question: FadyPattern
## Une réponse par colonne, dans l'ordre de SikidyRules.Column.
var answers: Array[SikidyRules.Answer] = []


func _init(p_question: FadyPattern, p_answers: Array[SikidyRules.Answer]) -> void:
	question = p_question
	answers = p_answers
