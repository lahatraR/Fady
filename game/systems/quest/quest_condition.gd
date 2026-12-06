class_name QuestCondition
extends RefCounted
## Ce qui fait avancer une étape de quête toute seule, écrit en texte court dans quests.json
## (champ « until ») :
##
## - « chapter_done » : le chapitre de la quête est terminé (ses fady tous nommés) ;
## - « clues:3 », « readings:1 », « known:2 » : le carnet en contient au moins autant
##   (indices relevés, consultations du sikidy, fady confirmés) ;
## - « found:great_uncle » : ce parent est dans l'arbre de la famille ;
## - « acted:take:honey », « acted:give:elder:honey » : le héros a fait cet acte (verbe,
##   cible, et l'objet qu'il portait) ;
## - « drove_off:wild_boar » : il a fait fuir cet adversaire ;
## - « offering » : il a déposé une offrande au tombeau.
##
## Les trois derniers sont des « faits » : le journal (QuestLog) les retient quand ils
## arrivent. Les autres se lisent dans l'état du jeu (carnet, famille, campagne).

enum Kind {CHAPTER_DONE, CLUES, READINGS, KNOWN, FOUND, ACTED, DROVE_OFF, OFFERING}

## Les mots du fichier, et ce qu'ils veulent dire.
const KIND_NAMES := {
	"chapter_done": Kind.CHAPTER_DONE,
	"clues": Kind.CLUES,
	"readings": Kind.READINGS,
	"known": Kind.KNOWN,
	"found": Kind.FOUND,
	"acted": Kind.ACTED,
	"drove_off": Kind.DROVE_OFF,
	"offering": Kind.OFFERING,
}
## Ceux qui se comptent (« clues:3 ») : on affiche alors l'avancée, « (1/3) ».
const COUNTED: Array[Kind] = [Kind.CLUES, Kind.READINGS, Kind.KNOWN]
## Ceux qui sont des faits retenus par le journal.
const FACTS: Array[Kind] = [Kind.ACTED, Kind.DROVE_OFF, Kind.OFFERING]

var kind := Kind.CHAPTER_DONE
## Combien il en faut (pour les conditions comptées).
var amount := 0
## Le parent à retrouver (FOUND).
var person := ""
## Le fait à attendre, tel que le journal le note (« acted:take:honey »...).
var fact := ""


## Lit une condition. Les erreurs sont notées sur le lecteur, au champ « key ».
static func parse(text: String, reader: DataReader, key: String) -> QuestCondition:
	var condition := QuestCondition.new()
	var parts := text.split(":")
	if not KIND_NAMES.has(parts[0]):
		reader.add_error(key, "condition inconnue « %s » (attendu : %s)" % [text, ", ".join(KIND_NAMES.keys())])
		return condition
	condition.kind = KIND_NAMES[parts[0]]
	match condition.kind:
		Kind.CHAPTER_DONE, Kind.OFFERING:
			if parts.size() != 1:
				reader.add_error(key, "« %s » s'écrit seul" % parts[0])
		Kind.CLUES, Kind.READINGS, Kind.KNOWN:
			if parts.size() != 2 or not parts[1].is_valid_int() or parts[1].to_int() < 1:
				reader.add_error(key, "« %s » attend un nombre : « %s:2 »" % [parts[0], parts[0]])
			else:
				condition.amount = parts[1].to_int()
		Kind.FOUND, Kind.DROVE_OFF:
			if parts.size() != 2 or parts[1].is_empty():
				reader.add_error(key, "« %s » attend un nom : « %s:... »" % [parts[0], parts[0]])
			elif condition.kind == Kind.FOUND:
				condition.person = parts[1]
		Kind.ACTED:
			if parts.size() < 3 or parts.size() > 4 or parts[2].is_empty():
				reader.add_error(key, "« acted » s'écrit « acted:verbe:cible » ou « acted:verbe:cible:objet »")
			elif not PlayerAction.Verb.has(parts[1].to_upper()):
				reader.add_error(key, "verbe inconnu « %s »" % parts[1])
	if condition.kind in FACTS:
		condition.fact = text
	return condition


## Le fait qu'un acte du joueur établit, sans l'objet porté (« acted:take:honey »), puis avec
## (« acted:give:elder:honey »). Le journal retient ceux qu'une quête attend.
static func facts_of(action: PlayerAction) -> Array[String]:
	var verb := String(PlayerAction.Verb.find_key(action.verb)).to_lower()
	var base := "acted:%s:%s" % [verb, action.target]
	var facts: Array[String] = [base]
	if not action.item.is_empty():
		facts.append("%s:%s" % [base, action.item])
	return facts


## Le fait « a fait fuir cet adversaire ».
static func drove_off_fact(foe: StringName) -> String:
	return "drove_off:%s" % foe


## Le fait « a déposé une offrande ».
static func offering_fact() -> String:
	return "offering"
