extends Node
## La musique du monde (autoload « Music »).
##
## Deux morceaux, le jour et la nuit, composés par tools/music/generate_music.py. Chacun
## existe en 3 HUMEURS (paix, malaise, colère) de même durée et de même grille d'accords.
## Godot joue les 3 ensemble, calées à l'échantillon près (AudioStreamSynchronized), et on
## ne change jamais de fichier : on change le VOLUME de chaque humeur, en fondu. C'est la
## musique adaptative du GDD (section 13) : la même mélodie se déforme quand le tody monte.
##
## Ordres reçus (appels directs) : play_world() au début de la partie, set_night() quand
## l'horloge tourne, show_tier() quand le palier de tody change.
## Fait écouté (EventBus) : un fady brisé fait « retenir son souffle » à la musique.
##
## Note : si on quitte le jeu pendant que la musique joue, la Sortie affiche « 6 resources
## still in use at exit ». C'est Godot 4.7 (n'importe quel AudioStreamPlayer qui joue au
## moment de quitter fait de même) et c'est sans conséquence : rien à corriger ici.

const FOLDER := "res://audio/music/"
const SONGS: Array[StringName] = [&"day", &"night"]
## L'ordre des humeurs est celui des composantes des Vector3 de MOOD_BY_TIER (x, y, z).
const MOODS: Array[StringName] = [&"peace", &"unease", &"anger"]
## Le bus de mixage de la musique (voir l'onglet Audio en bas de l'éditeur Godot). Son volume
## règle la musique par rapport aux bruitages ; son filtre passe-bas sert au souffle retenu.
const BUS := &"Music"

## Pour chaque palier de tody (TodyRules.Tier, dans l'ordre) : le volume de chaque humeur,
## de 0 à 1 (paix, malaise, colère). Les Murmures mêlent encore un peu de paix.
const MOOD_BY_TIER: Array[Vector3] = [
	Vector3(1.0, 0.0, 0.0), # En paix
	Vector3(0.4, 0.6, 0.0), # Murmures
	Vector3(0.0, 1.0, 0.0), # Regard des ancêtres
	Vector3(0.0, 0.0, 1.0), # Colère
	Vector3(0.0, 0.0, 1.0), # Maudit
]
## Pour chaque palier : la vitesse de lecture. En dessous de 1, la musique joue plus lentement
## et plus grave : elle « traîne », comme un disque qui ralentit.
const PITCH_BY_TIER: Array[float] = [1.0, 1.0, 0.97, 1.0, 0.94]

## Durées des fondus, en secondes.
const FADE_IN := 2.0
const PHASE_FADE := 5.0
const MOOD_FADE := 4.0
## Le souffle retenu après un fady brisé : la musique s'étouffe d'un coup, puis revient.
const BREATH_IN := 0.12
const BREATH_OUT := 3.5
const BREATH_DUCK_DB := -8.0
const BREATH_CUTOFF_HZ := 450.0
const OPEN_CUTOFF_HZ := 20000.0
## Un volume de 0 donnerait -infini décibels : on s'arrête à 0,0001 (-80 dB), inaudible.
const MIN_GAIN := 0.0001

var is_night := false
var tier := TodyRules.Tier.AT_PEACE
## Le mélange actuel des humeurs. Pendant un fondu, il est entre deux paliers.
var mood_mix := Vector3(1.0, 0.0, 0.0)
var pitch := 1.0
## 0 = la musique respire normalement, 1 = elle retient son souffle.
var breath := 0.0

var _players: Dictionary[StringName, AudioStreamPlayer] = {}
var _streams: Dictionary[StringName, AudioStreamSynchronized] = {}
var _bus_index := -1
var _bus_base_db := 0.0
var _filter: AudioEffectLowPassFilter
var _phase_tween: Tween
var _mood_tween: Tween
var _breath_tween: Tween


func _ready() -> void:
	# La musique continue quand le jeu est en pause (menus), fondus compris.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_find_bus()
	for song: StringName in SONGS:
		var stream := AudioStreamSynchronized.new()
		stream.stream_count = MOODS.size()
		for index: int in MOODS.size():
			var layer := load("%s%s_%s.ogg" % [FOLDER, song, MOODS[index]]) as AudioStreamOggVorbis
			# Les fichiers sont des boucles sans couture : on les rejoue à l'infini.
			layer.loop = true
			stream.set_sync_stream(index, layer)
		var player := AudioStreamPlayer.new()
		player.stream = stream
		player.bus = BUS
		player.volume_db = linear_to_db(MIN_GAIN)
		add_child(player)
		_players[song] = player
		_streams[song] = stream
	_apply_mood_mix(mood_mix)
	EventBus.fady_broken.connect(_on_fady_broken)


## Lance la musique du monde au début d'une partie, dans l'humeur du palier actuel.
func play_world(night: bool, world_tier: TodyRules.Tier) -> void:
	is_night = night
	show_tier(world_tier, true)
	for song: StringName in SONGS:
		_players[song].stop()
	var player := _players[_current_song()]
	player.play()
	_kill(_phase_tween)
	_phase_tween = create_tween()
	# EASE_IN + QUAD : le volume monte lentement puis plus vite. L'oreille entend en
	# décibels : une montée linéaire paraîtrait presque instantanée au début.
	_phase_tween.tween_method(_set_gain.bind(player), MIN_GAIN, 1.0, FADE_IN).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


