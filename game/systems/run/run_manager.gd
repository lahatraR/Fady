extends Node
## La partie en cours et sa fin (autoload « RunManager »).
##
## Tient le souffle du joueur, rend le jugement des razana, et annonce la fin de la partie
## sur l'EventBus (run_ended). Les règles elles-mêmes sont dans RunRules.
##
## Rien n'est sauvegardé ici : le souffle est propre à chaque partie. Ce qui doit survivre
## (fady confirmés, tody) est confié au Notebook et au TodyManager.

## Souffles restants dans la partie en cours.
var breath := RunRules.STARTING_BREATH
## Vrai dès que la partie est terminée (jugement rendu ou souffle éteint).
var is_over := false
## Le bilan de la dernière partie terminée, ou null.
var result: RunResult

var _region: StringName
var _tody_at_start := 0
var _broken_by_ignorance := 0
var _broken_deliberately := 0


func _ready() -> void:
	EventBus.fady_broken.connect(_on_fady_broken)


## Nouvelle partie : le souffle revient en entier.
func start_run(region: StringName) -> void:
	_region = region
	breath = RunRules.STARTING_BREATH
	is_over = false
	result = null
	_tody_at_start = TodyManager.tody_of(region)
	_broken_by_ignorance = 0
	_broken_deliberately = 0


## L'ombiasy soigne : un souffle perdu revient, contre du hasina (prix dans HasinaRules).
## Renvoie faux, sans rien changer, si le souffle est complet, si le joueur n'a pas assez
## de hasina, ou si la partie est terminée.
func buy_breath() -> bool:
	if is_over or not HasinaRules.can_restore_breath(breath, TodyManager.hasina):
		return false
	TodyManager.spend_hasina(HasinaRules.BREATH_PRICE)
	breath += 1
	return true


## Le héros reçoit un coup en combat : il perd damage souffles. Renvoie ce qu'il en reste.
## À zéro, il s'évanouit (HeroCombat) et la carte le ramène chez Bebe Soa : contrairement aux
## fady brisés, un combat perdu ne termine pas le chapitre.
func take_hit(damage: int) -> int:
	if is_over:
		return breath
	breath = maxi(breath - damage, 0)
	return breath


## Le héros revient à lui (soigné chez Bebe Soa) : son souffle revient en entier.
func restore_breath() -> void:
	if not is_over:
		breath = RunRules.STARTING_BREATH


## Le jugement des razana : juge les accusations du joueur, en applique les conséquences
## (les fady bien nommés entrent pour toujours dans le carnet, les fausses accusations
## coûtent du tody), puis termine la partie.
func judge(accusations: Array[Accusation]) -> RunResult:
	assert(not is_over, "La partie est déjà terminée")
	var active_fady: Array[FadyDefinition] = FadyEngine.active_fady
	var judgement := RunRules.judge(accusations, active_fady)
	for fady: FadyDefinition in judgement.named:
		Notebook.confirm(fady.id)
	var penalty := judgement.wrong_count * RunRules.FALSE_ACCUSATION_TODY
	if penalty > 0:
		TodyManager.add_tody(_region, penalty)
	_finish(judgement.ending, judgement, penalty)
	return result


func _on_fady_broken(_fady: FadyDefinition, _action: PlayerAction, deliberate: bool) -> void:
	if is_over:
		return
	if deliberate:
		_broken_deliberately += 1
	else:
		_broken_by_ignorance += 1
	var cost := RunRules.breath_cost(deliberate)
	if cost == 0:
		return
	breath = maxi(breath - cost, 0)
	EventBus.breath_lost.emit(breath)
	if breath == 0:
		is_over = true
		# En différé (à la fin de l'image) : le fady brisé finit d'abord d'être traité
		# partout (tody, carnet, message, éclair rouge), puis la partie s'achève.
		_finish.call_deferred(RunRules.Ending.BREATH_LOST, null, 0)


func _finish(ending: RunRules.Ending, judgement: Judgement, penalty: int) -> void:
	is_over = true
	result = RunResult.new()
	result.ending = ending
	result.judgement = judgement
	var active_fady: Array[FadyDefinition] = FadyEngine.active_fady
	result.active_count = active_fady.size()
	if judgement != null:
		result.hidden_count = judgement.hidden_count
	else:
		# Sans jugement, seuls les fady confirmés (brisés, ou connus d'avant) sont « vus ».
		for fady: FadyDefinition in active_fady:
			if not Notebook.is_confirmed(fady.id):
				result.hidden_count += 1
	result.false_accusation_tody = penalty
	result.hasina_earned = TodyManager.hasina_earned
	result.hasina = TodyManager.hasina
	result.tody_before = _tody_at_start
	result.tody_after = TodyManager.tody_of(_region)
	result.broken_by_ignorance = _broken_by_ignorance
	result.broken_deliberately = _broken_deliberately
	EventBus.run_ended.emit(result)
