extends Node
## Hasina et tody (autoload « TodyManager »), GDD section 7.
##
## - Le hasina est le pouvoir du joueur PENDANT un chapitre. Il repart de zéro à chaque
##   nouveau chapitre ; il est gardé si l'on quitte puis reprend le même chapitre.
##   Il se gagne en brisant des fady, et en aidant sa famille (les quêtes).
## - Le tody est la dette envers les ancêtres : une jauge par région, conservée d'un chapitre
##   à l'autre. C'est la mémoire du monde.
##
## Le hasina se dépense : graines et souffle chez l'ombiasy, offrandes au tombeau.
##
## Les calculs (combien gagner, quel palier, quel prix) sont dans TodyRules et HasinaRules.
## Ici, on tient seulement les compteurs et on les sauvegarde.

const SAVE_SECTION := "tody"

## Hasina du chapitre en cours.
var hasina := 0
## Hasina gagné depuis le début du chapitre, dépenses comprises (pour le bilan).
var hasina_earned := 0
## Région du chapitre en cours : c'est elle qui reçoit le tody des transgressions.
var current_region: StringName
var _tody_by_region: Dictionary[StringName, int] = {}
## Les fady déjà brisés dans ce chapitre : les briser encore ne rapporte plus de hasina.
var _broken_this_chapter: Array[StringName] = []
## La clé du chapitre en cours (Chapter.key_of), ou "" : son hasina n'est alors pas sauvegardé.
var _chapter_key := ""
## Ce que la sauvegarde garde du chapitre commencé : sa clé, son hasina.
var _saved_chapter: Dictionary = {}


func _ready() -> void:
	_load()
	EventBus.fady_broken.connect(_on_fady_broken)
	EventBus.profile_reset.connect(_load)


## Commence un chapitre dans cette région. Le hasina repart de zéro, le tody reste. Si la
## sauvegarde connaît ce chapitre (même clé), il reprend avec le hasina qu'il avait.
func start_chapter(region: StringName, key: String = "") -> void:
	current_region = region
	hasina = 0
	hasina_earned = 0
	_broken_this_chapter.clear()
	_chapter_key = key
	if not key.is_empty() and _saved_chapter.get("key", "") == key:
		_restore_chapter(_saved_chapter)
	_save()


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
	_save()
	return true


## Le joueur reçoit du hasina pour une autre raison qu'un fady brisé (une quête accomplie).
func gain_hasina(amount: int) -> void:
	hasina += amount
	hasina_earned += amount
	_save()


## Dépose une offrande aux razana pour la région du chapitre : si elle est acceptée, le
## hasina est payé et le tody baisse. Renvoie la réponse des razana.
func make_offering() -> HasinaRules.Offering:
	var tody := tody_of(current_region)
	var answer := HasinaRules.judge_offering(hasina, tody)
	if answer == HasinaRules.Offering.ACCEPTED:
		hasina -= HasinaRules.OFFERING_PRICE
		_tody_by_region[current_region] = tody - HasinaRules.offering_relief(tody)
		_save()
	EventBus.offering_made.emit(answer)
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
	if not _chapter_key.is_empty():
		_saved_chapter = {
			"key": _chapter_key,
			"hasina": hasina,
			"earned": hasina_earned,
			# Une copie : start_chapter vide la liste avant de relire ce qui est sauvegardé.
			"broken": _broken_this_chapter.duplicate(),
		}
	var data := {"by_region": _tody_by_region}
	if not _saved_chapter.is_empty():
		data["chapter"] = _saved_chapter
	SaveManager.set_section(SAVE_SECTION, data)


func _restore_chapter(data: Dictionary) -> void:
	var errors: Array[String] = []
	var reader := DataReader.new(data, SAVE_SECTION + ".chapter", errors)
	reader.get_string("key")
	hasina = maxi(reader.get_int("hasina"), 0)
	hasina_earned = maxi(reader.get_int("earned"), hasina)
	_broken_this_chapter.assign(reader.get_string_name_list("broken"))
	reader.reject_unknown_keys()
	DataReader.report(errors, "sauvegarde")


func _load() -> void:
	_tody_by_region.clear()
	_saved_chapter = {}
	var data: Dictionary = SaveManager.get_section(SAVE_SECTION)
	if data.is_empty():
		return
	var errors: Array[String] = []
	var reader := DataReader.new(data, SAVE_SECTION, errors)
	var by_region := reader.get_object("by_region")
	if by_region != null:
		for region: String in by_region.keys():
			_tody_by_region[StringName(region)] = by_region.get_int(region)
	# Le chapitre commencé : relu à son début (start_chapter), s'il a la même clé.
	if reader.keys().has("chapter"):
		var chapter := reader.get_object("chapter")
		if chapter != null:
			_saved_chapter = chapter.raw()
	reader.reject_unknown_keys()
	DataReader.report(errors, "sauvegarde")
