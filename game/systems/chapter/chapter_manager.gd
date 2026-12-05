extends Node
## Le chapitre en cours (autoload « ChapterManager ») : le souffle du héros et le jugement des
## razana. Les règles elles-mêmes sont dans ChapterRules.
##
## Un chapitre ne se perd pas :
## - à bout de souffle (un coup reçu, un fady brisé par ignorance), le héros s'évanouit ; la
##   carte le ramène chez Bebe Soa, et wake_up() lui rend son souffle contre un peu d'argent et
##   de hasina ;
## - au jugement, s'il manque des fady, les razana attendront : le joueur peut revenir devant
##   l'Arbre un autre jour (une fois par jour).
##
## Rien n'est sauvegardé ici. Ce qui doit survivre (fady confirmés, tody, argent) est confié
## au Notebook, au TodyManager et à la Campaign.

## Souffles restants.
var breath := ChapterRules.MAX_BREATH
## Le bilan du dernier jugement rendu dans ce chapitre, ou null.
var last_report: JudgementReport

var _region: StringName
var _tody_at_start := 0
var _broken_by_ignorance := 0
var _broken_deliberately := 0
## Le jour du dernier jugement (0 : aucun encore). L'Arbre n'écoute qu'une parole par jour.
var _judged_on_day := 0


func _ready() -> void:
	EventBus.fady_broken.connect(_on_fady_broken)


## Un chapitre commence dans cette région : le souffle revient en entier.
func start_chapter(region: StringName) -> void:
	_region = region
	breath = ChapterRules.MAX_BREATH
	last_report = null
	_tody_at_start = TodyManager.tody_of(region)
	_broken_by_ignorance = 0
	_broken_deliberately = 0
	_judged_on_day = 0


## L'ombiasy soigne : un souffle perdu revient, contre du hasina (prix dans HasinaRules).
## Renvoie faux, sans rien changer, si le souffle est complet ou si le joueur n'a pas assez
## de hasina.
func buy_breath() -> bool:
	if not HasinaRules.can_restore_breath(breath, TodyManager.hasina):
		return false
	TodyManager.spend_hasina(HasinaRules.BREATH_PRICE)
	breath += 1
	return true


## Le héros reçoit un coup en combat : il perd damage souffles. Renvoie ce qu'il en reste.
## À zéro, il s'évanouit (HeroCombat).
func take_hit(damage: int) -> int:
	breath = maxi(breath - damage, 0)
	return breath


## Le souffle revient en entier.
func restore_breath() -> void:
	breath = ChapterRules.MAX_BREATH


## Le héros revient à lui chez Bebe Soa, après s'être évanoui : son souffle est revenu, mais
## il a perdu un peu d'argent et de hasina (ChapterRules.faint_loss). Renvoie ce qu'il a perdu,
## pour le lui dire.
func wake_up() -> ChapterRules.FaintLoss:
	var loss := ChapterRules.faint_loss(Campaign.money, TodyManager.hasina)
	if loss.money > 0:
		Campaign.spend(loss.money)
	if loss.hasina > 0:
		TodyManager.spend_hasina(loss.hasina)
	restore_breath()
	return loss


## Vrai si l'Arbre des razana peut écouter le joueur ce jour-là : une parole par jour.
func can_be_judged(day: int) -> bool:
	return _judged_on_day != day


## Le jugement des razana, rendu ce jour-là : juge les accusations du joueur et en applique
## les conséquences (les fady bien nommés entrent pour toujours dans le carnet, les fausses
## accusations coûtent du tody). Annonce le bilan sur l'EventBus (judgement_given).
func judge(accusations: Array[Accusation], day: int) -> JudgementReport:
	var active_fady: Array[FadyDefinition] = FadyEngine.active_fady
	var judgement := ChapterRules.judge(accusations, active_fady)
	for fady: FadyDefinition in judgement.named:
		Notebook.confirm(fady.id)
	var penalty := judgement.wrong_count * ChapterRules.FALSE_ACCUSATION_TODY
	if penalty > 0:
		TodyManager.add_tody(_region, penalty)
	_judged_on_day = day
	last_report = _report(judgement, penalty, day)
	EventBus.judgement_given.emit(last_report)
	return last_report


func _on_fady_broken(_fady: FadyDefinition, _action: PlayerAction, deliberate: bool) -> void:
	if deliberate:
		_broken_deliberately += 1
	else:
		_broken_by_ignorance += 1
	var cost := ChapterRules.breath_cost(deliberate)
	if cost == 0 or breath == 0:
		return
	breath = maxi(breath - cost, 0)
	# À zéro, la carte fait s'évanouir le héros.
	EventBus.breath_lost.emit(breath)


func _report(judgement: Judgement, penalty: int, day: int) -> JudgementReport:
	var report := JudgementReport.new()
	report.ending = judgement.ending
	report.judgement = judgement
	report.day = day
	report.active_count = FadyEngine.active_fady.size()
	report.hidden_count = judgement.hidden_count
	report.false_accusation_tody = penalty
	report.hasina_earned = TodyManager.hasina_earned
	report.hasina = TodyManager.hasina
	report.tody_before = _tody_at_start
	report.tody_after = TodyManager.tody_of(_region)
	report.broken_by_ignorance = _broken_by_ignorance
	report.broken_deliberately = _broken_deliberately
	return report
