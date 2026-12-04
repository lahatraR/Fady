extends Node
## Les réglages du son (autoload « AudioSettings ») : le volume de chaque famille de sons
## (musique, ambiance, bruitages, voix) et sa case « couper ».
##
## Ils sont rangés à part de la sauvegarde de la partie, dans user://settings.cfg : une
## nouvelle partie efface le profil du joueur, pas ses réglages.
##
## Chaque famille est un bus audio (default_bus_layout.tres). Le curseur ne remplace pas le
## volume prévu pour le bus (la musique est mixée à -8 dB sous les bruitages) : il s'y
## ajoute. À 100 %, on entend donc le mélange voulu ; en dessous, la famille baisse.

## Un réglage a changé : le menu pause suit (si deux écrans montrent le même réglage).
signal changed(bus: StringName)

const SETTINGS_PATH := "user://settings.cfg"
const SECTION := "audio"
## Les familles réglables, dans l'ordre du menu : chacune est le nom d'un bus audio.
const BUSES: Array[StringName] = [&"Music", &"Ambience", &"Sfx", &"Voice"]
const DEFAULT_VOLUME := 1.0

## Volume de chaque famille, de 0 (rien) à 1 (le mélange prévu).
var _volumes: Dictionary[StringName, float] = {}
var _muted: Dictionary[StringName, bool] = {}
## Le volume prévu de chaque bus, lu au lancement dans default_bus_layout.tres.
var _base_db: Dictionary[StringName, float] = {}


func _ready() -> void:
	for bus: StringName in BUSES:
		var index := AudioServer.get_bus_index(bus)
		if index == -1:
			push_error("Bus audio introuvable : « %s » (default_bus_layout.tres)" % bus)
			continue
		_base_db[bus] = AudioServer.get_bus_volume_db(index)
		_volumes[bus] = DEFAULT_VOLUME
		_muted[bus] = false
	_load()
	for bus: StringName in _base_db:
		_apply(bus)


## Le volume d'une famille, de 0 à 1.
func volume(bus: StringName) -> float:
	return _volumes.get(bus, DEFAULT_VOLUME)


func is_muted(bus: StringName) -> bool:
	return _muted.get(bus, false)


## Règle le volume d'une famille (de 0 à 1), tout de suite, et le retient.
func set_volume(bus: StringName, value: float) -> void:
	if not _base_db.has(bus):
		return
	_volumes[bus] = clampf(value, 0.0, 1.0)
	_apply(bus)
	_save()
	changed.emit(bus)


## Coupe (ou rétablit) une famille, sans toucher à son volume : décocher la case le
## retrouve tel qu'il était.
func set_muted(bus: StringName, muted: bool) -> void:
	if not _base_db.has(bus):
		return
	_muted[bus] = muted
	_apply(bus)
	_save()
	changed.emit(bus)


func _apply(bus: StringName) -> void:
	var index := AudioServer.get_bus_index(bus)
	var value: float = _volumes[bus]
	# linear_to_db : l'oreille entend en décibels. 0,5 donne -6 dB, soit « deux fois moins
	# fort » à l'oreille ; 0 donnerait -inf, d'où le silence complet géré à part (mute).
	AudioServer.set_bus_volume_db(index, _base_db[bus] + linear_to_db(maxf(value, 0.001)))
	AudioServer.set_bus_mute(index, _muted[bus] or value <= 0.0)


func _load() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return
	for bus: StringName in _base_db:
		var saved_volume: Variant = config.get_value(SECTION, "%s_volume" % bus, DEFAULT_VOLUME)
		var saved_muted: Variant = config.get_value(SECTION, "%s_muted" % bus, false)
		# Un fichier modifié à la main peut contenir n'importe quoi : on ne garde que des
		# valeurs du bon type.
		if saved_volume is float or saved_volume is int:
			_volumes[bus] = clampf(float(saved_volume), 0.0, 1.0)
		if saved_muted is bool:
			_muted[bus] = saved_muted


func _save() -> void:
	var config := ConfigFile.new()
	for bus: StringName in _base_db:
		config.set_value(SECTION, "%s_volume" % bus, _volumes[bus])
		config.set_value(SECTION, "%s_muted" % bus, _muted[bus])
	config.save(SETTINGS_PATH)