## Le jour se lève ou la nuit tombe : fondu enchaîné vers l'autre morceau, qui reprend à son
## début (il ouvre la nouvelle phase).
func set_night(night: bool) -> void:
	if night == is_night:
		return
	is_night = night
	var incoming := _players[_current_song()]
	var outgoing := _players[_other_song()]
	incoming.play()
	_kill(_phase_tween)
	_phase_tween = create_tween()
	_phase_tween.tween_method(_crossfade.bind(incoming, outgoing, db_to_linear(outgoing.volume_db)), 0.0, 1.0, PHASE_FADE)
	_phase_tween.tween_callback(outgoing.stop)


## Le monde change de palier : la musique glisse vers l'humeur de ce palier.
## instant : sans fondu (au chargement, le monde était déjà ainsi).
func show_tier(world_tier: TodyRules.Tier, instant: bool = false) -> void:
	tier = world_tier
	var target_mix := MOOD_BY_TIER[world_tier]
	var target_pitch := PITCH_BY_TIER[world_tier]
	_kill(_mood_tween)
	if instant:
		_apply_mood_mix(target_mix)
		_apply_pitch(target_pitch)
		return
	# set_parallel : les deux fondus avancent en même temps au lieu de se suivre.
	_mood_tween = create_tween().set_parallel()
	_mood_tween.tween_method(_apply_mood_mix, mood_mix, target_mix, MOOD_FADE)
	_mood_tween.tween_method(_apply_pitch, pitch, target_pitch, MOOD_FADE)


## Le volume de chaque humeur, sur les deux morceaux (celui qui ne joue pas est prêt).
## Les humeurs jouent les mêmes notes au même instant : un fondu LINÉAIRE garde un volume
## total constant (0,4 + 0,6 = 1).
func _apply_mood_mix(mix: Vector3) -> void:
	mood_mix = mix
	for stream: AudioStreamSynchronized in _streams.values():
		for index: int in MOODS.size():
			stream.set_sync_stream_volume(index, linear_to_db(maxf(mix[index], MIN_GAIN)))


func _apply_pitch(value: float) -> void:
	pitch = value
	for player: AudioStreamPlayer in _players.values():
		player.pitch_scale = value


## Fondu entre deux morceaux DIFFÉRENTS : à « puissance constante » (sinus et cosinus), sinon
## on entendrait un creux au milieu du fondu.
func _crossfade(progress: float, incoming: AudioStreamPlayer, outgoing: AudioStreamPlayer, outgoing_start: float) -> void:
	_set_gain(sin(progress * PI / 2.0), incoming)
	_set_gain(outgoing_start * cos(progress * PI / 2.0), outgoing)


## Règle le volume d'un lecteur en « gain » (0 à 1) : l'oreille et les fondus raisonnent
## mieux ainsi qu'en décibels.
func _set_gain(gain: float, player: AudioStreamPlayer) -> void:
	player.volume_db = linear_to_db(maxf(gain, MIN_GAIN))


func _on_fady_broken(_fady: FadyDefinition, _action: PlayerAction, _deliberate: bool) -> void:
	_kill(_breath_tween)
	_breath_tween = create_tween()
	_breath_tween.tween_method(_set_breath, breath, 1.0, BREATH_IN)
	_breath_tween.tween_method(_set_breath, 1.0, 0.0, BREATH_OUT).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)


## Étouffe la musique (filtre passe-bas) et baisse son volume, de 0 (normal) à 1 (souffle
## retenu). La fréquence de coupure varie de façon exponentielle : c'est ainsi que l'oreille
## perçoit les hauteurs (chaque octave double la fréquence).
func _set_breath(amount: float) -> void:
	breath = amount
	if _bus_index < 0:
		return
	AudioServer.set_bus_volume_db(_bus_index, _bus_base_db + BREATH_DUCK_DB * amount)
	if _filter != null:
		_filter.cutoff_hz = OPEN_CUTOFF_HZ * pow(BREATH_CUTOFF_HZ / OPEN_CUTOFF_HZ, amount)


## Retrouve le bus Music et son filtre, décrits dans default_bus_layout.tres.
func _find_bus() -> void:
	_bus_index = AudioServer.get_bus_index(BUS)
	if _bus_index < 0:
		push_error("Bus audio « %s » introuvable : vérifier default_bus_layout.tres" % BUS)
		return
	_bus_base_db = AudioServer.get_bus_volume_db(_bus_index)
	for index: int in AudioServer.get_bus_effect_count(_bus_index):
		var effect := AudioServer.get_bus_effect(_bus_index, index) as AudioEffectLowPassFilter
		if effect != null:
			_filter = effect


func _current_song() -> StringName:
	return &"night" if is_night else &"day"


func _other_song() -> StringName:
	return &"day" if is_night else &"night"


func _kill(tween: Tween) -> void:
	if tween != null and tween.is_valid():
		tween.kill()
