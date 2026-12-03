extends Node
## Le carnet du joueur (autoload « Notebook »).
##
## Pour l'instant, il retient une seule chose : les fady que le joueur a CONFIRMÉS.
## Les hypothèses (« peut-être : ne pas siffler la nuit ») viendront avec l'écran du carnet.
## Ce savoir est permanent (GDD, section 8) : il survit à la mort et à la fin de partie.

const SAVE_SECTION := "notebook"

## Les fady confirmés. Seules les clés comptent : c'est la façon habituelle
## d'écrire un « ensemble » (set) en GDScript.
var _confirmed: Dictionary[StringName, bool] = {}


func _ready() -> void:
	_load()
	EventBus.fady_broken.connect(_on_fady_broken)
	EventBus.profile_reset.connect(_load)


func is_confirmed(fady_id: StringName) -> bool:
	return _confirmed.has(fady_id)


func confirmed_count() -> int:
	return _confirmed.size()


## Confirme un fady. Plus tard, le sikidy et les PNJ pourront aussi l'appeler.
func confirm(fady_id: StringName) -> void:
	if _confirmed.has(fady_id):
		return
	_confirmed[fady_id] = true
	_save()


## Briser un fady le confirme : désormais, le joueur sait qu'il existe (GDD, section 5).
func _on_fady_broken(fady: FadyDefinition, _action: PlayerAction, _deliberate: bool) -> void:
	confirm(fady.id)


func _save() -> void:
	SaveManager.set_section(SAVE_SECTION, {"confirmed_fady": _confirmed.keys()})


func _load() -> void:
	_confirmed.clear()
	var data: Dictionary = SaveManager.get_section(SAVE_SECTION)
	if data.is_empty():
		return
	var errors: Array[String] = []
	var reader := DataReader.new(data, SAVE_SECTION, errors)
	for fady_id: StringName in reader.get_string_name_list("confirmed_fady"):
		_confirmed[fady_id] = true
	reader.reject_unknown_keys()
	DataReader.report(errors, "sauvegarde")
