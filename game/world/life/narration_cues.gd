class_name NarrationCues
extends Node
## Les moments où le Conteur prend la parole pendant un chapitre.
##
## - L'arrivée : le carton du chapitre, et les règles « au nombre de trois » (version courte
##   quand on réessaie le chapitre).
## - Les premières fois : premier indice, premier fady brisé, première nuit. Dites une seule
##   fois pour tout le profil (retenues dans la sauvegarde) : ce sont des leçons, pas des
##   rappels.
## - Le dernier jour : à chaque tentative, parce que c'est le moment de choisir.
##
## Le Conteur ne coupe jamais la parole : une réplique attend que le joueur ait refermé
## l'écran ouvert (menu d'actes, carnet...), puis encore un instant, pour qu'il voie d'abord
## ce qui vient d'arriver (le message, l'éclair rouge).
##
## Ne parle que si le chapitre a été lancé depuis l'écran titre (Campaign.narrated) : les
## tests et le lancement direct de la carte dans l'éditeur se jouent sans lui.

const SAVE_SECTION := "narration"
## Attente avant de parler (secondes) : à l'arrivée, le temps que le monde sorte du noir ;
## après un événement, le temps de lire le message qu'il a produit.
const ARRIVAL_DELAY := 1.6
const EVENT_DELAY := 2.2

@export var narrator: Narrator
@export var clock: WorldClock
@export var player: Player

## Les « premières fois » déjà racontées, pour tout le profil.
var _told: Dictionary[String, bool] = {}
var _queue: Array[Cue] = []


func _ready() -> void:
	if not Campaign.narrated:
		set_process(false)
		return
	var data: Dictionary = SaveManager.get_section(SAVE_SECTION)
	for key: Variant in data.get("told", []):
		_told[str(key)] = true
	EventBus.clue_found.connect(_on_clue_found)
	EventBus.fady_broken.connect(_on_fady_broken)
	clock.phase_changed.connect(_on_phase_changed)
	# En différé : les enfants sont prêts avant leur parent. La carte (le parent) lance le
	# chapitre dans son _ready(), après celui-ci : on attend qu'elle ait tiré les fady pour
	# les compter.
	_tell_arrival.call_deferred()


## Le nombre de répliques en attente (pour les tests).
func pending() -> int:
	return _queue.size()


func _process(delta: float) -> void:
	if _queue.is_empty():
		return
	var cue: Cue = _queue[0]
	cue.delay -= delta
	if cue.delay > 0.0 or narrator.is_telling() or player.frozen:
		return
	_queue.pop_front()
	narrator.tell(cue.lines, cue.title, cue.subtitle)


func _tell_arrival() -> void:
	var chapter: Dictionary = Campaign.current()
	var first_time: bool = Campaign.attempts <= 1 and not Campaign.is_completed(Campaign.chapter)
	var lines: Array[String] = GameText.TALE_CHAPTER_START if first_time else GameText.TALE_CHAPTER_RETRY
	var cue := _queue_lines(_fill(lines), ARRIVAL_DELAY)
	cue.title = chapter["title"]
	cue.subtitle = chapter["name"]


func _on_clue_found(_clue: String) -> void:
	_tell_once("first_clue", GameText.TALE_FIRST_CLUE)


func _on_fady_broken(_fady: FadyDefinition, _action: PlayerAction, deliberate: bool) -> void:
	_tell_once("first_broken", GameText.TALE_FIRST_BROKEN_DELIBERATE if deliberate else GameText.TALE_FIRST_BROKEN)


func _on_phase_changed(is_night: bool) -> void:
	if is_night:
		_tell_once("first_night", GameText.TALE_FIRST_NIGHT)
	elif clock.day == RunRules.RUN_DAYS:
		_queue_lines(GameText.TALE_LAST_DAY, EVENT_DELAY)


## Une « première fois » : racontée une seule fois pour tout le profil.
func _tell_once(key: String, lines: Array[String]) -> void:
	if _told.has(key):
		return
	_told[key] = true
	SaveManager.set_section(SAVE_SECTION, {"told": _told.keys()})
	_queue_lines(lines, EVENT_DELAY)


func _queue_lines(lines: Array[String], delay: float) -> Cue:
	var cue := Cue.new()
	cue.lines = lines
	cue.delay = delay
	_queue.append(cue)
	return cue


## Les nombres du chapitre dans le texte : {fady} fady à trouver, {breath} souffles.
func _fill(lines: Array[String]) -> Array[String]:
	var values := {"fady": FadyEngine.active_fady.size(), "breath": RunRules.STARTING_BREATH}
	var filled: Array[String] = []
	for line: String in lines:
		filled.append(line.format(values))
	return filled


## Une réplique du Conteur en attente.
class Cue:
	var lines: Array[String] = []
	var delay := 0.0
	var title := ""
	var subtitle := ""
