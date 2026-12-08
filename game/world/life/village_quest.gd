class_name VillageQuest
extends Node
## Une quête du village (lot 9), sur la carte : « Le zébu perdu », « La limite de la rizière »,
## « L'enfant malade », « La carte de Miantra ».
##
## « L'acheteur arrive » (BuyerArrival, la fin du chapitre 1) s'en sert aussi : ce n'est pas une
## quête, mais une scène qui suit la quête principale et parle par les mêmes moyens.
##
## Comme LalaoMarket, elle place ses gens et ses objets selon où en est la quête (QuestLog, qui
## est sauvegardé) : au départ, quand une partie reprend, et à chaque étape (place()). Rien
## d'autre n'est retenu : une partie reprise au milieu retrouve chacun à sa place.
##
## Deux d'entre elles ont un homme payé à affronter (spawn_foe) : il se bat comme les pilleurs
## du lot 8b. Ligoté, il avoue dans le dialogue, avec son visage ; ligoté ou enfui, la quête
## avance (EventBus.foe_driven_off, la condition « drove_off »).

## Ce que la carte donne au départ (prototype_map._add_village_quests) : le dialogue, les
## messages, les effets d'écran, l'horloge et les conversations avec les villageois. Sans eux
## (les tests), rien ne s'affiche.
var dialogue: DialoguePanel
var hud: Hud
var effects: ScreenEffects
var clock: WorldClock
var talk: FamilyTalk

## Les adversaires déjà présentés au joueur (le message de la première rencontre).
static var _introduced: Array[String] = []

var _player: Player
## Vrai pendant la première mise en place (une partie commence ou reprend) : chacun est posé
## à sa place, sans y marcher.
var _arriving := false


func _ready() -> void:
	EventBus.quest_started.connect(_on_quest_changed)
	EventBus.quest_advanced.connect(_on_quest_changed.unbind(1))
	EventBus.quest_completed.connect(_on_quest_changed)
	_start.call_deferred()


## La clé de la quête, dans data/quests.json. Chaque quête la donne.
func quest_id() -> StringName:
	return &""


## Où en est la quête : -1 si elle n'a pas commencé, le numéro de l'étape en cours, ou le nombre
## de ses étapes une fois accomplie.
func stage() -> int:
	var id := quest_id()
	if QuestLog.is_done(id):
		var quest: QuestDefinition = QuestLog.catalog.get_quest(id)
		return quest.steps.size() if quest != null else 0
	return QuestLog.step_index(id)


## Vrai une fois la quête accomplie.
func is_done() -> bool:
	return QuestLog.is_done(quest_id())


## Chacun à sa place pour l'étape en cours. Chaque quête le précise.
func place() -> void:
	pass


## Le héros prend ou lâche un objet. Chaque quête y répond si elle veut.
func _on_item_changed(_item: StringName) -> void:
	pass


func _start() -> void:
	_player = get_tree().get_first_node_in_group(Player.GROUP) as Player
	if _player != null and not _player.item_changed.is_connected(_on_item_changed):
		_player.item_changed.connect(_on_item_changed)
	_arriving = true
	place()
	_arriving = false


func _on_quest_changed(quest: QuestDefinition) -> void:
	if quest.id == quest_id():
		place()


## Un message en bas de l'écran (s'il y a un écran).
func notify(text: String) -> void:
	if hud != null and not text.is_empty():
		hud.notify(text)


## Montre ou cache un objet du monde : caché, on ne peut plus agir dessus.
static func show_object(object: WorldObject, shown: bool) -> void:
	object.visible = shown
	object.process_mode = Node.PROCESS_MODE_INHERIT if shown else Node.PROCESS_MODE_DISABLED
	var reach := object.get_node_or_null(^"Reach") as CollisionShape2D
	if reach != null:
		reach.set_deferred(&"disabled", not shown)


## Fait apparaître un homme payé (sa scène) à cette place, dans ce nœud (le monde trié par la
## hauteur). Il traîne là jusqu'à voir le héros.
func spawn_foe(scene: PackedScene, at: Vector2, parent: Node) -> Raider:
	var foe := scene.instantiate() as Raider
	# Avant d'entrer dans l'arbre : sa place devient le centre de sa ronde (Foe.home).
	foe.position = at
	parent.add_child(foe)
	foe.noticed.connect(_on_foe_noticed.bind(foe))
	foe.surrendered.connect(_on_foe_surrendered.bind(foe))
	foe.ended.connect(_on_foe_ended.bind(foe))
	return foe


## Vrai s'il est là et se bat encore (ni rendu, ni ligoté, ni enfui).
static func is_fighting(foe: Raider) -> bool:
	return foe != null and is_instance_valid(foe) and foe.is_present()


func _on_foe_noticed(foe: Raider) -> void:
	if _introduced.has(foe.model):
		return
	_introduced.append(foe.model)
	notify(GameText.VILLAGE_FOE_NOTICED.get(foe.model, ""))


func _on_foe_surrendered(foe: Raider) -> void:
	notify(GameText.VILLAGE_FOE_SURRENDERS.get(foe.model, ""))


## Ligoté, il avoue (le dialogue, avec son visage) ; enfui, un message le dit. La quête avance
## dans les deux cas : il ne reviendra pas.
func _on_foe_ended(how: StringName, foe: Raider) -> void:
	var model := StringName(foe.model)
	if how == &"bound":
		var lines: Array[Dictionary] = []
		lines.assign(GameText.VILLAGE_CONFESSIONS.get(String(model), []))
		await confess(lines)
	else:
		notify(GameText.VILLAGE_FOE_FLED.get(String(model), ""))
	EventBus.foe_driven_off.emit(model)


## Le héros écoute (figé) ces répliques dans le dialogue.
func confess(lines: Array[Dictionary]) -> void:
	if dialogue == null or lines.is_empty():
		return
	if _player != null:
		_player.frozen = true
	for line: Dictionary in lines:
		await dialogue.say_line(line)
	dialogue.close()
	if _player != null:
		_player.frozen = false


## L'homme ligoté, une fois la quête accomplie : le chef du fokontany est venu le chercher.
func take_away(foe: Raider) -> void:
	if foe == null or not is_instance_valid(foe):
		return
	if foe.state == Raider.State.BOUND:
		notify(GameText.VILLAGE_FOE_TAKEN)
	foe.queue_free()
