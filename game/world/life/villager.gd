class_name Villager
extends Area2D
## Un habitant du village (souvent quelqu'un de la famille) : il vit sa vie, salue le héros
## qui approche, lui parle, et s'écrie quand un fady est brisé sous ses yeux.
##
## On n'agit pas sur lui (pas de touche E) : il est là pour que le village soit habité, et
## pour les retrouvailles. Quand le héros approche, son nom s'affiche au-dessus de lui : un
## seul nom à la fois, celui à qui E parlera, sinon celui du plus proche.
##
## Il a des pieds solides : le héros ne passe pas à travers lui (voir Wanderer.feet).
##
## Tout se règle sur ce nœud, dans l'Inspecteur : il transmet les réglages à ses enfants
## (son corps animé, sa façon de flâner, sa voix).

## Le personnage (dossier characters/), par exemple « grandma_soa ».
@export var character := ""
## Son nom, affiché quand le héros approche (« Bebe Soa »).
@export var display_name := ""
## Qui il est pour le héros, affiché après le nom (« ta grand-mère »). Facultatif.
@export var relation := ""
## Son dessin, s'il n'est pas celui de son personnage (Nenitoa Lalao en tenue de marché :
## « aunt_lalao_village »). Son visage dans les dialogues reste celui du personnage.
@export var model := ""

@export_group("Voix")
## Qui parle : une entrée de GameText.VOICES. Vide : il ne dit rien (il salue de la main).
@export var voice: StringName = &""
## Les notes de sa voix, parmi Babble.NOTES (de la plus grave à la plus aiguë).
@export var voice_notes := Vector2i(1, 2)
## Écart (min, max) entre deux murmures quand le héros est dans les parages. Plus long que
## pour les personnages principaux : ils sont nombreux, et le village ne doit pas être bavard.
@export var chatter_interval := Vector2(30.0, 60.0)

@export_group("Activité")
## Ce qu'il fait quand il ne marche pas (« idle », « sit_mat », « talk », « phone »...).
@export var rest_action := &"idle"
## Sa façon de se déplacer (« walk », ou « run » pour un enfant).
@export var walk_action := &"walk"
## Son geste quand le héros arrive (« wave », « peekaboo »). Vide : il le regarde.
@export var greet_gesture := &"wave"
## Rayon de promenade autour de sa place, en pixels (0 : il reste là).
@export var radius := 0.0
## Vitesse de marche, en pixels par seconde.
@export var speed := 26.0
## La direction où il regarde au départ.
@export var facing := &"down"

## Au-dessus de la tête : la pointe de sa bulle.
const VOICE_HEIGHT := 92.0
## Ses pieds, en pixels à l'écran : comme ceux du héros (16 × 10), un peu plus larges, pour
## qu'on ne se colle pas aux gens.
const FEET := Vector2(18, 10)

## Les habitants qui ont le héros tout près : un seul d'entre eux montre son nom.
static var _near: Array[Villager] = []

## Le héros, quand il est tout près (sinon null).
var _player: Player

@onready var _name_label: Label = $Name


## Passe AVANT le _ready des enfants : son corps et sa façon de flâner sont réglés quand ils
## démarrent.
func _enter_tree() -> void:
	var figure := $Figure as Figure
	figure.character = character if model.is_empty() else model
	figure.action = rest_action
	figure.facing = facing
	var wander := $Wander as Wanderer
	wander.radius = radius
	wander.speed = speed
	wander.rest_action = rest_action
	wander.walk_action = walk_action
	wander.greet_gesture = greet_gesture
	wander.feet = FEET


func _ready() -> void:
	_name_label.text = display_name if relation.is_empty() else "%s · %s" % [display_name, relation]
	_name_label.z_index = Interactable.LABEL_Z_INDEX
	_name_label.hide()
	set_physics_process(false)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	if voice.is_empty():
		return
	var talker := Talker.new()
	talker.name = "Voice"
	talker.voice = voice
	talker.voice_notes = voice_notes
	talker.chatter_interval = chatter_interval
	talker.position = Vector2(0.0, -VOICE_HEIGHT)
	add_child(talker)


## Ce qu'il dit en ce moment (vide s'il se tait).
func current_text() -> String:
	var talker := get_node_or_null(^"Voice") as Talker
	return "" if talker == null or not talker.is_speaking() else talker.current_text()


## L'habitant dont le nom s'affiche, parmi ceux qui ont le héros tout près : celui à qui E
## parlera, sinon le plus proche. Aucun si E vise autre chose (l'ombiasy, un objet) : c'est
## son nom à lui qui s'affiche.
static func named_near(player: Player) -> Villager:
	var focus := player.focused_interactable()
	if focus != null:
		var speaker := focus.get_parent() as Villager
		return speaker if _near.has(speaker) else null
	var nearest: Villager = null
	var best := INF
	for villager: Villager in _near:
		var distance := villager.global_position.distance_squared_to(player.global_position)
		if distance < best:
			best = distance
			nearest = villager
	return nearest


## Montre le nom du bon habitant (et cache les autres), parmi ceux qui ont le héros tout près.
static func _refresh_names(player: Player) -> void:
	var named := named_near(player)
	for villager: Villager in _near:
		villager._name_label.visible = villager == named


## Les habitants bougent : le plus proche peut changer d'un instant à l'autre.
func _physics_process(_delta: float) -> void:
	_name_label.visible = _player != null and Villager.named_near(_player) == self


func _exit_tree() -> void:
	_near.erase(self)


func _on_body_entered(body: Node2D) -> void:
	var player := body as Player
	if player == null:
		return
	_player = player
	if not _near.has(self):
		_near.append(self)
	if not player.focus_changed.is_connected(_on_focus_changed):
		player.focus_changed.connect(_on_focus_changed)
	set_physics_process(true)
	Villager._refresh_names(player)


func _on_body_exited(body: Node2D) -> void:
	var player := body as Player
	if player == null:
		return
	_player = null
	_near.erase(self)
	_name_label.hide()
	if player.focus_changed.is_connected(_on_focus_changed):
		player.focus_changed.disconnect(_on_focus_changed)
	set_physics_process(false)
	Villager._refresh_names(player)


## Le héros a choisi quelqu'un d'autre à qui parler : le nom suit tout de suite.
func _on_focus_changed(_focus: Interactable) -> void:
	if _player != null:
		Villager._refresh_names(_player)
