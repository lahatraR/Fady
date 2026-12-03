class_name FadyClue
extends RefCounted
## Un indice qu'un fady ACTIF laisse dans le monde (GDD, sections 5 et 6) : un signe à un
## endroit précis (des sandales à l'orée du bois sacré) ou une parole de l'ancien (endroit
## « elder »). Un indice est toujours vrai, mais jamais complet : c'est au joueur d'interpréter.

## L'endroit où l'indice se trouve. Doit correspondre à un « clue_spot » de la carte.
var spot: StringName
## Ce que le joueur voit ou entend.
var text: String


static func from_reader(reader: DataReader) -> FadyClue:
	var clue := FadyClue.new()
	clue.spot = reader.get_string_name("spot")
	clue.text = reader.get_string("text")
	reader.reject_unknown_keys()
	# Seulement si le champ existe : s'il manque, get_string() l'a déjà signalé, et une
	# deuxième erreur pour le même problème brouillerait le message.
	if reader.raw().has("text") and clue.text.strip_edges().is_empty():
		reader.add_error("text", "le texte de l'indice ne doit pas être vide")
	return clue
