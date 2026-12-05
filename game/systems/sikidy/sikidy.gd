extends Node
## Le sikidy, l'outil de déduction (autoload « Sikidy »), GDD section 6.
##
## Le joueur paie des graines et pose une question de 3 éléments, un par colonne.
## Chaque colonne répond seule : interdit, permis, ou inconnu si le tody la brouille.
## Le sikidy ne ment jamais : c'est la condition pour que la déduction reste juste.
##
## Les règles (prix, brouillage, réponses) sont dans SikidyRules. Ici, on tient l'état
## du chapitre : graines restantes et nombre de consultations.

## Graines restantes pour ce chapitre.
var seeds := 0
## Consultations déjà faites dans ce chapitre : le prix monte à chaque fois.
var consultations_done := 0
## Générateur aléatoire du brouillage, propre au sikidy (voir start_chapter).
var _rng: RandomNumberGenerator


## Prépare le sikidy pour un chapitre qui commence.
## rng : un générateur réservé au sikidy, pour que le brouillage ne décale pas les autres
## tirages du chapitre (et inversement).
func start_chapter(rng: RandomNumberGenerator) -> void:
	_rng = rng
	seeds = SikidyRules.STARTING_SEEDS
	consultations_done = 0


func next_cost() -> int:
	return SikidyRules.cost_of(consultations_done)


func can_consult() -> bool:
	return seeds >= next_cost()


## Achète une poignée de graines à l'ombiasy avec du hasina (prix dans HasinaRules).
## Renvoie faux, sans rien changer, si le joueur n'a pas assez de hasina.
func buy_seeds() -> bool:
	if not TodyManager.spend_hasina(HasinaRules.SEED_BUNDLE_PRICE):
		return false
	seeds += HasinaRules.SEED_BUNDLE_SIZE
	return true


## Consulte le sikidy et paie le prix. Appeler can_consult() avant.
## Renvoie une réponse par colonne, dans l'ordre de SikidyRules.Column, et l'annonce sur
## l'EventBus (le carnet en garde la trace).
func consult(question: FadyPattern) -> Array[SikidyRules.Answer]:
	assert(can_consult(), "Pas assez de graines : vérifier can_consult() avant d'appeler consult().")
	seeds -= next_cost()
	consultations_done += 1
	var active_fady: Array[FadyDefinition] = FadyEngine.active_fady
	var tier: TodyRules.Tier = TodyManager.tier_of(TodyManager.current_region)
	var blur_chance := SikidyRules.blur_chance(tier)
	var answers: Array[SikidyRules.Answer] = []
	for column: SikidyRules.Column in SikidyRules.Column.values():
		var answer := SikidyRules.true_answer(question, column, active_fady)
		# Le brouillage remplace une réponse par « inconnu », il ne la fausse jamais.
		if answer != SikidyRules.Answer.NOT_ASKED and _rng.randf() < blur_chance:
			answer = SikidyRules.Answer.UNKNOWN
		answers.append(answer)
	EventBus.sikidy_consulted.emit(SikidyReading.new(question, answers))
	return answers
