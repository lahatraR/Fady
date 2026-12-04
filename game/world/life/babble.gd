class_name Babble
extends AudioStreamPlayer2D
## Le murmure d'un habitant qui parle : une petite syllabe chantée par groupe de lettres de
## sa réplique, plutôt qu'une vraie voix enregistrée. On entend le ton (une question monte),
## pas les mots : on lit la bulle.
##
## Les syllabes ne chantent que des Fa et des Si bémol : ces deux notes existent dans toutes
## les humeurs de la musique (voir Music), la voix ne sonne donc jamais faux par-dessus.
## Les sons sont créés par tools/music/generate_music.py (--only life).

## Trois voyelles chantées sur un Fa (« a », « é », « o ») : l'une au hasard à chaque syllabe.
const SYLLABLES: Array[AudioStream] = [
	preload("res://audio/generated/voice_a.ogg"),
	preload("res://audio/generated/voice_e.ogg"),
	preload("res://audio/generated/voice_o.ogg"),
]
## Les hauteurs possibles, par rapport à la note des fichiers (Fa) : Si bémol grave, Fa,
## Si bémol, Fa aigu, Si bémol aigu. (Monter d'une octave = doubler ; une quarte = × 1,3348.)
const NOTES: Array[float] = [0.7492, 1.0, 1.3348, 2.0, 2.6697]
## Une syllabe pour ce nombre de lettres, entre un minimum et un maximum par réplique.
const LETTERS_PER_SYLLABLE := 4
const SYLLABLE_COUNT := Vector2i(2, 10)
## L'écart entre deux syllabes, en secondes.
const SYLLABLE_INTERVAL := 0.085
const VOLUME_DB := -12.0

## Les notes de cette voix (positions dans NOTES), de la plus grave à la plus aiguë : un
## ancien parle grave, un jeune plus aigu.
@export var notes := Vector2i(1, 2)

## La hauteur de la dernière syllabe chantée (pour les tests).
var last_pitch := 0.0

var _rng := RandomNumberGenerator.new()
var _tween: Tween


func _ready() -> void:
	assert(notes.x >= 0 and notes.y < NOTES.size() and notes.x <= notes.y, "Notes de voix hors de Babble.NOTES")
	var syllables := AudioStreamRandomizer.new()
	for index: int in SYLLABLES.size():
		syllables.add_stream(index, SYLLABLES[index])
	# La hauteur, c'est nous qui la choisissons (pitch_scale) : pas de variation en plus.
	syllables.random_pitch = 1.0
	syllables.random_volume_offset_db = 2.0
	stream = syllables
	bus = &"Voice"
	volume_db = VOLUME_DB
	_rng.randomize()


## Murmure une réplique : autant de syllabes que de groupes de lettres.
func speak(text: String) -> void:
	if _tween != null:
		_tween.kill()
	var count := clampi(floori(text.length() / float(LETTERS_PER_SYLLABLE)), SYLLABLE_COUNT.x, SYLLABLE_COUNT.y)
	var asks := text.strip_edges().ends_with("?")
	_tween = create_tween()
	for index: int in count:
		# Une question finit sur la note la plus haute de la voix, comme quand on interroge.
		var note := notes.y if asks and index == count - 1 else _rng.randi_range(notes.x, notes.y)
		_tween.tween_callback(_sing.bind(NOTES[note]))
		_tween.tween_interval(SYLLABLE_INTERVAL)


## Vrai tant que des syllabes restent à chanter.
func is_babbling() -> bool:
	return _tween != null and _tween.is_running()


func _sing(pitch: float) -> void:
	pitch_scale = pitch
	last_pitch = pitch
	play()
