extends Node
## Hasina et tody (autoload « TodyManager »), GDD section 7.
##
## - Le hasina est le pouvoir du joueur PENDANT une partie. Il repart de zéro à chaque partie.
## - Le tody est la dette envers les ancêtres : une jauge par région, conservée d'une partie
##   à l'autre. C'est la mémoire du monde.
##
## Les calculs (combien gagner, quel palier) sont dans TodyRules. Ici, on tient seulement
## les compteurs et on les sauvegarde.

const SAVE_SECTION := "tody"

## Hasina de la partie en cours (jamais sauvegardé).
var hasina := 0
## Région de la partie en cours : c'est elle qui reçoit le tody des transgressions.
var current_region: StringName
var _tody_by_region: Dictionary[StringName, int] = {}


func _ready() -> void:
	_load()
	EventBus.fady_broken.connect(_on_fady_broken)
	EventBus.profile_reset.connect(_load)


## Commence une partie dans cette région. Le hasina repart de zéro, le tody reste.
func start_run(region: StringName) -> void:
	current_region = region
	hasina = 0


func tody_of(region: StringName) -> int:
	return _tody_by_region.get(region, 0)


## La jauge globale est la somme des régions. On la calcule au lieu de la stocker :
## elle ne peut ainsi jamais être en désaccord avec les jauges régionales.
func global_tody() -> int:
	var total := 0
	for value: int in _tody_by_region.values():
		total += value
	return total


## Ajoute du tody à une région pour une autre raison qu'un fady brisé (une fausse
## accusation au jugement des razana, par exemple).
func add_tody(region: StringName, amount: int) -> void:
	_tody_by_region[region] = tody_of(region) + amount
	_save()


func tier_of(region: StringName) -> TodyRules.Tier:
	return TodyRules.tier_for(tody_of(region))


func _on_fady_broken(fady: FadyDefinition, _action: PlayerAction, deliberate: bool) -> void:
	assert(not current_region.is_empty(), "TodyManager.start_run() doit être appelé en début de partie")
	hasina += TodyRules.hasina_gain(fady, deliberate)
	_tody_by_region[current_region] = tody_of(current_region) + TodyRules.tody_gain(fady, deliberate)
	_save()


func _save() -> void:
	SaveManager.set_section(SAVE_SECTION, {"by_region": _tody_by_region})


func _load() -> void:
	_tody_by_region.clear()
	var data: Dictionary = SaveManager.get_section(SAVE_SECTION)
	if data.is_empty():
		return
	var errors: Array[String] = []
	var reader := DataReader.new(data, SAVE_SECTION, errors)
	var by_region := reader.get_object("by_region")
	if by_region != null:
		for region: String in by_region.keys():
			_tody_by_region[StringName(region)] = by_region.get_int(region)
	reader.reject_unknown_keys()
	DataReader.report(errors, "sauvegarde")
