class_name Offerings
extends RefCounted
## Les offrandes qu'on peut porter sur soi et tendre à un esprit (lot 8b, art/offerings/) :
## du miel, du riz dans une feuille de bananier, des bananes, des bonbons...
##
## Une offrande est un objet porté comme les autres (Player.carried_item) : le héros n'en tient
## qu'une à la fois. Il l'achète à l'étal de l'épicier, ou la trouve (le miel de la ruche).
##
## Quelles offrandes pour quel peuple : le lot 8b propose des hypothèses, à faire relire. Pour
## l'instant, un esprit accepte toutes celles de cette liste.

const ICON := "res://art/offerings/offering_%s.png"
## Toutes les offrandes dessinées.
const ALL: Array[StringName] = [&"honey", &"rice_leaf", &"banana", &"sugarcane", &"sweets",
		&"water", &"white_cloth", &"coins", &"betsabetsa", &"toaka_gasy"]
## Celles que vend l'épicier, et leur prix en ariary (proposition, à régler en jouant).
const SOLD := {
	&"banana": 500,
	&"rice_leaf": 400,
	&"sweets": 200,
}


## Vrai si cet objet porté peut être offert à un esprit.
static func is_offering(item: StringName) -> bool:
	return ALL.has(item)


## L'icône de l'offrande (24 × 24), ou null.
static func icon(item: StringName) -> Texture2D:
	if not is_offering(item):
		return null
	return load(ICON % item) as Texture2D
