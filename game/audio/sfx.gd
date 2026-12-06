extends Node
## Les bruitages du jeu (autoload « Sfx »).
##
## Chaque son a un NOM (&"fady_broken", &"footstep"...). Le reste du jeu dit « joue le son du
## fady brisé » sans savoir quel fichier se cache derrière : pour remplacer un bruitage (par
## exemple par les créations de musiciens malgaches), on ne change que la table SOUNDS.
##
## Les sons des FAITS du jeu (fady brisé, indice relevé, sikidy consulté) arrivent tout seuls
## par l'EventBus : le son est un écouteur de plus, comme le carnet ou la télémétrie.
## Les sons liés à un geste précis (un pas, un écran qui s'ouvre) sont demandés par le code
## concerné, avec play().
##
## Sources et licences : docs/CREDITS.md. Les sons de generated/ sont créés par
## tools/music/generate_music.py, accordés avec la musique (voir l'autoload Music).

const FOLDER := "res://audio/"
## Le bus de mixage des bruitages (onglet Audio en bas de l'éditeur Godot).
const BUS := &"Sfx"

## La table des sons. Plusieurs fichiers = l'un d'eux au hasard à chaque fois, pour éviter
## la répétition mécanique. volume_db : 0 = volume du fichier, -6 = environ moitié moins fort.
## pitch : variation de hauteur au hasard (1.1 = jusqu'à 10 % plus aigu ou plus grave).
const SOUNDS := {
	&"footstep": {"files": ["kenney/footstep_grass_000", "kenney/footstep_grass_001", "kenney/footstep_grass_002", "kenney/footstep_grass_003", "kenney/footstep_grass_004"], "volume_db": -14.0, "pitch": 1.15},
	# Pieds nus, le pas est plus feutré.
	&"footstep_bare": {"files": ["kenney/footstep_grass_000", "kenney/footstep_grass_001", "kenney/footstep_grass_002", "kenney/footstep_grass_003", "kenney/footstep_grass_004"], "volume_db": -19.0, "pitch": 1.2},
	&"splash": {"files": ["generated/splash_1", "generated/splash_2", "generated/splash_3"], "volume_db": -10.0, "pitch": 1.1},
	&"fady_broken": {"files": ["generated/fady_gong"], "volume_db": -10.0, "pitch": 1.0},
	&"world_changes": {"files": ["generated/world_swell"], "volume_db": -6.0, "pitch": 1.0},
	&"clue_found": {"files": ["generated/clue_chime"], "volume_db": -12.0, "pitch": 1.0},
	&"seeds": {"files": ["kenney/handleCoins", "kenney/handleCoins2"], "volume_db": -6.0, "pitch": 1.1},
	&"book_open": {"files": ["kenney/bookOpen"], "volume_db": -6.0, "pitch": 1.0},
	&"book_close": {"files": ["kenney/bookClose"], "volume_db": -6.0, "pitch": 1.0},
	&"note_written": {"files": ["kenney/scratch_001"], "volume_db": -8.0, "pitch": 1.1},
	&"ui_open": {"files": ["kenney/open_001"], "volume_db": -10.0, "pitch": 1.0},
	&"ui_close": {"files": ["kenney/close_001"], "volume_db": -10.0, "pitch": 1.0},
	&"ui_click": {"files": ["kenney/click_002"], "volume_db": -12.0, "pitch": 1.05},
	&"item_take": {"files": ["kenney/handleSmallLeather"], "volume_db": -6.0, "pitch": 1.05},
	&"item_drop": {"files": ["kenney/dropLeather"], "volume_db": -6.0, "pitch": 1.05},
	&"cloth": {"files": ["kenney/cloth1"], "volume_db": -8.0, "pitch": 1.1},
	# Les sifflements restent à leur hauteur (pitch 1.0) : ils sont accordés avec la musique.
	&"whistle": {"files": ["generated/whistle_1", "generated/whistle_2", "generated/whistle_3"], "volume_db": -14.0, "pitch": 1.0},
	&"offering": {"files": ["generated/clue_chime"], "volume_db": -8.0, "pitch": 1.0},
	&"breath_restored": {"files": ["generated/clue_chime"], "volume_db": -10.0, "pitch": 1.0},
	&"judgement_won": {"files": ["generated/clue_chime"], "volume_db": -6.0, "pitch": 1.0},
	&"judgement_lost": {"files": ["generated/world_swell"], "volume_db": -4.0, "pitch": 1.0},
	# Les quêtes (sons provisoires) : le carillon, doux quand une quête commence, plein quand
	# elle est accomplie.
	&"quest_started": {"files": ["generated/clue_chime"], "volume_db": -14.0, "pitch": 1.0},
	&"quest_completed": {"files": ["generated/clue_chime"], "volume_db": -5.0, "pitch": 1.0},
	# Le combat (sons provisoires, synthétisés par tools/music/generate_music.py --only combat).
	&"swing": {"files": ["generated/swing_1", "generated/swing_2", "generated/swing_3"], "volume_db": -10.0, "pitch": 1.08},
	&"hit": {"files": ["generated/hit_1", "generated/hit_2", "generated/hit_3"], "volume_db": -5.0, "pitch": 1.06},
	&"hurt": {"files": ["generated/hurt"], "volume_db": -3.0, "pitch": 1.05},
	&"dodge": {"files": ["generated/dodge"], "volume_db": -9.0, "pitch": 1.1},
	&"guard": {"files": ["generated/guard"], "volume_db": -6.0, "pitch": 1.05},
	&"parry": {"files": ["generated/parry"], "volume_db": -5.0, "pitch": 1.0},
	&"boar_grunt": {"files": ["generated/boar_grunt_1", "generated/boar_grunt_2"], "volume_db": -7.0, "pitch": 1.08},
	&"boar_snort": {"files": ["generated/boar_snort"], "volume_db": -6.0, "pitch": 1.08},
	&"boar_hurt": {"files": ["generated/boar_hurt"], "volume_db": -8.0, "pitch": 1.12},
	&"boar_squeal": {"files": ["generated/boar_squeal"], "volume_db": -7.0, "pitch": 1.05},
}
## Nombre de sons qui peuvent se jouer en même temps (un pas pendant un clic, par exemple).
const VOICES := 8

