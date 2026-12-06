class_name DataReader
extends RefCounted
## Lit un objet JSON (un Dictionary) champ par champ, en vérifiant chaque type.
##
## Pourquoi : un fichier de données peut contenir une faute de frappe, un mauvais type
## ou un champ oublié. Plutôt que de laisser le jeu se comporter bizarrement en pleine
## partie, on vérifie tout au chargement, et chaque erreur dit exactement où elle est :
##   fady[3].trigger.verb : valeur inconnue "WHISTEL" (attendu : ENTER, TOUCH, ...)
##
## Ce lecteur ne connaît que les TYPES (texte, nombre, liste...). Les règles métier
## (« au moins une région », « poids positif ») sont vérifiées par ceux qui l'utilisent,
## avec add_error(). On le réutilisera pour tous les fichiers de données du jeu.
##
## Un lecteur et ses enfants (get_object, get_object_list) partagent le même tableau
## d'erreurs : à la fin, on obtient la liste complète des problèmes du fichier.

var _data: Dictionary
## Où se trouve cet objet dans le fichier, par exemple "fady[3].trigger" (vide = racine).
var _path: String
var _errors: Array[String]
## Les clés déjà lues. Celles que personne n'a lues sont signalées par reject_unknown_keys().
var _read_keys: Dictionary[String, bool] = {}


func _init(data: Dictionary, path: String, errors: Array[String]) -> void:
	_data = data
	_path = path
	# Pas de copie : un Array est partagé par référence, donc toutes les erreurs du
	# fichier (racine et enfants) finissent dans ce même tableau.
	_errors = errors


## Ouvre un fichier JSON et renvoie un lecteur sur son objet racine,
## ou null si le fichier est absent ou n'est pas du JSON valide.
static func from_json_file(path: String, errors: Array[String]) -> DataReader:
	if not FileAccess.file_exists(path):
		errors.append("fichier introuvable")
		return null
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		# get_error_line() compte à partir de 0 ; un éditeur de texte, à partir de 1.
		errors.append("JSON invalide, ligne %d : %s" % [json.get_error_line() + 1, json.get_error_message()])
		return null
	if typeof(json.data) != TYPE_DICTIONARY:
		errors.append("la racine du fichier doit être un objet { ... }")
		return null
	return DataReader.new(json.data, "", errors)


## Affiche chaque erreur en rouge dans le débogueur de Godot, précédée de sa source.
static func report(errors: Array[String], source: String) -> void:
	for error: String in errors:
		push_error("[%s] %s" % [source, error])


## Note une erreur sur un champ de cet objet.
func add_error(key: String, message: String) -> void:
	_errors.append("%s : %s" % [_child_path(key), message])


## Les clés de cet objet. Sert à lire un dictionnaire dont on ne connaît pas les clés
## à l'avance, par exemple { "east_forest": 3, "highlands": 0 }.
func keys() -> Array[String]:
	var result: Array[String] = []
	for key: String in _data:
		result.append(key)
	return result


## Le Dictionary brut. Sert à confier la lecture d'un sous-objet à celui qui le possède :
## la sauvegarde, par exemple, confie chaque section au système concerné.
func raw() -> Dictionary:
	return _data


func get_string(key: String, required: bool = true) -> String:
	var value: Variant = _fetch(key, TYPE_STRING, required)
	if value == null:
		return ""
	return value


func get_string_name(key: String, required: bool = true) -> StringName:
	return StringName(get_string(key, required))


## Lit un entier. Le JSON n'a qu'un type « nombre », donc on refuse 2.5 ici.
func get_int(key: String) -> int:
	var value: Variant = _fetch(key, TYPE_FLOAT, true)
	if value == null:
		return 0
	var number: float = value
	if number != floorf(number):
		add_error(key, "nombre entier attendu, reçu %s" % number)
		return 0
	return int(number)


## Lit un booléen (true ou false). Facultatif : faux s'il manque.
func get_bool(key: String, required: bool = true) -> bool:
	var value: Variant = _fetch(key, TYPE_BOOL, required)
	return value == true


func get_float(key: String) -> float:
	var value: Variant = _fetch(key, TYPE_FLOAT, true)
	if value == null:
		return 0.0
	return value


## Lit un nom d'enum écrit en texte (par exemple "WHISTLE") et renvoie sa valeur.
## enum_values : l'enum lui-même (par exemple PlayerAction.Verb). En GDScript, un enum
## est un Dictionary { "ENTER": 0, "TOUCH": 1, ... } : c'est ce qui permet de valider le texte.
func get_enum(key: String, enum_values: Dictionary) -> int:
	var value: Variant = _fetch(key, TYPE_STRING, true)
	if value == null:
		return 0
	return _parse_enum(key, value, enum_values)


