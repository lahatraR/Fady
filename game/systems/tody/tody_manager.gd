extends Node
## Hasina et tody (autoload « TodyManager »), GDD section 7.
##
## - Le hasina est le pouvoir du joueur PENDANT un chapitre. Il repart de zéro à chaque chapitre.
## - Le tody est la dette envers les ancêtres : une jauge par région, conservée d'un chapitre
##   à l'autre. C'est la mémoire du monde.
##
## Le hasina se dépense : graines et souffle chez l'ombiasy, offrandes au tombeau.
##
## Les calculs (combien gagner, quel palier, quel prix) sont dans TodyRules et HasinaRules.
## Ici, on tient seulement les compteurs et on les sauvegarde.

const SAVE_SECTION := "tody"

## Hasina du chapitre en cours (jamais sauvegardé).
var hasina := 0
## Hasina gagné depuis le début du chapitre, dépenses comprises (pour le bilan).
var hasina_earned := 0
## Région du chapitre en cours : c'est elle qui reçoit le tody des transgressions.
var current_region: StringName
var _tody_by_region: Dictionary[StringName, int] = {}
## Les fady déjà brisés dans ce chapitre : les briser encore ne rapporte plus de hasina.
var _broken_this_chapter: Array[StringName] = []


func _ready() -> void:
	_load()
	EventBus.fady_broken.connect(_on_fady_broken)
	EventBus.profile_reset.connect(_load)


## Commence un chapitre dans cette région. Le hasina repart de zéro, le tody reste.
func start_chapter(region: StringName) -> void:
	current_region = region
	hasina = 0
	hasina_earned = 0
	_broken_this_chapter.clear()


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


## Paie ce prix en hasina. Renvoie faux, sans rien prendre, si le joueur n'a pas de quoi.
func spend_hasina(price: int) -> bool:
	if not HasinaRules.can_afford(hasina, price):
		return false
	hasina -= price
	return true


## Dépose une offrande aux razana pour la région du chapitre : si elle est acceptée, le
## hasina est payé et le tody baisse. Renvoie la réponse des razana.
func make_offering() -> HasinaRules.Offering:
	var tody := tody_of(current_region)
	var answer := HasinaRules.judge_offering(hasina, tody)
	if answer == HasinaRules.Offering.ACCEPTED:
		hasina -= HasinaRules.OFFERING_PRICE
		_tody_by_region[current_region] = tody - HasinaRules.offering_relief(tody)
		_save()
	return answer


func _on_fady_broken(fady: FadyDefinition, _action: PlayerAction, deliberate: bool) -> void:
	assert(not current_region.is_empty(), "TodyManager.start_chapter() doit être appelé en début de chapitre")
	var gain := TodyRules.hasina_gain(fady, deliberate, _broken_this_chapter.has(fady.id))
	hasina += gain
	hasina_earned += gain
	if not _broken_this_chapter.has(fady.id):
		_broken_this_chapter.append(fady.id)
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
