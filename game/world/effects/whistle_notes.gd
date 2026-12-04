class_name WhistleNotes
extends Node2D
## Les notes de musique qui s'envolent de la bouche du héros quand il siffle.
##
## Elles sont dessinées en code, pixel par pixel, d'après les petits motifs ci-dessous, à la
## même échelle que les dessins du jeu : pas d'image à fournir, et elles restent nettes.
## Chaque note monte en se balançant, puis s'efface.

## Les motifs des notes, en pixels du dessin (« # » = un pixel de la note) : une croche, puis
## deux croches liées. Pour en ajouter une, il suffit de dessiner un motif de plus.
const GLYPHS := [
	[
		".#...",
		".##..",
		".#.#.",
		".#..#",
		".#...",
		"##...",
		"#....",
	],
	[
		"..#####",
		"..#####",
		"..#...#",
		"..#...#",
		".##..##",
		"###.###",
		".#...#.",
	],
]
## Notes par sifflement, et l'écart entre deux notes (en secondes) : elles partent l'une
## après l'autre, au rythme de la petite phrase sifflée.
const NOTES_PER_WHISTLE := 3
const NOTE_INTERVAL := 0.35
## Durée de vie d'une note (secondes), hauteur de son envol et ampleur de son balancement
## (pixels d'écran).
const NOTE_LIFETIME := 1.4
const RISE := 48.0
const DRIFT := 26.0
const SWAY := 4.0
## Le remplissage (crème) et le contour (encre) : lisibles sur la terre rouge comme sur la forêt.
const FILL := Palette.CREAM
const OUTLINE := Palette.INK


## Fait partir les notes. direction : -1 vers la gauche, 1 vers la droite (le côté où
## regarde le héros).
func play(direction: float = 1.0) -> void:
	var tween := create_tween()
	for index: int in NOTES_PER_WHISTLE:
		tween.tween_callback(_spawn_note.bind(index, direction))
		tween.tween_interval(NOTE_INTERVAL)


## Les notes encore visibles (pour les tests).
func note_count() -> int:
	return get_child_count()


func _spawn_note(index: int, direction: float) -> void:
	var glyph: Array = GLYPHS[index % GLYPHS.size()]
	# Chaque note s'écarte un peu plus que la précédente : elles ne s'empilent pas.
	add_child(Note.new(glyph, direction * (DRIFT + 8.0 * index)))


## Une note qui s'envole. Elle se déplace et s'efface toute seule, puis se libère.
class Note extends Node2D:
	var _glyph: Array
	var _drift: float
	var _age := 0.0

	func _init(glyph: Array, drift: float) -> void:
		_glyph = glyph
		_drift = drift

	func _process(delta: float) -> void:
		_age += delta
		var progress := _age / NOTE_LIFETIME
		if progress >= 1.0:
			queue_free()
			return
		# Elle monte vite puis ralentit (comme un souffle qui s'épuise), en se balançant.
		var rise := RISE * (1.0 - pow(1.0 - progress, 2.0))
		var sway := sin(_age * 7.0) * SWAY
		# Arrondi au pixel près : le pixel art reste net, sans demi-pixels flous.
		position = Vector2(_drift * progress + sway, -rise).round()
		# Opaque, puis elle s'efface sur le dernier tiers de sa vie.
		modulate.a = clampf((1.0 - progress) / 0.35, 0.0, 1.0)

	func _draw() -> void:
		var pixel := float(PixelArt.SCALE)
		var width: int = (_glyph[0] as String).length()
		var height := _glyph.size()
		# L'origine est en bas, au milieu de la note.
		var origin := Vector2(-width / 2.0, -height) * pixel
		# Le contour d'abord (chaque pixel agrandi d'un pixel tout autour), le remplissage par-dessus.
		for pass_index: int in 2:
			for y: int in height:
				var row: String = _glyph[y]
				for x: int in width:
					if row[x] != "#":
						continue
					var cell := origin + Vector2(x, y) * pixel
					if pass_index == 0:
						draw_rect(Rect2(cell - Vector2.ONE * pixel, Vector2.ONE * pixel * 3.0), OUTLINE)
					else:
						draw_rect(Rect2(cell, Vector2.ONE * pixel), FILL)
