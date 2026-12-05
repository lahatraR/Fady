extends Node
## Le carnet du joueur (autoload « Notebook »), GDD sections 5, 6 et 8.
##
## Il retient quatre choses :
## - les fady CONFIRMÉS (brisés, et plus tard révélés par un PNJ) : savoir permanent ;
## - les HYPOTHÈSES du joueur (« peut-être : siffler + la nuit ») : conservées aussi ;
## - le JOURNAL du sikidy et les INDICES relevés pendant le chapitre en cours : effacés à
##   chaque nouveau chapitre, car ses fady sont autres.
##
## L'écran du carnet (NotebookPanel) ne fait qu'afficher ce que contient ce système.

const SAVE_SECTION := "notebook"

## Les hypothèses notées par le joueur, dans l'ordre où il les a écrites.
var hypotheses: Array[FadyPattern] = []
## Les consultations du sikidy du chapitre en cours.
var readings: Array[SikidyReading] = []
## Les indices relevés pendant le chapitre en cours, sans doublon, dans l'ordre de découverte.
var clues_found: Array[String] = []

## Les fady confirmés. Seules les clés comptent : c'est la façon habituelle
## d'écrire un « ensemble » (set) en GDScript.
var _confirmed: Dictionary[StringName, bool] = {}


func _ready() -> void:
	_load()
	EventBus.fady_broken.connect(_on_fady_broken)
	EventBus.sikidy_consulted.connect(_on_sikidy_consulted)
	EventBus.clue_found.connect(_on_clue_found)
	EventBus.profile_reset.connect(_load)


## Un chapitre commence : le journal du sikidy et les indices repartent de zéro.
## Le savoir (fady confirmés, hypothèses), lui, reste.
func start_chapter() -> void:
	readings.clear()
	clues_found.clear()


func is_confirmed(fady_id: StringName) -> bool:
	return _confirmed.has(fady_id)


func confirmed_count() -> int:
	return _confirmed.size()


## Les fady confirmés, tels que décrits dans le catalogue. Un id que le catalogue ne
## connaît plus (fady retiré du jeu) est ignoré.
func confirmed_fady() -> Array[FadyDefinition]:
	var catalog: FadyCatalog = FadyEngine.catalog
	var result: Array[FadyDefinition] = []
	for fady_id: StringName in _confirmed:
		var fady := catalog.get_fady(fady_id)
		if fady != null:
			result.append(fady)
	return result


## Confirme un fady. Plus tard, le sikidy et les PNJ pourront aussi l'appeler.
func confirm(fady_id: StringName) -> void:
	if _confirmed.has(fady_id):
		return
	_confirmed[fady_id] = true
	_save()


## Note une hypothèse. Refusée si elle est vide ou déjà notée.
## Renvoie vrai si elle a été ajoutée.
func add_hypothesis(pattern: FadyPattern) -> bool:
	if pattern.is_empty():
		return false
	for existing: FadyPattern in hypotheses:
		if existing.equals(pattern):
			return false
	hypotheses.append(pattern)
	_save()
	return true


func remove_hypothesis(index: int) -> void:
	if index < 0 or index >= hypotheses.size():
		return
	hypotheses.remove_at(index)
	_save()


## Vrai si l'hypothèse décrit un fady déjà confirmé : le joueur avait vu juste.
func is_hypothesis_confirmed(pattern: FadyPattern) -> bool:
	for fady: FadyDefinition in confirmed_fady():
		if pattern.matches_trigger(fady.trigger):
			return true
	return false


## Briser un fady le confirme : désormais, le joueur sait qu'il existe (GDD, section 5).
func _on_fady_broken(fady: FadyDefinition, _action: PlayerAction, _deliberate: bool) -> void:
	confirm(fady.id)


func _on_sikidy_consulted(reading: SikidyReading) -> void:
	readings.append(reading)


func _on_clue_found(text: String) -> void:
	if not clues_found.has(text):
		clues_found.append(text)


func _save() -> void:
	var saved_hypotheses: Array[Dictionary] = []
	for pattern: FadyPattern in hypotheses:
		saved_hypotheses.append(pattern.to_dict())
	SaveManager.set_section(SAVE_SECTION, {
		"confirmed_fady": _confirmed.keys(),
		"hypotheses": saved_hypotheses,
	})


func _load() -> void:
	_confirmed.clear()
	hypotheses.clear()
	readings.clear()
	clues_found.clear()
	var data: Dictionary = SaveManager.get_section(SAVE_SECTION)
	if data.is_empty():
		return
	var errors: Array[String] = []
	var reader := DataReader.new(data, SAVE_SECTION, errors)
	for fady_id: StringName in reader.get_string_name_list("confirmed_fady"):
		_confirmed[fady_id] = true
	# Les sauvegardes faites avant le carnet n'ont pas d'hypothèses : le champ est facultatif.
	# Ajouter un champ facultatif ne casse aucune ancienne sauvegarde : pas besoin de changer
	# la version du format.
	for entry: DataReader in reader.get_object_list("hypotheses", false):
		var errors_before := errors.size()
		var pattern := FadyPattern.from_reader(entry)
		if errors.size() == errors_before and not pattern.is_empty():
			hypotheses.append(pattern)
	reader.reject_unknown_keys()
	DataReader.report(errors, "sauvegarde")