## Comme get_enum, mais le champ peut manquer : renvoie alors -1.
func get_optional_enum(key: String, enum_values: Dictionary) -> int:
	var value: Variant = _fetch(key, TYPE_STRING, false)
	if value == null:
		return -1
	return _parse_enum(key, value, enum_values)


func get_string_name_list(key: String, required: bool = true) -> Array[StringName]:
	var result: Array[StringName] = []
	for text: String in _fetch_list(key, TYPE_STRING, required):
		result.append(StringName(text))
	return result


func get_enum_list(key: String, enum_values: Dictionary, required: bool = true) -> Array[int]:
	var result: Array[int] = []
	for text: String in _fetch_list(key, TYPE_STRING, required):
		result.append(_parse_enum(key, text, enum_values))
	return result


## Renvoie un lecteur sur un sous-objet { ... }, ou null s'il manque ou n'est pas un objet.
func get_object(key: String) -> DataReader:
	var value: Variant = _fetch(key, TYPE_DICTIONARY, true)
	if value == null:
		return null
	return DataReader.new(value, _child_path(key), _errors)


## Renvoie un lecteur par objet d'une liste [ {...}, {...} ].
func get_object_list(key: String, required: bool = true) -> Array[DataReader]:
	var readers: Array[DataReader] = []
	var value: Variant = _fetch(key, TYPE_ARRAY, required)
	if value == null:
		return readers
	var items: Array = value
	for i: int in items.size():
		var item_path := "%s[%d]" % [_child_path(key), i]
		if typeof(items[i]) != TYPE_DICTIONARY:
			_errors.append("%s : objet {...} attendu, reçu %s" % [item_path, _type_label(typeof(items[i]))])
			continue
		readers.append(DataReader.new(items[i], item_path, _errors))
	return readers


## À appeler après avoir lu tous les champs : signale ceux que personne n'a lus.
## Sans ça, "circumstance" écrit à la place de "circumstances" serait ignoré sans bruit.
func reject_unknown_keys() -> void:
	for key: String in _data:
		if not _read_keys.has(key):
			add_error(key, "champ inconnu (faute de frappe ?)")


## Le cœur du lecteur : récupère une valeur et vérifie son type.
## Renvoie null si le champ manque ou a le mauvais type (l'erreur est alors notée).
func _fetch(key: String, expected: Variant.Type, required: bool) -> Variant:
	_read_keys[key] = true
	if not _data.has(key):
		if required:
			add_error(key, "champ obligatoire manquant")
		return null
	var value: Variant = _as_type(_data[key], expected)
	if typeof(value) != expected:
		add_error(key, "%s attendu, reçu %s" % [_type_label(expected), _type_label(typeof(value))])
		return null
	return value


## Récupère une liste dont chaque élément doit avoir le type item_type.
## Les éléments du mauvais type sont signalés et écartés.
func _fetch_list(key: String, item_type: Variant.Type, required: bool) -> Array:
	var valid_items: Array = []
	var value: Variant = _fetch(key, TYPE_ARRAY, required)
	if value == null:
		return valid_items
	var items: Array = value
	for i: int in items.size():
		var item: Variant = _as_type(items[i], item_type)
		if typeof(item) != item_type:
			add_error("%s[%d]" % [key, i], "%s attendu, reçu %s" % [_type_label(item_type), _type_label(typeof(item))])
			continue
		valid_items.append(item)
	return valid_items


## Convertit les valeurs qui veulent dire la même chose : un entier là où on attend un
## nombre, un StringName là où on attend du texte. Le JSON ne donne que du texte et des
## nombres décimaux ; une sauvegarde relue pendant la même partie (Quitter, puis Continuer)
## n'est pas passée par le fichier et garde ses entiers et ses StringName.
static func _as_type(value: Variant, expected: Variant.Type) -> Variant:
	if typeof(value) == TYPE_INT and expected == TYPE_FLOAT:
		return float(value)
	if typeof(value) == TYPE_STRING_NAME and expected == TYPE_STRING:
		return String(value)
	return value


func _parse_enum(key: String, text: String, enum_values: Dictionary) -> int:
	if not enum_values.has(text):
		var allowed := ", ".join(PackedStringArray(enum_values.keys()))
		add_error(key, "valeur inconnue \"%s\" (attendu : %s)" % [text, allowed])
		return 0
	return enum_values[text]


func _child_path(key: String) -> String:
	return key if _path.is_empty() else "%s.%s" % [_path, key]


## Nom d'un type tel qu'un auteur de JSON le comprend.
static func _type_label(type: int) -> String:
	match type:
		TYPE_STRING:
			return "texte"
		TYPE_FLOAT, TYPE_INT:
			return "nombre"
		TYPE_BOOL:
			return "booléen"
		TYPE_ARRAY:
			return "liste [...]"
		TYPE_DICTIONARY:
			return "objet {...}"
		TYPE_NIL:
			return "null"
	return type_string(type)
