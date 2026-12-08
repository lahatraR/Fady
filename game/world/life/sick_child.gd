class_name SickChild
extends VillageQuest
## « L'enfant malade » (lot 9) : Kiady, le fils de Ramatoa Fanja, a de la fièvre. Il est
## couché sur sa natte, près du lavoir ; sa mère n'ose pas le laisser seul.
##
## Le héros va chez l'ombiasy, qui lui parle des plantes (et du centre de santé). Le bouquet
## est posé près de lui : on le prend, on le porte au-dessus de la tête jusqu'à Kiady, et on le
## lui donne (« E : Donner les plantes ») : sa mère fait l'infusion. Il se rendort, plus calme ;
## la quête accomplie, il s'assoit sur sa natte.
##
## Le bouquet chez l'ombiasy reste à prendre tant que le héros ne l'a pas en main à cette
## étape : s'il le lâche en route (il prend autre chose), il en trouve un autre chez l'ombiasy.
## Pas de combat dans cette quête.

const QUEST := &"village_fever"
const HERBS := &"healing_herbs"
## L'étape où l'on porte les plantes à Kiady.
const CARRY_STEP := 1
const SPOT_SCENE := preload("res://world/prologue/spot.tscn")

@export var kiady: Villager
## Le bouquet de plantes, chez l'ombiasy (« Prendre les plantes »).
@export var herbs: WorldObject

## « E : Donner les plantes », sur Kiady, quand le héros les porte.
var _give_spot: Interactable
var _wander: Wanderer
var _figure: Figure


func quest_id() -> StringName:
	return QUEST


func _ready() -> void:
	super()
	_wander = kiady.get_node(^"Wander") as Wanderer
	_figure = Figure.of(kiady)
	_give_spot = SPOT_SCENE.instantiate() as Interactable
	_give_spot.name = "Give"
	_give_spot.prompt = GameText.KIADY_GIVE
	kiady.add_child(_give_spot)
	_give_spot.interacted.connect(_on_give)


func place() -> void:
	var now := stage()
	var carrying := _player != null and _player.carried_item == HERBS
	show_object(herbs, now == CARRY_STEP and not carrying)
	_show_give(now == CARRY_STEP and carrying)
	if is_done():
		# Guéri : il s'assoit sur sa natte, et salue le héros.
		_rest(&"sit_mat", &"wave")
	else:
		_rest(&"lie", &"")


## Ce qu'il fait sur sa natte (couché, ou assis), et comment il accueille le héros.
func _rest(action: StringName, greet: StringName) -> void:
	_wander.rest_action = action
	_wander.greet_gesture = greet
	if _figure != null:
		_figure.act(action, &"down")


func _show_give(shown: bool) -> void:
	_give_spot.visible = shown
	_give_spot.process_mode = Node.PROCESS_MODE_INHERIT if shown else Node.PROCESS_MODE_DISABLED
	var reach := _give_spot.get_node_or_null(^"Reach") as CollisionShape2D
	if reach != null:
		reach.set_deferred(&"disabled", not shown)


func _on_item_changed(_item: StringName) -> void:
	place()


## Il donne les plantes : l'acte (que le monde juge : on donne de la main droite), puis le
## bouquet quitte ses mains, et la mère fait l'infusion.
func _on_give(by: Player) -> void:
	if stage() != CARRY_STEP or by.carried_item != HERBS:
		return
	by.look(kiady.global_position - by.global_position)
	by.act(PlayerAction.Verb.GIVE, &"kiady")
	by.carried_item = &""
	Sfx.play(&"item_drop")
	notify(GameText.KIADY_DRINKS)
