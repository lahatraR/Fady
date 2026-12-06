class_name Hitbox
extends Area2D
## Une zone qui frappe : le bout du bâton pendant un coup, le groin du lambo qui charge.
##
## Elle ne frappe que lorsqu'on l'active (activate), et une seule fois chaque cible par
## activation : un balayage de bâton qui traverse un lambo ne le touche qu'une fois.
##
## Elle regarde les zones qu'on peut toucher (Hurtbox) à chaque image physique, plutôt que
## d'attendre qu'une zone « entre » : un coup donné tout contre l'adversaire touche aussi.

## Le coup a porté (même s'il a été arrêté par une garde : lire hit.blocked, hit.parried).
signal landed(hurtbox: Hurtbox, hit: Hit)

## Son camp : elle ne touche que l'autre camp.
@export var team := CombatRules.Team.HERO

## Vrai si la garde n'arrête pas ses coups (une vague, une onde au sol) : il faut esquiver.
@export var unblockable := false
## Celui qui frappe (pour la direction de la poussée). Par défaut, le corps auquel elle
## appartient (voir Hit.body_of).
var source: Node2D

var _active := false
var _damage := 1
var _knockback := 0.0
var _kind := &""
## Les cibles déjà touchées pendant cette activation.
var _already_hit: Array[Hurtbox] = []


func _ready() -> void:
	collision_layer = 0
	collision_mask = CombatRules.HURTBOX_LAYER
	monitoring = true
	monitorable = false
	if source == null:
		source = Hit.body_of(self)


## Commence à frapper : chaque cible touchée d'ici deactivate() reçoit ce coup, une fois.
func activate(damage: int, knockback: float, kind: StringName) -> void:
	_active = true
	_damage = damage
	_knockback = knockback
	_kind = kind
	_already_hit.clear()


## Arrête de frapper.
func deactivate() -> void:
	_active = false


## Vrai pendant qu'elle frappe.
func is_active() -> bool:
	return _active


func _physics_process(_delta: float) -> void:
	if not _active:
		return
	for area: Area2D in get_overlapping_areas():
		var hurtbox := area as Hurtbox
		if hurtbox == null or hurtbox.team == team or _already_hit.has(hurtbox):
			continue
		_already_hit.append(hurtbox)
		var hit := _make_hit(hurtbox)
		if hurtbox.receive(hit):
			landed.emit(hurtbox, hit)
		# Le coup a pu arrêter l'attaquant (une charge parée) : on ne frappe plus personne.
		if not _active:
			return


func _make_hit(hurtbox: Hurtbox) -> Hit:
	var hit := Hit.new()
	hit.damage = _damage
	hit.knockback = _knockback
	hit.kind = _kind
	hit.unblockable = unblockable
	hit.source = source
	# De pieds à pieds : du corps qui frappe au corps touché.
	var from := source.global_position if source != null else global_position
	var target := Hit.body_of(hurtbox)
	var to := target.global_position if target != null else hurtbox.global_position
	hit.direction = (to - from).normalized()
	if hit.direction == Vector2.ZERO:
		hit.direction = Vector2.RIGHT.rotated(global_rotation)
	# L'éclat jaillit entre les deux zones, plus près de la cible.
	hit.position = global_position.lerp(hurtbox.global_position, 0.6)
	return hit
