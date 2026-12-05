class_name RegionCard
extends TimedCard
## La carte « arrivée dans une région » (lot 7, cards/region_card) : quand le taxi-brousse
## entre dans une région encore inconnue de la carte de Madagascar.
##
## Son nom, sa province, et les fady qu'on y connaît : une graine pleine par fady déjà nommé
## devant les razana, une graine vide pour chacun des autres. Une région où l'on n'a encore
## rien à découvrir le dit simplement.

const SEED := preload("res://ui/fady/icons/icon_seed.png")
const SEED_EMPTY := preload("res://ui/fady/icons/icon_seed_empty.png")

@onready var _name: Label = %RegionName
@onready var _province: Label = %Province
@onready var _seeds: HBoxContainer = %Seeds
@onready var _count: Label = %FadyCount
@onready var _no_fady: Label = %NoFady


func _ready() -> void:
	super()
	(%FadyTitle as Label).text = GameText.REGION_FADY
	_no_fady.text = GameText.REGION_NO_FADY


## Montre la carte d'une région. province : sans « Province de » (vide : pas de ligne).
## known, total : les fady connus de la région, et combien elle en a (0 : aucun à trouver).
func present(region_name: String, province: String, known: int = 0, total: int = 0) -> void:
	_name.text = region_name
	_province.text = GameText.REGION_PROVINCE % province
	_province.visible = not province.is_empty()
	for old: Node in _seeds.get_children():
		_seeds.remove_child(old)
		old.queue_free()
	for index: int in total:
		var seed_icon := TextureRect.new()
		seed_icon.texture = SEED if index < known else SEED_EMPTY
		seed_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_seeds.add_child(seed_icon)
	_count.text = "%d / %d" % [known, total]
	_seeds.visible = total > 0
	_count.visible = total > 0
	_no_fady.visible = total == 0
	_present()


## Le nom écrit sur la carte (pour les tests).
func title() -> String:
	return _name.text


## Combien de graines pleines, sur combien (pour les tests).
func seeds() -> Vector2i:
	var known := 0
	for seed_icon: TextureRect in _seeds.get_children():
		if seed_icon.texture == SEED:
			known += 1
	return Vector2i(known, _seeds.get_child_count())
