class_name QuestCatalog
extends RefCounted
## Toutes les quêtes du jeu, chargées depuis data/quests.json (comme le catalogue des fady).
##
## Écrire une quête ne demande aucune ligne de code : on l'ajoute au fichier. Les erreurs
## (champ manquant, condition mal écrite, faute de frappe) s'affichent en rouge dans le
## débogueur, avec leur emplacement exact, et la quête fautive est écartée.

const PATH := "res://data/quests.json"
const SCHEMA_VERSION := 1

## Les erreurs trouvées au chargement. Vide si le fichier est entièrement valide.
var load_errors: Array[String] = []
## Clé : id de la quête. Dans l'ordre du fichier : c'est l'ordre du journal.
var _quests: Dictionary[StringName, QuestDefinition] = {}


static func load_from_file(path: String = PATH) -> QuestCatalog:
	var catalog := QuestCatalog.new()
	var root := DataReader.from_json_file(path, catalog.load_errors)
	if root != null:
		catalog._read_root(root)
	DataReader.report(catalog.load_errors, path)
	return catalog


func size() -> int:
	return _quests.size()


## La quête qui porte cet id, ou null.
func get_quest(id: StringName) -> QuestDefinition:
	return _quests.get(id)


## Toutes les quêtes, dans l'ordre du fichier.
func all() -> Array[QuestDefinition]:
	var result: Array[QuestDefinition] = []
	result.assign(_quests.values())
	return result


## Les faits qu'au moins une quête attend (« acted:take:honey »...) : le journal ne retient
## que ceux-là.
func awaited_facts() -> Array[String]:
	var facts: Array[String] = []
	for quest: QuestDefinition in _quests.values():
		for step: QuestStep in quest.steps:
			if step.until != null and not step.until.fact.is_empty() and not facts.has(step.until.fact):
				facts.append(step.until.fact)
	return facts


func _read_root(root: DataReader) -> void:
	var errors_before := load_errors.size()
	var version := root.get_int("schema_version")
	if load_errors.size() > errors_before:
		return
	if version != SCHEMA_VERSION:
		root.add_error("schema_version", "version %d non prise en charge (attendu : %d)" % [version, SCHEMA_VERSION])
		return
	for entry: DataReader in root.get_object_list("quests"):
		_add_entry(entry)
	root.reject_unknown_keys()


func _add_entry(entry: DataReader) -> void:
	var errors_before := load_errors.size()
	var quest := QuestDefinition.from_reader(entry)
	if load_errors.size() > errors_before:
		return # Quête invalide : on l'écarte, ses erreurs sont déjà notées.
	if _quests.has(quest.id):
		entry.add_error("id", "\"%s\" est déjà utilisé par une autre quête" % quest.id)
		return
	_quests[quest.id] = quest
