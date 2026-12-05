class_name FadyCatalog
extends RefCounted
## Le catalogue de tous les fady possibles, chargé depuis un fichier JSON.
##
## Il sait charger, valider, retrouver et tirer des fady.
## Il ne sait rien d'un chapitre en cours : ça, c'est le rôle du FadyEngine.

## Version du format du fichier. Elle augmente quand la structure du JSON change,
## pour reconnaître (et plus tard convertir) les anciens fichiers.
const SCHEMA_VERSION := 1

## Les erreurs trouvées au chargement. Vide si le fichier est entièrement valide.
var load_errors: Array[String] = []

## Clé : id du fady. Un Dictionary garde l'ordre d'insertion, donc l'ordre du fichier :
## c'est ce qui rend un tirage reproductible avec la même graine.
var _fady_by_id: Dictionary[StringName, FadyDefinition] = {}


## Charge et valide le catalogue. Les fady invalides sont écartés, et chaque problème
## s'affiche en rouge dans le débogueur de Godot avec son emplacement exact.
static func load_from_file(path: String) -> FadyCatalog:
	var catalog := FadyCatalog.new()
	var root := DataReader.from_json_file(path, catalog.load_errors)
	if root != null:
		catalog._read_root(root)
	DataReader.report(catalog.load_errors, path)
	return catalog


func size() -> int:
	return _fady_by_id.size()


## Renvoie le fady qui porte cet id, ou null s'il n'existe pas.
func get_fady(id: StringName) -> FadyDefinition:
	return _fady_by_id.get(id)


## Tous les fady du catalogue, dans l'ordre du fichier.
func all() -> Array[FadyDefinition]:
	var result: Array[FadyDefinition] = []
	result.assign(_fady_by_id.values())
	return result


func eligible_for_region(region: StringName) -> Array[FadyDefinition]:
	var eligible: Array[FadyDefinition] = []
	for fady: FadyDefinition in _fady_by_id.values():
		if fady.regions.has(region):
			eligible.append(fady)
	return eligible


## Tire au hasard `count` fady différents parmi ceux de la région, selon leur draw_weight.
## S'il y en a moins que demandé, on les renvoie tous.
## rng : le générateur du chapitre. Même graine = même tirage.
func draw(region: StringName, count: int, rng: RandomNumberGenerator) -> Array[FadyDefinition]:
	var pool := eligible_for_region(region)
	var drawn: Array[FadyDefinition] = []
	while drawn.size() < count and not pool.is_empty():
		var weights := PackedFloat32Array()
		for fady: FadyDefinition in pool:
			weights.append(fady.draw_weight)
		var index := rng.rand_weighted(weights)
		drawn.append(pool[index])
		# Tirage sans remise : un fady tiré sort de la pioche, il ne peut pas sortir deux fois.
		pool.remove_at(index)
	return drawn


func _read_root(root: DataReader) -> void:
	var errors_before := load_errors.size()
	var version := root.get_int("schema_version")
	if load_errors.size() > errors_before:
		return
	if version != SCHEMA_VERSION:
		root.add_error("schema_version", "version %d non prise en charge (attendu : %d)" % [version, SCHEMA_VERSION])
		return
	for entry: DataReader in root.get_object_list("fady"):
		_add_entry(entry)
	root.reject_unknown_keys()


func _add_entry(entry: DataReader) -> void:
	var errors_before := load_errors.size()
	var fady := FadyDefinition.from_reader(entry)
	if load_errors.size() > errors_before:
		return # Fady invalide : on l'écarte, ses erreurs sont déjà notées.
	if _fady_by_id.has(fady.id):
		entry.add_error("id", "\"%s\" est déjà utilisé par un autre fady" % fady.id)
		return
	_fady_by_id[fady.id] = fady
