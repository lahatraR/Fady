extends Node
## Bac à sable : le cœur de FADY. Ne fait pas partie du jeu.
## Ouvre fady_demo.tscn, appuie sur F6, puis regarde le panneau Sortie.
##
## Une partie démarre dans la forêt de l'Est : le FadyEngine tire en secret 3 à 5 fady.
## Chaque lettre fait un acte. À toi de deviner lesquels sont fady !
## S : ouvrir l'écran du sikidy (coûte des graines, le prix monte à chaque fois).
## Espace : révéler les fady de la partie (triche de débogage).
## Retour arrière : effacer la sauvegarde (le monde oublie tout).
##
## Relance la démo (F6) après avoir brisé un fady : le tody et le carnet sont conservés,
## et briser à nouveau ce fady devient un acte volontaire.

## Même graine = même partie. Change-la pour obtenir un autre tirage.
const SEED := 2027
const REGION := &"east_forest"


## Un acte proposé dans la démo : le texte du menu et l'action envoyée sur l'EventBus.
class DemoChoice:
	var label: String
	var action: PlayerAction

	func _init(p_label: String, p_action: PlayerAction) -> void:
		label = p_label
		action = p_action


var _choices: Array[DemoChoice] = []
var _fady_broken_count := 0

# « $Nom » désigne un enfant direct de ce nœud dans la scène. Ici, l'écran du sikidy,
# instancié dans fady_demo.tscn.
@onready var _sikidy_panel: SikidyPanel = $SikidyPanel


func _ready() -> void:
	EventBus.fady_broken.connect(_on_fady_broken)
	_sikidy_panel.closed.connect(_print_state)
	_choices = _build_choices()
	# Plus tard, un RunManager lancera la partie pour tous les systèmes d'un coup.
	FadyEngine.start_run(REGION, _rng_for("fady"))
	TodyManager.start_run(REGION)
	Sikidy.start_run(_rng_for("sikidy"))
	_print_menu()