## Le dernier son joué : utile pour les tests et le débogage.
var last_played: StringName

var _streams: Dictionary[StringName, AudioStream] = {}
var _volumes: Dictionary[StringName, float] = {}
var _players: Array[AudioStreamPlayer] = []
var _next_player := 0


func _ready() -> void:
	# Les bruitages jouent aussi quand le jeu est en pause (l'aide met le monde en pause) :
	# sinon, le clic d'un bouton resterait suspendu et partirait à la reprise.
	process_mode = Node.PROCESS_MODE_ALWAYS
	for sound: StringName in SOUNDS:
		_streams[sound] = _build_stream(SOUNDS[sound])
		_volumes[sound] = SOUNDS[sound]["volume_db"]
	# Un petit groupe de lecteurs utilisés à tour de rôle : un nouveau son ne coupe pas
	# celui qui joue déjà (sauf si les 8 sont occupés).
	for i: int in VOICES:
		var player := AudioStreamPlayer.new()
		player.bus = BUS
		add_child(player)
		_players.append(player)
	EventBus.fady_broken.connect(_on_fady_broken)
	EventBus.clue_found.connect(_on_clue_found)
	EventBus.sikidy_consulted.connect(_on_sikidy_consulted)
	EventBus.judgement_given.connect(_on_judgement_given)
	EventBus.quest_started.connect(play.bind(&"quest_started").unbind(1))
	EventBus.quest_completed.connect(play.bind(&"quest_completed").unbind(1))
	# Chaque bouton du jeu, présent ou futur, fait un petit clic quand on l'appuie.
	get_tree().node_added.connect(_on_node_added)


## Joue un son par son nom.
func play(sound: StringName) -> void:
	assert(_streams.has(sound), "Son inconnu : « %s » (voir la table SOUNDS de sfx.gd)" % sound)
	var player := _players[_next_player]
	_next_player = (_next_player + 1) % VOICES
	player.stream = _streams[sound]
	player.volume_db = _volumes[sound]
	player.play()
	last_played = sound


## Un AudioStreamRandomizer choisit l'un des fichiers au hasard à chaque lecture, en évitant
## de rejouer deux fois de suite le même, et fait légèrement varier la hauteur.
func _build_stream(definition: Dictionary) -> AudioStream:
	var randomizer := AudioStreamRandomizer.new()
	var files: Array = definition["files"]
	for index: int in files.size():
		randomizer.add_stream(index, load(FOLDER + String(files[index]) + ".ogg"))
	randomizer.random_pitch = definition["pitch"]
	return randomizer


func _on_fady_broken(_fady: FadyDefinition, _action: PlayerAction, _deliberate: bool) -> void:
	play(&"fady_broken")


func _on_clue_found(_text: String) -> void:
	play(&"clue_found")


func _on_sikidy_consulted(_reading: SikidyReading) -> void:
	play(&"seeds")


## Le carillon quand les razana sont apaisés ; une montée sourde quand des fady restent dans
## l'ombre.
func _on_judgement_given(report: JudgementReport) -> void:
	play(&"judgement_won" if report.ending == ChapterRules.Ending.ALL_NAMED else &"judgement_lost")


func _on_node_added(node: Node) -> void:
	var button := node as Button
	# Un bouton retiré puis remis dans l'arbre repasse ici : on ne le branche qu'une fois.
	if button != null and not button.pressed.is_connected(_on_button_pressed):
		button.pressed.connect(_on_button_pressed)


func _on_button_pressed() -> void:
	play(&"ui_click")
