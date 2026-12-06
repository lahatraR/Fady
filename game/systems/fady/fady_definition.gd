class_name FadyDefinition
extends RefCounted
## Un fady tel que décrit dans le catalogue : uniquement des données, aucune logique de jeu.
## Correspond à la « structure d'un fady » de la section 5 du GDD.

## Les cinq familles de fady (GDD, section 5).
enum Family { PLACE, TIME, FOOD_AND_OBJECTS, LIVING, WORDS_AND_GESTURES }

## Les régions où un fady peut être tiré. Le village (hub) n'y est pas : on n'y tire
## aucun fady. Cette liste passera dans les données quand les régions en auront.
const KNOWN_REGIONS: Array[StringName] = [&"east_forest", &"highlands", &"tsingy", &"west_coast"]

## Identifiant unique en snake_case. Ne jamais le renommer une fois le jeu sorti :
## les sauvegardes s'en serviront pour retrouver le fady.
var id: StringName
## Le fady en clair, pour les concepteurs (ce n'est pas le texte affiché au joueur).
var description: String
var family: Family
## Les régions où ce fady peut être tiré.
var regions: Array[StringName] = []
## L'acte qui brise ce fady.
var trigger: FadyTrigger
## Hasina gagné en le brisant volontairement (valeur de base, à équilibrer).
var hasina_reward: int
## Gravité de la transgression aux yeux des ancêtres (valeur de base, à équilibrer).
var tody_weight: int
## Chance relative d'être tiré : un poids de 2.0 sort deux fois plus souvent qu'un poids de 1.0.
var draw_weight: float
## Les indices que ce fady laisse dans le monde quand il est actif (facultatif).
var clues: Array[FadyClue] = []
## Son picto dans la barre d'état, une fois connu (lot 8a : ui/fady/combat/fady_<picto>.png).
## Facultatif : sans picto, il n'y apparaît pas.
var picto: StringName


## Construit un fady depuis son objet JSON. Les problèmes sont notés dans le lecteur :
## l'appelant compare le nombre d'erreurs avant et après pour savoir si le fady est valide.
static func from_reader(reader: DataReader) -> FadyDefinition:
	var fady := FadyDefinition.new()
	fady.id = reader.get_string_name("id")
	fady.description = reader.get_string("description")
	fady.family = reader.get_enum("family", Family) as Family
	fady.regions = reader.get_string_name_list("regions")
	var trigger_reader := reader.get_object("trigger")
	if trigger_reader != null:
		fady.trigger = FadyTrigger.from_reader(trigger_reader)
	fady.hasina_reward = reader.get_int("hasina_reward")
	fady.tody_weight = reader.get_int("tody_weight")
	fady.draw_weight = reader.get_float("draw_weight")
	fady.picto = reader.get_string_name("picto", false)
	# Facultatif : un fady sans indice reste valide (il ne se trahit que par le sikidy).
	for clue_reader: DataReader in reader.get_object_list("clues", false):
		fady.clues.append(FadyClue.from_reader(clue_reader))
	reader.reject_unknown_keys()
	_check_rules(fady, reader)
	return fady


## Les règles métier : ce que la simple vérification des types ne peut pas garantir.
static func _check_rules(fady: FadyDefinition, reader: DataReader) -> void:
	if RegEx.create_from_string("^[a-z][a-z0-9_]*$").search(fady.id) == null:
		reader.add_error("id", "\"%s\" doit être en snake_case (a-z, 0-9, _)" % fady.id)
	if fady.regions.is_empty():
		reader.add_error("regions", "au moins une région attendue")
	for region: StringName in fady.regions:
		if not KNOWN_REGIONS.has(region):
			var allowed := ", ".join(PackedStringArray(KNOWN_REGIONS))
			reader.add_error("regions", "région inconnue \"%s\" (attendu : %s)" % [region, allowed])
	if fady.hasina_reward < 0:
		reader.add_error("hasina_reward", "ne peut pas être négatif")
	if fady.tody_weight < 0:
		reader.add_error("tody_weight", "ne peut pas être négatif")
	if fady.draw_weight <= 0.0:
		reader.add_error("draw_weight", "doit être strictement positif")
