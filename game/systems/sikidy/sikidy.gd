extends Node
## Le sikidy, l'outil de déduction (autoload « Sikidy »), GDD section 6.
##
## Le joueur paie des graines et pose une question de 3 éléments, un par colonne.
## Chaque colonne répond seule : interdit, permis, ou inconnu si le tody la brouille.
## Le sikidy ne ment jamais : c'est la condition pour que la déduction reste juste.
##
## Les règles (prix, brouillage, réponses) sont dans SikidyRules. Ici, on tient l'état
## du chapitre : graines restantes et nombre de consultations. Il est sauvegardé : quitter
## puis reprendre le chapitre ne rend pas de graines (ni ne change le brouillage à venir).

const SAVE_SECTION := "sikidy"

## Graines restantes pour ce chapitre.
var seeds := 0
## Consultations déjà faites dans ce chapitre : le prix monte à chaque fois.
var consultations_done := 0
## Générateur aléatoire du brouillage, propre au sikidy (voir start_chapter).
var _rng: RandomNumberGenerator
## La clé du chapitre en cours (Chapter.key_of), ou "" : rien n'est alors sauvegardé.
var _chapter_key := ""
## Ce que la sauvegarde garde du chapitre commencé.
var _saved: Dictionary = {}


func _ready() -> void:
	_load()
	EventBus.profile_reset.connect(_load)


## Prépare le sikidy pour un chapitre qui commence.
## rng : un générateur réservé au sikidy, pour que le brouillage ne décale pas les autres
## tirages du chapitre (et inversement).
## key : la clé du chapitre. Si la sauvegarde le connaît, il reprend où il en était.
func start_chapter(rng: RandomNumberGenerator, key: String = "") -> void:
	_rng = rng
	seeds = SikidyRules.STARTING_SEEDS
	consultations_done = 0
	_chapter_key = key
	if not key.is_empty() and _saved.get("key", "") == key:
		_restore(_saved)
	_save()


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
	_save()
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
	_save()
	EventBus.sikidy_consulted.emit(SikidyReading.new(question, answers))
	return answers


func _save() -> void:
	if _chapter_key.is_empty():
		return
	# L'état du générateur est un entier de 64 bits : en texte, pour que le JSON (qui ne
	# garde que 53 bits d'un nombre) ne l'arrondisse pas.
	_saved = {
		"key": _chapter_key,
		"seeds": seeds,
		"consultations": consultations_done,
		"rng": str(_rng.state),
	}
	SaveManager.set_section(SAVE_SECTION, _saved)


func _restore(data: Dictionary) -> void:
	var errors: Array[String] = []
	var reader := DataReader.new(data, SAVE_SECTION, errors)
	reader.get_string("key")
	seeds = maxi(reader.get_int("seeds"), 0)
	consultations_done = maxi(reader.get_int("consultations"), 0)
	var state := reader.get_string("rng")
	if state.is_valid_int():
		_rng.state = state.to_int()
	else:
		reader.add_error("rng", "nombre entier attendu")
	reader.reject_unknown_keys()
	DataReader.report(errors, "sauvegarde")


func _load() -> void:
	_saved = SaveManager.get_section(SAVE_SECTION)
