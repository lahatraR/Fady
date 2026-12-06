class_name Spirit
extends Foe
## Un esprit égaré (l'angatra, les lolo) : on ne le frappe pas, on l'apaise (conception RPG,
## section 4). Le bâton le traverse sans rien lui faire. Parer ses coups le calme : son
## agitation baisse ; à zéro, il s'apaise (chacun à sa façon, voir soothe()).
##
## Les esprits ne sont jamais liés aux tombeaux ni à la famille : ce sont des âmes perdues
## qu'on aide à trouver le repos (lot 8b, points culturels).
##
## Ils flottent : rien ne les arrête (pas de collision avec les décors).

## Le bâton vient de le traverser (la carte rappelle, une fois, qu'on ne frappe pas un esprit).
signal passed_through
## Son agitation est tombée à zéro.
signal soothed
## Il a trouvé le repos et s'en va.
signal appeased

## Son agitation : chaque coup arrêté par la garde la fait baisser.
var unrest := 1

var _appeased := false


func _ready() -> void:
	super()
	_body.ethereal = true
	_body.passed_through.connect(_on_passed_through)


func is_present() -> bool:
	return not _appeased


## Vrai quand son agitation est retombée.
func is_soothed() -> bool:
	return unrest <= 0


## Un de ses coups a touché le héros : arrêté par la garde, il le calme (plus encore, paré au
## bon moment).
func _calm_by(hit: Hit) -> void:
	if not hit.blocked or not is_present() or is_soothed():
		return
	unrest = maxi(unrest - (CombatRules.SPIRIT_PARRY_CALM if hit.parried else CombatRules.SPIRIT_GUARD_CALM), 0)
	_figure.flash(Palette.CREAM, 0.25)
	if is_soothed():
		soothed.emit()
		_on_soothed()


## Calmé : chacun y répond à sa façon (l'angatra attend une offrande, une lolo s'envole).
func _on_soothed() -> void:
	pass


func _on_passed_through(_hit: Hit) -> void:
	_figure.flash(Palette.ASH_GREY, 0.1)
	Sfx.play(&"swing")
	passed_through.emit()


## Il trouve le repos : il joue sa fin (brume légère, papillons de nuit), puis s'efface.
func _appease() -> void:
	if _appeased:
		return
	_appeased = true
	velocity = Vector2.ZERO
	_body.invincible = true
	_play(&"appeased", Vector2.ZERO)
	# La brume qui se dissipe et les papillons qui s'envolent (lot 8a), sur sa propre fin.
	Effect.spawn(get_parent(), global_position, &"appease")
	Sfx.play(&"breath_restored")
	appeased.emit()
	ended.emit(&"appeased")
	EventBus.foe_overcome.emit(StringName(model), &"appeased")
	var tween := create_tween()
	tween.tween_interval(_duration_of(&"appeased"))
	tween.tween_property(self, "modulate:a", 0.0, 0.5)
	tween.tween_callback(queue_free)
