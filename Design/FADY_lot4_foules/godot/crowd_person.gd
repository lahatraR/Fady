# FADY — un passant assemblé à partir des pièces modulaires animées (Godot 4).
# Non testé dans Godot : à vérifier à la première intégration.
# Usage : var p = CrowdPerson.new(); p.template = "adult_regular"; p.pieces = ["body/body_skin2", "bottom/bottom_wrap", ...]; add_child(p); p.play_anim("walk", "down")
class_name CrowdPerson
extends Node2D

@export var base_path := "res://modular_animated"
@export var template := "adult_regular"
@export var pieces: Array[String] = ["body/body_skin3", "bottom/bottom_pants", "shoes/shoes_sandals", "top/top_tshirt", "hair/hair_coily"]
@export var colors: Dictionary = {}   # "top/top_tshirt": [light, base, shade] (Color)

var _sprites: Array[AnimatedSprite2D] = []
var _meta: Dictionary

func _ready() -> void:
	var f := FileAccess.open("%s/%s/%s_animations.json" % [base_path, template, template], FileAccess.READ)
	_meta = JSON.parse_string(f.get_as_text())
	var shader := load("res://godot/recolor.gdshader")
	for piece in pieces:
		var tex: Texture2D = load("%s/%s/%s_%s_atlas.png" % [base_path, template, piece, template])
		var spr := AnimatedSprite2D.new()
		spr.sprite_frames = _build_frames(tex)
		spr.centered = false
		spr.offset = Vector2(-16, -29)   # ancrage aux pieds (16, 29)
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if colors.has(piece):
			var m := ShaderMaterial.new(); m.shader = shader
			m.set_shader_parameter("light_color", colors[piece][0])
			m.set_shader_parameter("base_color", colors[piece][1])
			m.set_shader_parameter("shade_color", colors[piece][2])
			spr.material = m
		add_child(spr); _sprites.append(spr)

func _build_frames(tex: Texture2D) -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	for anim_name in _meta["animations"]:
		var a = _meta["animations"][anim_name]
		for dir in a["rows"]:
			var n := "%s_%s" % [anim_name, dir]
			sf.add_animation(n); sf.set_animation_speed(n, a["fps"]); sf.set_animation_loop(n, a["loop"])
			for i in int(a["frames"]):
				var at := AtlasTexture.new(); at.atlas = tex
				at.region = Rect2(i * 32, int(a["rows"][dir]) * 32, 32, 32)
				sf.add_frame(n, at)
	return sf

func play_anim(anim_name: String, dir: String) -> void:
	for s in _sprites: s.play("%s_%s" % [anim_name, dir])
