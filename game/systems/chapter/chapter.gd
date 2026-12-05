class_name Chapter
extends RefCounted
## Lance un chapitre : prépare chaque système, chacun avec son propre générateur aléatoire.
##
## Un seul endroit pour démarrer un chapitre : la démo et le prototype l'utilisent tous les
## deux. Quand un nouveau système aura besoin d'être prévenu, on l'ajoutera ici, une fois.


static func start(region: StringName, chapter_seed: int) -> void:
	FadyEngine.start_chapter(region, rng_for(chapter_seed, "fady"))
	TodyManager.start_chapter(region)
	Sikidy.start_chapter(rng_for(chapter_seed, "sikidy"))
	Notebook.start_chapter()
	ChapterManager.start_chapter(region)


## Un générateur par système, dérivé de la graine du chapitre. Ainsi, consulter le sikidy
## ne décale pas le tirage des fady, et chaque système reste reproductible même si on en
## ajoute d'autres plus tard.
static func rng_for(chapter_seed: int, system: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%d:%s" % [chapter_seed, system])
	return rng
