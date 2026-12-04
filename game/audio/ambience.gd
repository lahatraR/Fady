class_name Ambience
extends Node
## Les sons du monde autour du héros : le vent dans les feuilles et les oiseaux le jour, les
## grillons et les grenouilles la nuit, et la rivière, qu'on entend de plus en plus fort en
## s'en approchant, et du bon côté (à gauche ou à droite).
##
## Tout passe par le bus « Ambience » : son volume se réglera à part de la musique et des
## bruitages. Les sons sont créés par tools/music/generate_music.py (--only ambience).

const BUS := &"Ambience"
const DAY := preload("res://audio/ambience/day.ogg")
const NIGHT := preload("res://audio/ambience/night.ogg")
const RIVER := preload("res://audio/ambience/river.ogg")
const BIRDS: Array[AudioStream] = [
	preload("res://audio/generated/bird_1.ogg"),
	preload("res://audio/generated/bird_2.ogg"),
	preload("res://audio/generated/bird_3.ogg"),
	preload("res://audio/generated/bird_4.ogg"),
]
## Volumes (dB) : l'ambiance reste sous la musique, qu'elle ne doit jamais couvrir.
const BED_DB := -8.0
const RIVER_DB := -4.0
const BIRD_DB := -14.0
## Un son à ce volume est inaudible : c'est le « silence » des fondus.
const SILENT_DB := -60.0
## Durée du passage des sons du jour à ceux de la nuit, en secondes.
const FADE := 4.0
## Écart (min, max) entre deux chants d'oiseaux, en secondes.
const BIRD_INTERVAL := Vector2(3.0, 9.0)
## Distance (min, max) d'un oiseau autour du héros, en pixels : il chante tout près, ou plus loin.
const BIRD_DISTANCE := Vector2(220.0, 420.0)
## Au-delà de cette distance (pixels), on n'entend plus la rivière.
const RIVER_REACH := 650.0

## L'horloge du monde, pour le jour et la nuit. Se branche dans l'Inspecteur.
@export var clock: WorldClock
## Le héros : les oiseaux chantent autour de lui.
@export var listener: Node2D
## La rivière : on l'entend depuis son point le plus proche du héros.
@export var river: Node2D

var _day: AudioStreamPlayer
var _night: AudioStreamPlayer
var _river: AudioStreamPlayer2D
var _bird: AudioStreamPlayer2D
var _bird_left := 0.0
var _rng := RandomNumberGenerator.new()
var _fade_tween: Tween


func _ready() -> void:
	_rng.randomize()
	_day = _make_bed(DAY)
	_night = _make_bed(NIGHT)
	# (Une constante ne se modifie pas, même une de ses propriétés : on passe par une variable.)
	var river_stream: AudioStreamOggVorbis = RIVER
	river_stream.loop = true
	_river = _make_spot(river_stream, RIVER_DB, RIVER_REACH)
	_river.play()
	# Un des chants au hasard à chaque fois, un peu plus aigu ou plus grave : on ne reconnaît
	# pas le même oiseau qui se répète.
	var birds := AudioStreamRandomizer.new()
	for index: int in BIRDS.size():
		birds.add_stream(index, BIRDS[index])
	birds.random_pitch = 1.12
	_bird = _make_spot(birds, BIRD_DB, BIRD_DISTANCE.y * 2.0)
	_bird_left = _rng.randf_range(BIRD_INTERVAL.x, BIRD_INTERVAL.y)
	clock.phase_changed.connect(_on_phase_changed)
	_show_phase(clock.is_night, true)
	_follow_river()


func _process(delta: float) -> void:
	_follow_river()
	if clock.is_night:
		return
	_bird_left -= delta
	if _bird_left <= 0.0:
		_bird_left = _rng.randf_range(BIRD_INTERVAL.x, BIRD_INTERVAL.y)
		_sing()


## Un oiseau chante quelque part autour du héros : on l'entend à gauche ou à droite, plus
## ou moins loin.
func _sing() -> void:
	var offset := Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(BIRD_DISTANCE.x, BIRD_DISTANCE.y)
	_bird.global_position = listener.global_position + offset
	_bird.play()


## La rivière coule du nord au sud : le son vient du point de la rivière à la hauteur du héros.
func _follow_river() -> void:
	_river.global_position = Vector2(river.global_position.x, listener.global_position.y)


func _on_phase_changed(is_night: bool) -> void:
	_show_phase(is_night, false)


## Les sons du jour et ceux de la nuit jouent tout le temps : on fait glisser leurs volumes.
func _show_phase(is_night: bool, instant: bool) -> void:
	var day_db := SILENT_DB if is_night else BED_DB
	var night_db := BED_DB if is_night else SILENT_DB
	if _fade_tween != null:
		_fade_tween.kill()
	if instant:
		_day.volume_db = day_db
		_night.volume_db = night_db
		return
	_fade_tween = create_tween().set_parallel()
	_fade_tween.tween_property(_day, "volume_db", day_db, FADE)
	_fade_tween.tween_property(_night, "volume_db", night_db, FADE)


## Un fond sonore qui boucle, partout pareil (le vent, les grillons).
func _make_bed(stream: AudioStreamOggVorbis) -> AudioStreamPlayer:
	stream.loop = true
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.bus = BUS
	player.volume_db = SILENT_DB
	add_child(player)
	player.play()
	return player


## Un son placé dans le monde : plus fort quand on s'en approche, à gauche ou à droite selon
## sa place à l'écran.
func _make_spot(stream: AudioStream, volume_db: float, reach: float) -> AudioStreamPlayer2D:
	var player := AudioStreamPlayer2D.new()
	player.stream = stream
	player.bus = BUS
	player.volume_db = volume_db
	player.max_distance = reach
	add_child(player)
	return player
