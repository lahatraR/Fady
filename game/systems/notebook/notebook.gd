extends Node
## Le carnet du joueur (autoload « Notebook »), GDD sections 5, 6 et 8.
##
## Il retient quatre choses :
## - les fady CONFIRMÉS (brisés, et plus tard révélés par un PNJ) : savoir permanent ;
## - les HYPOTHÈSES du joueur (« peut-être : siffler + la nuit ») : conservées aussi ;
## - le JOURNAL du sikidy et les INDICES relevés pendant le chapitre en cours : effacés à
##   chaque nouveau chapitre, car ses fady sont autres ; gardés si l'on quitte puis reprend
##   le même chapitre.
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
## La clé du chapitre en cours (Chapter.key_of), ou "" : ses indices ne sont pas sauvegardés.
var _chapter_key := ""
## Ce que la sauvegarde garde du chapitre commencé : sa clé, ses indices, ses consultations.
var _saved_chapter: Dictionary = {}


func _ready() -> void:
	_load()
	EventBus.fady_broken.connect(_on_fady_broken)
	EventBus.sikidy_consulted.connect(_on_sikidy_consulted)
	EventBus.clue_found.connect(_on_clue_found)
	EventBus.profile_reset.connect(_load)


## Un chapitre commence : le journal du sikidy et les indices repartent de zéro. Le savoir
## (fady confirmés, hypothèses), lui, reste. Si la sauvegarde connaît ce chapitre (même
## clé), il reprend avec ses indices et ses consultations.
func start_chapter(key: String = "") -> void:
	readings.clear()
	clues_found.clear()
	_chapter_key = key
	if not key.is_empty() and _saved_chapter.get("key", "") == key:
		_restore_chapter(_saved_chapter)
	_save()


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
	_save()


func _on_clue_found(text: String) -> void:
	if not clues_found.has(text):
		clues_found.append(text)
		_save()


func _save() -> void:
	var saved_hypotheses: Array[Dictionary] = []
	for pattern: FadyPattern in hypotheses:
		saved_hypotheses.append(pattern.to_dict())
	if not _chapter_key.is_empty():
		var saved_readings: Array[Dictionary] = []
		for reading: SikidyReading in readings:
			saved_readings.append(reading.to_dict())
		# Une copie : start_chapter vide clues_found avant de relire ce qui est sauvegardé.
		_saved_chapter = {"key": _chapter_key, "clues": clues_found.duplicate(), "readings": saved_readings}
	var data := {
		"confirmed_fady": _confirmed.keys(),
		"hypotheses": saved_hypotheses,
	}
	if not _saved_chapter.is_empty():
		data["chapter"] = _saved_chapter
	SaveManager.set_section(SAVE_SECTION, data)


func _restore_chapter(data: Dictionary) -> void:
	var errors: Array[String] = []
	var reader := DataReader.new(data, SAVE_SECTION + ".chapter", errors)
	reader.get_string("key")
	for clue: StringName in reader.get_string_name_list("clues"):
		if not clues_found.has(String(clue)):
			clues_found.append(String(clue))
	for entry: DataReader in reader.get_object_list("readings"):
		var errors_before := errors.size()
		var reading := SikidyReading.from_reader(entry)
		if errors.size() == errors_before:
			readings.append(reading)
	reader.reject_unknown_keys()
	DataReader.report(errors, "sauvegarde")


func _load() -> void:
	_confirmed.clear()
	hypotheses.clear()
	readings.clear()
	clues_found.clear()
	_saved_chapter = {}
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
	# Le chapitre commencé : relu à son début (start_chapter), s'il a la même clé.
	if reader.keys().has("chapter"):
		var chapter := reader.get_object("chapter")
		if chapter != null:
			_saved_chapter = chapter.raw()
	reader.reject_unknown_keys()
	DataReader.report(errors, "sauvegarde")
