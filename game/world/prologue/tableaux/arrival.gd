extends PlaceTableau
## L'arrivée au village : la cour de la maison familiale, pleine de monde. Il faut saluer
## chacun (E près de lui) : la grand-mère prend son visage entre ses mains, le frère serre
## la main sans chaleur, la tante pleure dans ses bras... Chacun parle dans le dialogue, avec
## son visage, et le héros lui répond. L'arbre « La famille » se remplit.
##
## Les gestes à deux viennent du lot 3 (Pairs) quand le duo existe ; sinon, chacun a son
## geste à lui (pleurer, rire, faire coucou). Quand tout le monde est salué, le soir tombe.

## Qui saluer : le nœud du parent, sa clé dans GameText.REUNIONS, son geste quand il n'a pas
## de duo avec le héros, et qui l'on retrouve en le saluant (clés de GameText.PEOPLE : la
## sœur vient avec ses deux filles).
const GREETINGS := {
	^"Grandma": {"key": &"grandma", "gesture": &"talk", "relatives": ["grandma_soa"]},
	^"Mother": {"key": &"mother", "gesture": &"cry", "relatives": ["mother"]},
	^"Brother": {"key": &"brother", "gesture": &"idle", "relatives": ["brother_mamy"]},
	^"Aunt": {"key": &"aunt", "gesture": &"cry", "relatives": ["aunt_voahangy"]},
	^"Sister": {"key": &"sister", "gesture": &"laugh", "relatives": ["sister_nirina", "niece_kanto", "baby_ony"]},
	^"Uncle": {"key": &"uncle", "gesture": &"talk", "relatives": ["uncle_haja"]},
	^"Tsiry": {"key": &"cousins", "gesture": &"laugh", "relatives": ["nephew_tsiry", "cousin_fara"]},
	^"Neighbour": {"key": &"neighbour", "gesture": &"talk", "relatives": []},
}
## À quelle distance du parent le héros s'arrête quand il n'y a pas de geste à deux.
const TALK_DISTANCE := 44.0

var _greeted: Array[StringName] = []
var _busy := false

@onready var _kanto: Node2D = $Kanto


func _ready() -> void:
	place_title = GameText.PLACE_VILLAGE
	place_subtitle = GameText.PLACE_VILLAGE_SUB
	super()
	for path: NodePath in GREETINGS:
		var spot := get_node(String(path) + "/Greet") as Interactable
		spot.prompt = GameText.GREET_PROMPT
		spot.interacted.connect(_greet.bind(path).unbind(1))


func begin() -> void:
	await tell(GameText.tale(&"arrival"))
	_update_goal()


## Combien de gens il reste à saluer.
func left_to_greet() -> int:
	return GREETINGS.size() - _greeted.size()


func _greet(path: NodePath) -> void:
	var settings: Dictionary = GREETINGS[path]
	var key: StringName = settings["key"]
	if _busy or _greeted.has(key):
		return
	_busy = true
	player.frozen = true
	marker.clear()
	var person := get_node(path) as Node2D
	var spot := person.get_node(^"Greet")
	spot.queue_free()
	var figure := Figure.of(person)
	var hero := Figure.of(player)
	var pair := Pairs.find(figure.character, player.character)
	if not pair.is_empty():
		# Le geste à deux : le parent à gauche, tourné vers la droite ; le héros à sa droite.
		await lead_player(person.global_position + Pairs.offset_of(pair))
		figure.act(figure.action, &"right")
		figure.perform(Pairs.frames_of(pair, "a"), Pairs.ANIMATION)
		hero.perform(Pairs.frames_of(pair, "b"), Pairs.ANIMATION)
		await wait(Pairs.duration_of(pair) + 0.4)
	else:
		var side := signf(player.global_position.x - person.global_position.x)
		side = 1.0 if side == 0.0 else side
		await lead_player(person.global_position + Vector2(TALK_DISTANCE * side, 0.0))
		player.look(person.global_position - player.global_position)
		figure.turn(Figure.facing_of(player.global_position - person.global_position))
		figure.gesture(settings["gesture"], 2.4)
		if key == &"sister":
			Figure.of(_kanto).gesture(&"peekaboo", 3.0)
	var relatives: Array[String] = []
	relatives.assign(settings["relatives"])
	find_relatives(relatives)
	var reunion: Dictionary = GameText.REUNIONS[key]
	await converse(reunion["lines"], reunion["answers"])
	end_conversation()
	figure.end_performance()
	hero.end_performance()
	await think_and_wait(GameText.REUNIONS[key]["thought"])
	if key == &"cousins" and prologue != null and prologue.remembers(&"bananas"):
		var gift: Array[String] = [str(GameText.REUNIONS[key]["gift"])]
		await tell(gift)
	_greeted.append(key)
	_busy = false
	player.frozen = false
	if left_to_greet() == 0:
		set_goal("")
		await _evening()
	else:
		_update_goal()


## « Ton but » : combien il reste de gens à saluer ; le repère montre le plus proche.
func _update_goal() -> void:
	var left := left_to_greet()
	if left == 0:
		set_goal("")
		return
	var nearest: Node2D = null
	for path: NodePath in GREETINGS:
		if _greeted.has(GREETINGS[path]["key"]):
			continue
		var person := get_node(path) as Node2D
		if nearest == null or player.global_position.distance_to(person.global_position) \
				< player.global_position.distance_to(nearest.global_position):
			nearest = person
	var text := GameText.GOAL_ARRIVAL_ONE if left == 1 else GameText.GOAL_ARRIVAL % left
	set_goal(text, nearest)


func _evening() -> void:
	player.frozen = true
	backdrop.set_night(true, 3.0)
	await wait(3.0)
	await tell(GameText.tale(&"arrival_end"))
	finish()
