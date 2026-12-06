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


## Pour la sauvegarde : la question (comme une hypothèse du carnet) et les réponses en texte.
func to_dict() -> Dictionary:
	var names: Array[String] = []
	for answer: SikidyRules.Answer in answers:
		names.append(SikidyRules.Answer.keys()[answer])
	return {"question": question.to_dict(), "answers": names}


## Relit une consultation sauvegardée. Les erreurs sont notées sur le lecteur.
static func from_reader(reader: DataReader) -> SikidyReading:
	var question := FadyPattern.new()
	var question_reader := reader.get_object("question")
	if question_reader != null:
		question = FadyPattern.from_reader(question_reader)
	var answers: Array[SikidyRules.Answer] = []
	for value: int in reader.get_enum_list("answers", SikidyRules.Answer):
		answers.append(value as SikidyRules.Answer)
	reader.reject_unknown_keys()
	return SikidyReading.new(question, answers)
