extends Node
## La sauvegarde du joueur (autoload « SaveManager »).
##
## Un seul fichier JSON, versionné, découpé en sections. Chaque système possède sa
## section ("tody", "notebook"...) et ne lit ou n'écrit que celle-là. Ajouter un système
## qui se souvient = ajouter une section, sans toucher aux autres.
##
## Où est le fichier ? « user:// » désigne le dossier de données du joueur, propre au projet.
## Sous Windows : %APPDATA%\Godot\app_userdata\FADY\profile.json

const SAVE_PATH := "user://profile.json"
## Version du format. Elle augmentera quand la structure changera : le jeu saura alors
## convertir les anciennes sauvegardes au lieu de les perdre.
const SAVE_VERSION := 1

## Clé : nom de la section. Valeur : les données de cette section.
var _sections: Dictionary = {}


func _ready() -> void:
	_load()


## Les données d'une section (vide si le système n'a encore rien sauvegardé).
## C'est une copie : un système ne peut pas modifier la sauvegarde par accident.
func get_section(section: String) -> Dictionary:
	var data: Dictionary = _sections.get(section, {})
	return data.duplicate(true)


## Remplace une section et écrit le fichier tout de suite.
func set_section(section: String, data: Dictionary) -> void:
	_sections[section] = data.duplicate(true)
	_write()


## Efface la sauvegarde (nouveau profil). Chaque système recharge alors un état vierge.
func reset() -> void:
	_sections = {}
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
	EventBus.profile_reset.emit()


func _write() -> void:
	# Écriture « atomique » : on écrit d'abord un fichier temporaire, puis on le renomme.
	# Si le jeu plante pendant l'écriture, l'ancienne sauvegarde reste intacte.
	var temp_path := SAVE_PATH + ".tmp"
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		push_error("Sauvegarde impossible : %s" % error_string(FileAccess.get_open_error()))
		return
	file.store_string(JSON.stringify({"save_version": SAVE_VERSION, "sections": _sections}, "\t"))
	file.close()
	var result := DirAccess.rename_absolute(temp_path, SAVE_PATH)
	if result != OK:
		push_error("Sauvegarde impossible : %s" % error_string(result))


func _load() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return # Première partie : profil vierge.
	var errors: Array[String] = []
	var root := DataReader.from_json_file(SAVE_PATH, errors)
	if root != null:
		var version := root.get_int("save_version")
		var sections := root.get_object("sections")
		root.reject_unknown_keys()
		if errors.is_empty() and version > SAVE_VERSION:
			errors.append("sauvegarde créée par une version plus récente du jeu (%d)" % version)
		# Plus tard : si version < SAVE_VERSION, convertir l'ancienne sauvegarde ici.
		if errors.is_empty():
			_sections = sections.raw()
			return
	# Sauvegarde illisible : on la met de côté au lieu de l'écraser, pour pouvoir l'examiner.
	var backup_path := SAVE_PATH.get_basename() + ".corrupted.json"
	DirAccess.rename_absolute(SAVE_PATH, backup_path)
	errors.append("sauvegarde illisible, mise de côté dans %s ; nouveau profil créé" % backup_path)
	DataReader.report(errors, SAVE_PATH)
