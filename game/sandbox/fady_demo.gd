extends Node
## Bac à sable : le cœur de FADY en version texte. Ne fait pas partie du jeu.
## Ouvre fady_demo.tscn, appuie sur F6, puis regarde le panneau Sortie.
##
## Une partie démarre dans la forêt de l'Est : le FadyEngine tire en secret 3 à 5 fady.
## Chaque lettre fait un acte. À toi de deviner lesquels sont fady !
## S : consulter le sikidy (coûte des graines, le prix monte à chaque fois).
## Espace : révéler les fady de la partie (triche de débogage).
## Retour arrière : effacer la sauvegarde (le monde oublie tout).
##
## Relance la démo (F6) après avoir brisé un fady : le tody et le carnet sont conservés,
## et briser à nouveau ce fady devient un acte volontaire.

## Même graine = même partie. Change-la pour obtenir un autre tirage.
const SEED := 2027
const REGION := &"east_forest"

## Textes affichés. Dans le vrai jeu, ils passeront par le système de traduction de Godot.
const VERB_LABELS := {
	PlayerAction.Verb.ENTER: "entrer",
	PlayerAction.Verb.TOUCH: "toucher",
	PlayerAction.Verb.POINT_AT: "pointer du doigt",
	PlayerAction.Verb.WHISTLE: "siffler",
	PlayerAction.Verb.DIG: "creuser",
	PlayerAction.Verb.CROSS: "traverser",
	PlayerAction.Verb.KILL: "tuer",
	PlayerAction.Verb.EAT: "manger",
	PlayerAction.Verb.GIVE: "offrir",
	PlayerAction.Verb.SAY: "prononcer",
	PlayerAction.Verb.INTERRUPT: "couper la parole",
	PlayerAction.Verb.TURN_BACK: "se retourner",
}
const SUBJECT_LABELS := {
	&"lemur": "lémurien",
	&"fosa": "fosa",
	&"tomb": "tombeau",
	&"sacred_wood": "bois sacré",
	&"river": "rivière",
	&"honey": "miel",
	&"spirit_name": "nom d'un esprit",
	&"elder": "ancien",
	&"villager": "villageois",
}
const CIRCUMSTANCE_LABELS := {
	PlayerAction.Circumstance.NIGHT: "la nuit",
	PlayerAction.Circumstance.SACRED_DAY: "un jour fady",
	PlayerAction.Circumstance.WEARING_SHOES: "chaussé",
	PlayerAction.Circumstance.LEFT_HAND: "main gauche",
	PlayerAction.Circumstance.LEAVING_SACRED_PLACE: "en sortant d'un lieu saint",
}
const ANSWER_LABELS := {
	SikidyRules.Answer.NOT_ASKED: "-",
	SikidyRules.Answer.FORBIDDEN: "INTERDIT",
	SikidyRules.Answer.ALLOWED: "permis",
	SikidyRules.Answer.UNKNOWN: "inconnu (brouillé)",
}

## Ce que les touches font en ce moment : jouer un acte, ou répondre au sikidy étape par étape.
enum Mode { ACTING, ASKING_ACT, ASKING_SUBJECT, ASKING_CIRCUMSTANCE }


## Un acte proposé dans la démo : le texte du menu et l'action envoyée sur l'EventBus.
class DemoChoice:
	var label: String
	var action: PlayerAction

	func _init(p_label: String, p_action: PlayerAction) -> void:
		label = p_label
		action = p_action


var _choices: Array[DemoChoice] = []
var _fady_broken_count := 0
var _mode := Mode.ACTING
## La question au sikidy en cours de construction.
var _question: SikidyQuestion


func _ready() -> void:
	EventBus.fady_broken.connect(_on_fady_broken)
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
	var key_event := event as InputEventKey
	if key_event == null or not key_event.pressed or key_event.echo:
		return
	if _mode != Mode.ACTING:
		_on_sikidy_key(key_event.keycode)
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
			_start_sikidy()
		_:
			var index := key_event.keycode - KEY_A
			if index >= 0 and index < _choices.size():
				_play(_choices[index])


# --- Actes ----------------------------------------------------------------------------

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


# --- Sikidy ---------------------------------------------------------------------------

