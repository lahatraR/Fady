class_name HitStop
extends RefCounted
## L'arrêt sur image : au moment d'un choc, le jeu se fige une fraction de seconde
## (CombatRules.HIT_STOP...). C'est ce qui donne du poids aux coups.
##
## Tout le monde ralentit en même temps (Engine.time_scale), puis la vitesse revient. Le
## minuteur compte en temps réel (il ignore le ralenti, sinon il durerait vingt fois plus
## longtemps) et tourne même en pause. Deux chocs rapprochés : le plus long l'emporte.

## L'instant (en millisecondes depuis le lancement) où l'arrêt en cours se termine.
static var _until_msec := 0
## La vitesse à retrouver à la fin (le jeu peut tourner plus vite, par exemple en test).
static var _restore_scale := 1.0


## Fige le jeu pendant duration secondes (en temps réel).
static func freeze(tree: SceneTree, duration: float) -> void:
	if duration <= 0.0 or tree == null:
		return
	var now := Time.get_ticks_msec()
	var end := now + int(duration * 1000.0)
	if not is_frozen():
		_restore_scale = Engine.time_scale
	elif end <= _until_msec:
		return
	_until_msec = end
	Engine.time_scale = _restore_scale * CombatRules.HIT_STOP_SCALE
	# process_always : même en pause ; ignore_time_scale : en temps réel.
	tree.create_timer(duration, true, false, true).timeout.connect(_release.bind(end))


## Vrai pendant un arrêt sur image.
static func is_frozen() -> bool:
	return Time.get_ticks_msec() < _until_msec


## La fin d'un arrêt : seulement si un arrêt plus long n'a pas pris sa place.
static func _release(end: int) -> void:
	if end != _until_msec:
		return
	_until_msec = 0
	Engine.time_scale = _restore_scale
