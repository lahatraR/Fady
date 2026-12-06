class_name Projectile
extends Node2D
## Ce que lancent les adversaires (lot 8b, foes/projectiles/) : la brume froide de l'angatra,
## les graines du kalanoro, la pierre de la fronde, la vague du lalomena, le nuage qui gratte
## et l'onde du piétinement du songomby.
##
## Il file tout droit, porté par sa zone de coup (une Hitbox du camp sauvage), et s'arrête au
## premier corps touché, ou au bout de sa course. La garde du héros l'arrête, sauf s'il est
## imparable (la vague, l'onde) : ceux-là, il faut les esquiver.
##
## Son nœud reste au niveau du sol, pour passer devant ou derrière les autres au bon moment
## (le monde est trié en Y) ; son dessin vole à la hauteur du corps (height).
##
##     Projectile.launch(get_parent(), global_position, &"stone", direction * 300.0)

## Il a touché quelqu'un (lire hit.blocked, hit.parried : celui qui l'a lancé s'en sert).
signal landed(hit: Hit)

const SHEET := "res://foes/projectiles/projectiles.json"
const IMAGE := "res://foes/projectiles/%s.png"
## La fin de course : il s'efface pendant ce temps.
const FADE_TIME := 0.15

## Les images déjà découpées, par sorte.
static var _frames_cache: Dictionary[StringName, SpriteFrames] = {}
static var _sheet: Dictionary = {}

## Sa sorte : &"cold_mist", &"seed", &"stone", &"river_wave", &"lay_cloud", &"stomp_ring".
var kind := &""
## Sa vitesse, en pixels du monde par seconde (nulle : il reste sur place, comme l'onde).
var velocity := Vector2.ZERO
## Sa durée de vie, en secondes.
var lifetime := 1.0
## Sa taille à la fin de sa course, par rapport au départ (l'onde s'élargit).
var grow := 1.0

var _age := 0.0
var _ending := false
var _sprite := AnimatedSprite2D.new()
var _hitbox := Hitbox.new()


## Lance un projectile depuis at (les pieds du tireur, dans le monde), à cette vitesse. Il
## fait damage, pousse de knockback, vole à height pixels au-dessus du sol. Le parent peut être
## décalé (un lieu de combat posé à l'écart) : at reste une position du monde.
static func launch(parent: Node, at: Vector2, new_kind: StringName, new_velocity: Vector2,
		damage: int = 1, knockback: float = 160.0, height: float = 24.0) -> Projectile:
	var projectile := Projectile.new()
	projectile.kind = new_kind
	projectile.velocity = new_velocity
	projectile._build(height)
	parent.add_child(projectile)
	projectile.global_position = at
	projectile._hitbox.activate(damage, knockback, new_kind)
	return projectile


## Rend le projectile imparable : la garde ne l'arrête pas (une vague, une onde au sol).
func unblockable() -> Projectile:
	_hitbox.unblockable = true
	return self


## Change sa durée de vie et sa taille finale.
func lasting(seconds: float, final_scale: float = 1.0) -> Projectile:
	lifetime = seconds
	grow = final_scale
	return self


func _build(height: float) -> void:
	var data := _data_of(kind)
	_sprite.sprite_frames = _frames_of(kind)
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.scale = Vector2.ONE * Figure.DISPLAY_SCALE
	_sprite.position.y = -height
	_sprite.flip_h = velocity.x < 0.0
	_sprite.play(&"fly")
	add_child(_sprite)
	_hitbox.team = CombatRules.Team.WILD
	var shape := CollisionShape2D.new()
	shape.name = "Shape"
	var rect := RectangleShape2D.new()
	var box: Array = data.get("hitbox", [-4, -4, 8, 8])
	var scale_factor := float(Figure.DISPLAY_SCALE)
	rect.size = Vector2(float(box[2]), float(box[3])) * scale_factor
	shape.shape = rect
	_hitbox.add_child(shape)
	_hitbox.position = Vector2(float(box[0]) + float(box[2]) / 2.0, float(box[1]) + float(box[3]) / 2.0) * scale_factor
	if _sprite.flip_h:
		_hitbox.position.x = -_hitbox.position.x
	_hitbox.position.y -= height
	_hitbox.landed.connect(_on_landed)
	add_child(_hitbox)


func _physics_process(delta: float) -> void:
	_age += delta
	position += velocity * delta
	if grow != 1.0:
		scale = Vector2.ONE * lerpf(1.0, grow, clampf(_age / lifetime, 0.0, 1.0))
	if _age >= lifetime and not _ending:
		_end()


func _on_landed(_hurtbox: Hurtbox, hit: Hit) -> void:
	landed.emit(hit)
	# Ce qui flotte (le nuage, l'onde) continue sa course ; le reste s'arrête au premier corps.
	if kind != &"lay_cloud" and kind != &"stomp_ring":
		_end()


## Fin de course : il ne frappe plus et s'efface.
func _end() -> void:
	_ending = true
	_hitbox.deactivate()
	velocity = Vector2.ZERO
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, FADE_TIME)
	tween.tween_callback(queue_free)


static func _data_of(projectile_kind: StringName) -> Dictionary:
	if _sheet.is_empty():
		var errors: Array[String] = []
		var reader := DataReader.from_json_file(SHEET, errors)
		DataReader.report(errors, SHEET)
		_sheet = {} if reader == null else reader.raw()
	return _sheet.get(String(projectile_kind), {})


## Découpe la bande d'images (une ligne, une image par case) en une animation « fly ».
static func _frames_of(projectile_kind: StringName) -> SpriteFrames:
	if not _frames_cache.has(projectile_kind):
		var data := _data_of(projectile_kind)
		var size: Array = data.get("size", [8, 8])
		var cell := Vector2(float(size[0]), float(size[1]))
		var anchor: Array = data.get("anchor", [cell.x / 2.0, cell.y / 2.0])
		var frames := SpriteFrames.new()
		frames.rename_animation(&"default", &"fly")
		frames.set_animation_speed(&"fly", float(data.get("fps", 10)))
		frames.set_animation_loop(&"fly", true)
		var strip := load(IMAGE % projectile_kind) as Texture2D
		for column: int in int(data.get("frames", 1)):
			var image := AtlasTexture.new()
			image.atlas = strip
			image.region = Rect2(Vector2(column * cell.x, 0.0), cell)
			frames.add_frame(&"fly", image)
		_frames_cache[projectile_kind] = frames
		# L'ancre du dessin sur l'origine : centered le fait pour une ancre au milieu.
		if not is_equal_approx(float(anchor[0]), cell.x / 2.0) or not is_equal_approx(float(anchor[1]), cell.y / 2.0):
			push_warning("Projectile %s : ancre décentrée, dessinée au centre" % projectile_kind)
	return _frames_cache[projectile_kind]
