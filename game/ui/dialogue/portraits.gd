class_name Portraits
extends RefCounted
## Les visages du lot 1 : 96 × 96 pixels, six expressions par personne (dossier characters/).
##
## Le héros se trouve sous « hero_m_abroad » (sa tenue), mais son visage est « hero_m » :
## la tenue ne change pas la tête. Les passants (foules du lot 4) n'ont pas de portrait.

const FILE := "res://characters/%s/%s_portrait_%s.png"
## Les expressions dessinées, de la plus calme à la plus vive.
const EXPRESSIONS: Array[StringName] = [&"neutral", &"joy", &"sadness", &"anger", &"surprise", &"embarrassment"]


## Le visage de cette personne avec cette expression ; à défaut, son visage neutre ; à défaut,
## rien (null).
static func of(character: String, expression: StringName = &"neutral") -> Texture2D:
	var key := face_key(character)
	for mood: StringName in [expression, &"neutral"]:
		var path := FILE % [key, key, mood]
		if ResourceLoader.exists(path):
			return load(path) as Texture2D
	return null


## Le dossier du visage : la tenue (« _abroad », « _local ») n'en fait pas partie.
static func face_key(character: String) -> String:
	return character.trim_suffix("_abroad").trim_suffix("_local")