## Un générateur aléatoire par système, tous dérivés de la graine de la partie.
## Ainsi, consulter le sikidy ne décale pas le tirage des fady, et chaque système
## reste reproductible même si on en ajoute d'autres plus tard.
func _rng_for(system: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%d:%s" % [SEED, system])
	return rng


func _unhandled_input(event: InputEvent) -> void:
	# Pendant que l'écran du sikidy est ouvert, c'est lui qui reçoit les touches.
	if _sikidy_panel.visible:
		return
	var key_event := event as InputEventKey
	if key_event == null or not key_event.pressed or key_event.echo:
		return
	# keycode suit la disposition du clavier : la touche A d'un clavier AZERTY donne bien KEY_A.
	match key_event.keycode:
		KEY_SPACE:
			_reveal_active_fady()
		KEY_BACKSPACE:
			SaveManager.reset()
			print("\nSauvegarde effacée : les ancêtres ont tout oublié.")
			_print_state()
		KEY_S:
			_sikidy_panel.open()
		_:
			var index := key_event.keycode - KEY_A
			if index >= 0 and index < _choices.size():
				_play(_choices[index])


func _play(choice: DemoChoice) -> void:
	print("\n> ", choice.label)
	var tier_before: TodyRules.Tier = TodyManager.tier_of(REGION)
	_fady_broken_count = 0
	EventBus.player_acted.emit(choice.action)
	# Les signaux sont synchrones : à cette ligne, tous les écouteurs ont déjà réagi
	# (Notebook, TodyManager et _on_fady_broken). L'état affiché est donc à jour.
	if _fady_broken_count == 0:
		print("  ... rien ne se passe.")
		return
	_print_state()
	var tier_after: TodyRules.Tier = TodyManager.tier_of(REGION)
	if tier_after != tier_before:
		print("  >>> Le monde change : palier « %s »" % TodyRules.tier_name(tier_after))


func _on_fady_broken(fady: FadyDefinition, _action: PlayerAction, deliberate: bool) -> void:
	_fady_broken_count += 1
	var how := "volontairement" if deliberate else "par ignorance"
	print("  !! FADY BRISÉ %s : %s" % [how, fady.description])
	print("     hasina +%d, tody +%d" % [
		TodyRules.hasina_gain(fady, deliberate), TodyRules.tody_gain(fady, deliberate),
	])


func _print_menu() -> void:
	print("=== FADY : démo du moteur de fady ===")
	print("Partie lancée dans %s (graine %d) : %d fady secrets sont actifs." % [
		REGION, SEED, FadyEngine.active_fady.size(),
	])
	print("Le monde se souvient :")
	_print_state()
	for i: int in _choices.size():
		print("  [%s] %s" % [char(KEY_A + i), _choices[i].label])
	print("  [S] ouvrir le sikidy")
	print("  [Espace] révéler les fady de la partie (triche)")
	print("  [Retour arrière] effacer la sauvegarde")


func _print_state() -> void:
	var tody: int = TodyManager.tody_of(REGION)
	print("  Hasina : %d  |  Tody %s : %d (%s)  |  Fady confirmés : %d  |  Graines : %d" % [
		TodyManager.hasina, REGION, tody, TodyRules.tier_name(TodyRules.tier_for(tody)),
		Notebook.confirmed_count(), Sikidy.seeds,
	])


func _reveal_active_fady() -> void:
	print("\n(triche) Fady de cette partie :")
	for fady: FadyDefinition in FadyEngine.active_fady:
		var known: String = " [confirmé]" if Notebook.is_confirmed(fady.id) else ""
		print("  - %s%s" % [fady.description, known])


func _build_choices() -> Array[DemoChoice]:
	var choices: Array[DemoChoice] = [
		_choice("Siffler la nuit", PlayerAction.new(PlayerAction.Verb.WHISTLE)
				.with_circumstances([PlayerAction.Circumstance.NIGHT])),
		_choice("Siffler le jour", PlayerAction.new(PlayerAction.Verb.WHISTLE)),
		_choice("Tuer un lémurien", PlayerAction.new(PlayerAction.Verb.KILL)
				.with_target(&"lemur")),
		_choice("Tuer un fosa", PlayerAction.new(PlayerAction.Verb.KILL)
				.with_target(&"fosa")),
		_choice("Pointer un tombeau du doigt", PlayerAction.new(PlayerAction.Verb.POINT_AT)
				.with_target(&"tomb")),
		_choice("Entrer chaussé dans le bois sacré", PlayerAction.new(PlayerAction.Verb.ENTER)
				.with_target(&"sacred_wood")
				.with_circumstances([PlayerAction.Circumstance.WEARING_SHOES])),
		_choice("Entrer pieds nus dans le bois sacré", PlayerAction.new(PlayerAction.Verb.ENTER)
				.with_target(&"sacred_wood")),
		_choice("Offrir un cadeau de la main gauche", PlayerAction.new(PlayerAction.Verb.GIVE)
				.with_target(&"villager")
				.with_circumstances([PlayerAction.Circumstance.LEFT_HAND])),
		_choice("Traverser la rivière avec du miel", PlayerAction.new(PlayerAction.Verb.CROSS)
				.with_target(&"river")
				.with_item(&"honey")),
		_choice("Creuser un jour fady", PlayerAction.new(PlayerAction.Verb.DIG)
				.with_circumstances([PlayerAction.Circumstance.SACRED_DAY])),
		_choice("Prononcer le nom d'un esprit", PlayerAction.new(PlayerAction.Verb.SAY)
				.with_target(&"spirit_name")),
		_choice("Couper la parole à un ancien", PlayerAction.new(PlayerAction.Verb.INTERRUPT)
				.with_target(&"elder")),
		_choice("Se retourner en sortant d'un lieu saint", PlayerAction.new(PlayerAction.Verb.TURN_BACK)
				.with_circumstances([PlayerAction.Circumstance.LEAVING_SACRED_PLACE])),
	]
	return choices


## Tous les actes de la démo ont lieu dans la même région.
func _choice(label: String, action: PlayerAction) -> DemoChoice:
	return DemoChoice.new(label, action.with_location(REGION))
