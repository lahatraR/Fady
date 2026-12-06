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
## Ce qui ne vaut que pour le chapitre en cours (le souffle, le jour, le jour du dernier
## jugement) est sauvegardé ici : quitter puis reprendre le chapitre le retrouve tel quel. Le
## savoir qui dure (fady confirmés, tody, argent) est confié au Notebook, au TodyManager et à
## la Campaign.

const SAVE_SECTION := "chapter"

## Souffles restants.
var breath := ChapterRules.MAX_BREATH
## Le jour du chapitre, et s'il fait nuit : la carte les note (note_time) et règle son
## horloge dessus quand le chapitre reprend.
var day := 1
var is_night := false
## Le bilan du dernier jugement rendu dans ce chapitre, ou null.
var last_report: JudgementReport
## Les rencontres des lieux de combat menées à leur fin dans ce chapitre (un esprit apaisé,
## des pilleurs ligotés...), par leur nom (Encounters) : elles ne reviennent pas.
var overcome: Array[StringName] = []

var _region: StringName
var _tody_at_start := 0
var _broken_by_ignorance := 0
var _broken_deliberately := 0
## Le jour du dernier jugement (0 : aucun encore). L'Arbre n'écoute qu'une parole par jour.
var _judged_on_day := 0
## La clé du chapitre en cours (Chapter.key_of), ou "" : rien n'est alors sauvegardé.
var _chapter_key := ""
## Ce que la sauvegarde garde du chapitre commencé.
var _saved: Dictionary = {}


func _ready() -> void:
	_load()
	EventBus.fady_broken.connect(_on_fady_broken)
	EventBus.profile_reset.connect(_load)


## Un chapitre commence dans cette région : le souffle revient en entier, au premier jour.
## Si la sauvegarde connaît ce chapitre (même clé), il reprend là où il en était.
func start_chapter(region: StringName, key: String = "") -> void:
	_region = region
	breath = ChapterRules.MAX_BREATH
	day = 1
	is_night = false
	last_report = null
	_tody_at_start = TodyManager.tody_of(region)
	_broken_by_ignorance = 0
	_broken_deliberately = 0
	_judged_on_day = 0
	overcome = []
	_chapter_key = key
	if not key.is_empty() and _saved.get("key", "") == key:
		_restore(_saved)
	_save()


## Le temps a passé (la nuit tombe, le jour se lève) : on le retient pour la reprise.
func note_time(p_day: int, p_is_night: bool) -> void:
	day = p_day
	is_night = p_is_night
	_save()


## L'ombiasy soigne : un souffle perdu revient, contre du hasina (prix dans HasinaRules).
## Renvoie faux, sans rien changer, si le souffle est complet ou si le joueur n'a pas assez
## de hasina.
func buy_breath() -> bool:
	if not HasinaRules.can_restore_breath(breath, TodyManager.hasina):
		return false
	TodyManager.spend_hasina(HasinaRules.BREATH_PRICE)
	breath += 1
	_save()
	return true


## Le héros reçoit un coup en combat : il perd damage souffles. Renvoie ce qu'il en reste.
## À zéro, il s'évanouit (HeroCombat).
func take_hit(damage: int) -> int:
	breath = maxi(breath - damage, 0)
	_save()
	return breath


## Une rencontre est menée à sa fin (Encounters) : elle ne reviendra pas dans ce chapitre.
func note_overcome(encounter: StringName) -> void:
	if not overcome.has(encounter):
		overcome.append(encounter)
		_save()


## Vrai si cette rencontre a déjà été menée à sa fin dans ce chapitre.
func is_overcome(encounter: StringName) -> bool:
	return overcome.has(encounter)


## Le souffle revient en entier.
func restore_breath() -> void:
	breath = ChapterRules.MAX_BREATH
	_save()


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
func can_be_judged(on_day: int) -> bool:
	return _judged_on_day != on_day


## Le jugement des razana, rendu ce jour-là : juge les accusations du joueur et en applique
## les conséquences (les fady bien nommés entrent pour toujours dans le carnet, les fausses
## accusations coûtent du tody). Annonce le bilan sur l'EventBus (judgement_given).
func judge(accusations: Array[Accusation], on_day: int) -> JudgementReport:
	var active_fady: Array[FadyDefinition] = FadyEngine.active_fady
	var judgement := ChapterRules.judge(accusations, active_fady)
	for fady: FadyDefinition in judgement.named:
		Notebook.confirm(fady.id)
	var penalty := judgement.wrong_count * ChapterRules.FALSE_ACCUSATION_TODY
	if penalty > 0:
		TodyManager.add_tody(_region, penalty)
	_judged_on_day = on_day
	_save()
	last_report = _report(judgement, penalty, on_day)
	EventBus.judgement_given.emit(last_report)
	return last_report


func _on_fady_broken(_fady: FadyDefinition, _action: PlayerAction, deliberate: bool) -> void:
	if deliberate:
		_broken_deliberately += 1
	else:
		_broken_by_ignorance += 1
	var cost := ChapterRules.breath_cost(deliberate)
	if cost == 0 or breath == 0:
		_save()
		return
	breath = maxi(breath - cost, 0)
	_save()
	# À zéro, la carte fait s'évanouir le héros.
	EventBus.breath_lost.emit(breath)


func _save() -> void:
	if _chapter_key.is_empty():
		return
	_saved = {
		"key": _chapter_key,
		"breath": breath,
		"day": day,
		"night": is_night,
		"judged_on_day": _judged_on_day,
		"tody_at_start": _tody_at_start,
		"broken_by_ignorance": _broken_by_ignorance,
		"broken_deliberately": _broken_deliberately,
		"overcome": overcome.duplicate(),
	}
	SaveManager.set_section(SAVE_SECTION, _saved)


func _restore(data: Dictionary) -> void:
	var errors: Array[String] = []
	var reader := DataReader.new(data, SAVE_SECTION, errors)
	reader.get_string("key")
	# Quitté pendant l'évanouissement (souffle à zéro) : il se réveille soigné.
	breath = clampi(reader.get_int("breath"), 0, ChapterRules.MAX_BREATH)
	if breath == 0:
		breath = ChapterRules.MAX_BREATH
	day = maxi(reader.get_int("day"), 1)
	is_night = reader.get_bool("night")
	_judged_on_day = maxi(reader.get_int("judged_on_day"), 0)
	_tody_at_start = maxi(reader.get_int("tody_at_start"), 0)
	_broken_by_ignorance = maxi(reader.get_int("broken_by_ignorance"), 0)
	_broken_deliberately = maxi(reader.get_int("broken_deliberately"), 0)
	# Absent des sauvegardes d'avant l'étape 6.
	overcome = reader.get_string_name_list("overcome", false)
	reader.reject_unknown_keys()
	DataReader.report(errors, "sauvegarde")


func _load() -> void:
	_saved = SaveManager.get_section(SAVE_SECTION)


func _report(judgement: Judgement, penalty: int, report_day: int) -> JudgementReport:
	var report := JudgementReport.new()
	report.ending = judgement.ending
	report.judgement = judgement
	report.day = report_day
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
