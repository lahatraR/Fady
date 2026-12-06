class_name ClueBoard
extends RefCounted
## Les indices du chapitre en cours (le « ClueSystem » du GDD, section 15).
##
## Pour chaque endroit du monde, il garde les indices laissés par les fady ACTIFS.
## Un fady qui n'a pas été tiré ne laisse aucune trace : la présence d'un indice est donc
## déjà une information. Et il n'y a jamais de faux indice : le jeu ne ment pas (GDD, section 6).

## Clé : endroit. Valeur : les textes des indices à cet endroit, dans l'ordre du tirage.
var _texts_by_spot: Dictionary[StringName, PackedStringArray] = {}
## Pour chaque endroit, le numéro du prochain indice à montrer.
var _next_index_by_spot: Dictionary[StringName, int] = {}


## already_found : les indices déjà relevés dans ce chapitre (un chapitre qui reprend). À
## chaque endroit, on repart après eux, au lieu de les montrer de nouveau.
func _init(active_fady: Array[FadyDefinition], already_found: Array[String] = []) -> void:
	for fady: FadyDefinition in active_fady:
		for clue: FadyClue in fady.clues:
			var texts: PackedStringArray = _texts_by_spot.get(clue.spot, PackedStringArray())
			texts.append(clue.text)
			# Un PackedStringArray se copie quand on le lit : il faut le réenregistrer.
			_texts_by_spot[clue.spot] = texts
			if already_found.has(clue.text):
				_next_index_by_spot[clue.spot] = _next_index_by_spot.get(clue.spot, 0) + 1


## Le prochain indice de cet endroit, ou "" s'il n'y en a aucun. Si plusieurs fady actifs
## laissent un indice au même endroit, ils sont montrés à tour de rôle.
func next_clue(spot: StringName) -> String:
	if not _texts_by_spot.has(spot):
		return ""
	var texts: PackedStringArray = _texts_by_spot[spot]
	var index: int = _next_index_by_spot.get(spot, 0)
	_next_index_by_spot[spot] = index + 1
	return texts[index % texts.size()]


## Les endroits cités par les indices du catalogue mais absents de cette carte.
## Sert à repérer une faute de frappe dans le JSON : un tel indice ne serait jamais vu.
static func missing_spots(all_fady: Array[FadyDefinition], known_spots: Array[StringName]) -> Array[StringName]:
	var missing: Array[StringName] = []
	for fady: FadyDefinition in all_fady:
		for clue: FadyClue in fady.clues:
			if not known_spots.has(clue.spot) and not missing.has(clue.spot):
				missing.append(clue.spot)
	return missing
