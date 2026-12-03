extends Node
## Bac à sable : le cœur de FADY en version texte. Ne fait pas partie du jeu.
## Ouvre fady_demo.tscn, appuie sur F6, puis regarde le panneau Sortie.
##
## Une partie démarre dans la forêt de l'Est : le FadyEngine tire en secret 3 à 5 fady.
## Chaque lettre fait un acte. À toi de deviner lesquels sont fady !
## Espace : révéler les fady de la partie (triche de débogage).

## Même graine = même tirage. Change-la pour obtenir une autre partie.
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


func _ready() -> void:
	EventBus.fady_broken.connect(_on_fady_broken)
	_choices = _build_choices()
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	FadyEngine.start_run(REGION, rng)
	_print_menu()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_accept"):
		_reveal_active_fady()
		return
	var key_event := event as InputEventKey
	if key_event == null or not key_event.pressed or key_event.echo:
		return
	# keycode suit la disposition du clavier : la touche A d'un clavier AZERTY donne bien KEY_A.
	var index := key_event.keycode - KEY_A
	if index >= 0 and index < _choices.size():
		_play(_choices[index])


func _play(choice: DemoChoice) -> void:
	print("\n> ", choice.label)
	_fady_broken_count = 0
	EventBus.player_acted.emit(choice.action)
	# Les signaux sont synchrones : à cette ligne, tous les écouteurs ont déjà réagi,
	# _on_fady_broken compris. On sait donc si l'acte a brisé un fady.
	if _fady_broken_count == 0:
		print("  ... rien ne se passe.")


func _on_fady_broken(fady: FadyDefinition, action: PlayerAction) -> void:
	_fady_broken_count += 1
	print("  !! FADY BRISÉ : %s" % fady.description)
	print("     hasina +%d, tody +%d   (acte : %s)" % [fady.hasina_reward, fady.tody_weight, action])


func _print_menu() -> void:
	print("=== FADY : démo du moteur de fady ===")
	print("Partie lancée dans %s (graine %d) : %d fady secrets sont actifs." % [
		REGION, SEED, FadyEngine.active_fady.size(),
	])
	for i: int in _choices.size():
		print("  [%s] %s" % [char(KEY_A + i), _choices[i].label])
	print("  [Espace] révéler les fady de la partie (triche)")


func _reveal_active_fady() -> void:
	print("\n(triche) Fady de cette partie :")
	for fady: FadyDefinition in FadyEngine.active_fady:
		print("  - %s" % fady.description)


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
