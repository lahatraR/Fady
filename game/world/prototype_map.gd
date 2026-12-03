extends Node2D
## Le prototype jouable : un village et une forêt en carrés (GDD, section 20).
##
## Ce script lance la partie et relie les pièces entre elles. Il ne contient aucune règle :
## les zones, les objets et le joueur émettent des actes, le FadyEngine les juge, et ce
## script se contente de prévenir le joueur.

const REGION := &"east_forest"

var _last_tier: TodyRules.Tier
## L'objet du monde dont le menu d'actes est ouvert, ou null.
var _current_object: WorldObject

@onready var _player: Player = %Player
@onready var _clock: WorldClock = %WorldClock
@onready var _hud: Hud = %Hud
@onready var _ombiasy: Interactable = %Ombiasy


func _ready() -> void:
	# Une graine différente à chaque lancement. Elle s'affiche dans la Sortie : avec elle,
	# on peut rejouer exactement la même partie, ou la partager avec un testeur.
	var run_seed := randi()
	Run.start(REGION, run_seed)
	print("Partie lancée dans %s, graine %d" % [REGION, run_seed])
	_last_tier = TodyManager.tier_of(REGION)
	EventBus.fady_broken.connect(_on_fady_broken)
	_clock.phase_changed.connect(_on_phase_changed)
	_player.shoes_changed.connect(_on_player_changed)
	_player.item_changed.connect(_on_player_changed)
	_ombiasy.interacted.connect(_on_ombiasy_interacted)
	_hud.sikidy_panel.closed.connect(_on_screen_closed)
	_hud.act_menu.option_chosen.connect(_on_act_chosen)
	_hud.act_menu.closed.connect(_on_screen_closed)
	_hud.notebook_panel.closed.connect(_on_screen_closed)
	# Un groupe réunit des nœuds dispersés dans la scène : ici, tous les objets du monde.
	# bind() ajoute l'objet à l'appel, pour savoir LEQUEL a été utilisé.
	for object: WorldObject in get_tree().get_nodes_in_group(WorldObject.GROUP):
		object.interacted.connect(_on_world_object_interacted.bind(object))
	_refresh_status()
	_hud.notify("Bienvenue au village. Des fady secrets pèsent sur la forêt.")


## Tab ouvre le carnet, sauf si un autre écran est déjà ouvert (le joueur est alors figé).
## L'écran du carnet, lui, gère Tab pour se refermer.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"open_notebook") and not _player.frozen:
		_player.frozen = true
		_hud.notebook_panel.open()
		get_viewport().set_input_as_handled()


func _on_world_object_interacted(_by: Player, object: WorldObject) -> void:
	_current_object = object
	_player.frozen = true
	_hud.act_menu.open(object.display_name, object.available_options(_player))


func _on_act_chosen(option: ActOption) -> void:
	# Le message du choix d'abord : si l'acte brise un fady, son message s'affichera dessous.
	if not option.message.is_empty():
		_hud.notify(option.message)
	_current_object.perform(option, _player)


func _on_ombiasy_interacted(_by: Player) -> void:
	_player.frozen = true
	_hud.sikidy_panel.open()


## Un écran (sikidy, menu d'actes, carnet) vient de se fermer : le joueur reprend la main.
func _on_screen_closed() -> void:
	_player.frozen = false
	_current_object = null
	_refresh_status()


func _on_fady_broken(fady: FadyDefinition, _action: PlayerAction, deliberate: bool) -> void:
	var how := "volontairement" if deliberate else "sans le savoir"
	var message := "Tu as brisé un fady %s : %s" % [how, fady.description]
	if not deliberate:
		message += "\n" + GameText.FADY_NOTED
	var tier: TodyRules.Tier = TodyManager.tier_of(REGION)
	if tier != _last_tier:
		_last_tier = tier
		message += "\nLe monde change : %s" % TodyRules.tier_name(tier)
	_hud.notify(message)
	_refresh_status()


func _on_phase_changed(is_night: bool) -> void:
	if is_night:
		_hud.notify(GameText.NIGHT_FALLS)
	else:
		_hud.notify(GameText.SACRED_DAY_BREAKS if _clock.is_sacred_day else GameText.DAY_BREAKS)
	_refresh_status()


## Le joueur a changé (chaussures, objet porté) : on met l'affichage à jour.
func _on_player_changed(_value: Variant) -> void:
	_refresh_status()


func _refresh_status() -> void:
	var tody: int = TodyManager.tody_of(REGION)
	var hasina: int = TodyManager.hasina
	var seeds: int = Sikidy.seeds
	var day_text := GameText.DAY_NUMBER % _clock.day
	if _clock.is_sacred_day:
		day_text += GameText.SACRED_DAY_TAG
	var hands := GameText.HANDS_FREE
	if not _player.carried_item.is_empty():
		hands = GameText.CARRYING % GameText.SUBJECTS.get(_player.carried_item, _player.carried_item)
	_hud.show_status("Hasina %d  ·  Tody %d (%s)  ·  Graines %d  ·  %s, %s  ·  %s  ·  %s" % [
		hasina, tody, TodyRules.tier_name(TodyRules.tier_for(tody)), seeds,
		day_text, GameText.PHASE_NIGHT if _clock.is_night else GameText.PHASE_DAY,
		GameText.SHOES_ON if _player.wearing_shoes else GameText.SHOES_OFF, hands,
	])
