extends Node2D
## Le prototype jouable : un village et une forêt en carrés (GDD, section 20).
##
## Ce script lance la partie et relie les pièces entre elles. Il ne contient aucune règle :
## les zones et le joueur émettent des actes, le FadyEngine les juge, et ce script se
## contente de prévenir le joueur.

const REGION := &"east_forest"

var _last_tier: TodyRules.Tier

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
	_player.shoes_changed.connect(_on_shoes_changed)
	_ombiasy.interacted.connect(_on_ombiasy_interacted)
	_hud.sikidy_panel.closed.connect(_on_sikidy_closed)
	_refresh_status()
	_hud.notify("Bienvenue au village. Des fady secrets pèsent sur la forêt.")


func _on_fady_broken(fady: FadyDefinition, _action: PlayerAction, deliberate: bool) -> void:
	var how := "volontairement" if deliberate else "sans le savoir"
	var message := "Tu as brisé un fady %s : %s" % [how, fady.description]
	var tier: TodyRules.Tier = TodyManager.tier_of(REGION)
	if tier != _last_tier:
		_last_tier = tier
		message += "\nLe monde change : %s" % TodyRules.tier_name(tier)
	_hud.notify(message)
	_refresh_status()


func _on_phase_changed(is_night: bool) -> void:
	_hud.notify(GameText.NIGHT_FALLS if is_night else GameText.DAY_BREAKS)
	_refresh_status()


func _on_shoes_changed(_wearing: bool) -> void:
	_refresh_status()


func _on_ombiasy_interacted(_by: Player) -> void:
	_player.frozen = true
	_hud.sikidy_panel.open()


func _on_sikidy_closed() -> void:
	_player.frozen = false
	_refresh_status()


func _refresh_status() -> void:
	var tody: int = TodyManager.tody_of(REGION)
	var hasina: int = TodyManager.hasina
	var seeds: int = Sikidy.seeds
	_hud.show_status("Hasina %d   ·   Tody %d (%s)   ·   Graines %d   ·   %s   ·   %s" % [
		hasina, tody, TodyRules.tier_name(TodyRules.tier_for(tody)), seeds,
		GameText.PHASE_NIGHT if _clock.is_night else GameText.PHASE_DAY,
		GameText.SHOES_ON if _player.wearing_shoes else GameText.SHOES_OFF,
	])
