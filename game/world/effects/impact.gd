class_name Impact
extends Node2D
## Un éclat bref à l'endroit d'un choc : un coup qui porte, une garde qui arrête, la poussière
## d'une esquive ou d'un lambo qui gratte le sol.
##
## L'éclat est dessiné (lot 8a : hit_spark, guard_spark, dust_step, voir Effect) ; quelques
## grains de la palette, projetés autour du choc, le prolongent (plus nombreux pour un gros
## choc ou une parade parfaite).
##
##     Impact.spawn(monde, position, Impact.Kind.HIT)
## Il se crée, joue, puis disparaît tout seul.

enum Kind {
	HIT, ## Un coup de bâton qui porte.
	HEAVY, ## Le 3e coup, ou une charge qui renverse le héros.
	GUARD, ## Un coup arrêté par la garde.
	PARRY, ## Une parade parfaite.
	DUST, ## La poussière d'une esquive, d'un sabot qui gratte, d'une charge qui s'écrase.
}

## Le temps de vie de l'éclat, en secondes (les particules les plus lentes comprises).
const LIFETIME := 0.6
## L'éclat dessiné de chaque sorte de choc.
const DRAWN := {
	Kind.HIT: &"hit_spark",
	Kind.HEAVY: &"hit_spark",
	Kind.GUARD: &"guard_spark",
	Kind.PARRY: &"guard_spark",
	Kind.DUST: &"dust_step",
}

var kind := Kind.HIT
## La direction du coup : les éclats partent surtout de ce côté (zéro : dans tous les sens).
var direction := Vector2.ZERO

var _age := 0.0


## Crée un éclat dans parent (le monde), à cette position.
static func spawn(parent: Node, at: Vector2, new_kind: Kind, new_direction: Vector2 = Vector2.ZERO) -> Impact:
	var impact := Impact.new()
	impact.kind = new_kind
	impact.direction = new_direction
	parent.add_child(impact)
	impact.global_position = at
	return impact


func _ready() -> void:
	# Au-dessus des personnages : un éclat ne se cache pas derrière celui qu'il touche.
	z_index = 20
	var drawn := Effect.make(DRAWN[kind])
	# L'effet est déjà au-dessus de tout grâce à l'Impact : il garde son ordre relatif.
	add_child(drawn)
	drawn.z_index = 0
	if kind == Kind.HEAVY:
		# Un gros choc soulève aussi la poussière, au sol.
		var dust := Effect.make(&"dust_step")
		add_child(dust)
		dust.z_index = 0
		dust.position = Vector2(0.0, 10.0)
	add_child(_make_particles())


func _process(delta: float) -> void:
	_age += delta
	if _age >= LIFETIME:
		queue_free()


func _make_particles() -> CPUParticles2D:
	var particles := CPUParticles2D.new()
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.local_coords = true
	# Pas de pesanteur : les éclats filent et freinent (damping), comme projetés.
	particles.gravity = Vector2.ZERO
	particles.direction = direction if direction != Vector2.ZERO else Vector2.UP
	particles.spread = 180.0 if direction == Vector2.ZERO else 70.0
	var fade := Gradient.new()
	match kind:
		Kind.HIT:
			_tune(particles, 4, 0.25, Vector2(70.0, 150.0), 1)
			fade.set_color(0, Palette.CREAM)
			fade.set_color(1, Color(Palette.OCHRE, 0.0))
		Kind.HEAVY:
			_tune(particles, 10, 0.35, Vector2(90.0, 220.0), 1)
			fade.set_color(0, Palette.CREAM)
			fade.set_color(1, Color(Palette.RED_EARTH, 0.0))
		Kind.GUARD:
			_tune(particles, 3, 0.22, Vector2(60.0, 130.0), 1)
			fade.set_color(0, Palette.OCHRE)
			fade.set_color(1, Color(Palette.CREAM, 0.0))
		Kind.PARRY:
			_tune(particles, 12, 0.35, Vector2(110.0, 240.0), 1)
			fade.set_color(0, Palette.CREAM)
			fade.set_color(1, Color(Palette.OCHRE, 0.0))
		Kind.DUST:
			# La poussière est dessinée : seulement deux ou trois grains qui montent.
			_tune(particles, 3, 0.5, Vector2(15.0, 45.0), 1)
			particles.gravity = Vector2(0.0, -30.0)
			particles.spread = 180.0
			particles.direction = Vector2.UP
			fade.set_color(0, Color(0.79, 0.64, 0.37, 0.75))
			fade.set_color(1, Color(0.79, 0.64, 0.37, 0.0))
	particles.color_ramp = fade
	particles.emitting = true
	return particles


## Le nombre d'éclats, leur durée, leur vitesse (min, max) et leur taille en pixels du dessin.
func _tune(particles: CPUParticles2D, amount: int, lifetime: float, speed: Vector2, pixels: int) -> void:
	particles.amount = amount
	particles.lifetime = lifetime
	particles.initial_velocity_min = speed.x
	particles.initial_velocity_max = speed.y
	particles.damping_min = speed.x * 2.0
	particles.damping_max = speed.y * 2.0
	particles.scale_amount_min = PixelArt.SCALE * pixels
	particles.scale_amount_max = PixelArt.SCALE * pixels
