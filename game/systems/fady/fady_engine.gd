extends Node
## Le moteur de fady (autoload « FadyEngine »).
##
## Son rôle, en trois temps :
##   1. au lancement du jeu, charger le catalogue de fady ;
##   2. au début d'un chapitre, tirer en secret les fady actifs de la région ;
##   3. pendant le chapitre, comparer chaque acte du joueur aux fady actifs.
##
## Il ne connaît pas le gameplay : il ne voit passer que des PlayerAction sur l'EventBus.
## Et le gameplay ne le connaît pas non plus : il se contente d'émettre des actes.

const CATALOG_PATH := "res://data/fady_catalog.json"
## Nombre de fady tirés par chapitre (GDD, section 5).
const MIN_ACTIVE_FADY := 3
const MAX_ACTIVE_FADY := 5

var catalog: FadyCatalog
## Les fady du chapitre en cours. Secrets : le jeu ne les affiche jamais tels quels.
var active_fady: Array[FadyDefinition] = []


func _ready() -> void:
	catalog = FadyCatalog.load_from_file(CATALOG_PATH)
	EventBus.player_acted.connect(_on_player_acted)


## Tire les fady actifs d'un chapitre qui commence.
## rng : le générateur du chapitre, créé à partir de sa graine (seed). Même graine,
## mêmes fady : on peut rejouer un chapitre ou partager sa graine avec d'autres joueurs.
func start_chapter(region: StringName, rng: RandomNumberGenerator) -> void:
	var count := rng.randi_range(MIN_ACTIVE_FADY, MAX_ACTIVE_FADY)
	active_fady = catalog.draw(region, count, rng)


## Plus de chapitre en cours (le prologue, par exemple) : aucun fady n'est actif.
func end_chapter() -> void:
	active_fady.clear()


func _on_player_acted(action: PlayerAction) -> void:
	for fady: FadyDefinition in active_fady:
		if fady.trigger.matches(action):
			# On note ce que le joueur savait AVANT d'émettre : une fois le signal parti, le
			# Notebook confirme ce fady, et on ne pourrait plus faire la différence.
			var deliberate: bool = Notebook.is_confirmed(fady.id)
			EventBus.fady_broken.emit(fady, action, deliberate)