func _start_sikidy() -> void:
	if not Sikidy.can_consult():
		print("\nPas assez de graines : il en faut %d, tu en as %d." % [Sikidy.next_cost(), Sikidy.seeds])
		return
	_question = SikidyQuestion.new()
	_mode = Mode.ASKING_ACT
	print("\n=== Sikidy : %d graines, cette consultation en coûte %d (Échap : annuler) ===" % [
		Sikidy.seeds, Sikidy.next_cost(),
	])
	_print_sikidy_options()


## Une étape du sikidy : la lettre choisie remplit une colonne, puis on passe à la suivante.
func _on_sikidy_key(keycode: Key) -> void:
	if keycode == KEY_ESCAPE:
		_mode = Mode.ACTING
		print("  Consultation annulée, aucune graine dépensée.")
		return
	var options := _sikidy_options()
	# [A] = « rien » (colonne non interrogée), puis une lettre par option.
	var index := keycode - KEY_A
	if index < 0 or index > options.size():
		return
	var chosen: Variant = null
	if index > 0:
		chosen = options.keys()[index - 1]
	print("    -> %s" % ("(rien)" if chosen == null else options[chosen]))
	match _mode:
		Mode.ASKING_ACT:
			if chosen != null:
				_question.about_act(chosen)
			_mode = Mode.ASKING_SUBJECT
		Mode.ASKING_SUBJECT:
			if chosen != null:
				_question.about_subject(chosen)
			_mode = Mode.ASKING_CIRCUMSTANCE
		Mode.ASKING_CIRCUMSTANCE:
			if chosen != null:
				_question.about_circumstance(chosen)
			_consult()
			return
	_print_sikidy_options()


func _consult() -> void:
	_mode = Mode.ACTING
	if _question.is_empty():
		print("  Question vide : consultation annulée, aucune graine dépensée.")
		return
	var cost: int = Sikidy.next_cost()
	var answers: Array[SikidyRules.Answer] = Sikidy.consult(_question)
	print("  Le sikidy répond (%d graines dépensées, %d restantes) :" % [cost, Sikidy.seeds])
	var asked := _asked_labels()
	var titles: Array[String] = ["ACTE", "SUR QUOI", "QUAND"]
	for column: int in answers.size():
		print("    %-9s %-28s -> %s" % [titles[column], asked[column], ANSWER_LABELS[answers[column]]])


## Les options de l'étape en cours : valeur -> libellé.
func _sikidy_options() -> Dictionary:
	match _mode:
		Mode.ASKING_ACT:
			return VERB_LABELS
		Mode.ASKING_SUBJECT:
			return SUBJECT_LABELS
		Mode.ASKING_CIRCUMSTANCE:
			return CIRCUMSTANCE_LABELS
	return {}


func _print_sikidy_options() -> void:
	var titles := {
		Mode.ASKING_ACT: "Colonne ACTE : quel acte ?",
		Mode.ASKING_SUBJECT: "Colonne SUR QUOI : quelle chose ou quel être ?",
		Mode.ASKING_CIRCUMSTANCE: "Colonne QUAND : quelle circonstance ?",
	}
	print("  ", titles[_mode])
	var options := _sikidy_options()
	var line := "    [A] (rien)"
	var letter := 1
	for value: Variant in options:
		line += "   [%s] %s" % [char(KEY_A + letter), options[value]]
		letter += 1
	print(line)


## Le libellé de l'élément demandé dans chaque colonne, dans l'ordre de SikidyRules.Column.
func _asked_labels() -> Array[String]:
	var act: String = VERB_LABELS[_question.act] if _question.has_act else "(rien)"
	var subject: String = SUBJECT_LABELS.get(_question.subject, "(rien)")
	var circumstance: String = (
		CIRCUMSTANCE_LABELS[_question.circumstance] if _question.has_circumstance else "(rien)"
	)
	return [act, subject, circumstance]


# --- Affichage ------------------------------------------------------------------------

func _print_menu() -> void:
	print("=== FADY : démo du moteur de fady ===")
	print("Partie lancée dans %s (graine %d) : %d fady secrets sont actifs." % [
		REGION, SEED, FadyEngine.active_fady.size(),
	])
	print("Le monde se souvient :")
	_print_state()
	for i: int in _choices.size():
		print("  [%s] %s" % [char(KEY_A + i), _choices[i].label])
	print("  [S] consulter le sikidy")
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
