class_name Chapter
extends RefCounted
## Lance un chapitre : prépare chaque système, chacun avec son propre générateur aléatoire.
##
## Un seul endroit pour démarrer un chapitre : la démo et le prototype l'utilisent tous les
## deux. Quand un nouveau système aura besoin d'être prévenu, on l'ajoutera ici, une fois.
##
## Un chapitre déjà commencé reprend là où le joueur l'a laissé (Quitter, puis Continuer) :
## chaque système retrouve dans la sauvegarde ce qu'il savait de ce chapitre, reconnu à sa
## clé (key_of). Un autre chapitre repart de zéro.


## saved : faux pour un essai (la démo du bac à sable) ; le chapitre n'est alors ni repris
## ni sauvegardé, pour ne pas écraser celui du joueur.
static func start(region: StringName, chapter_seed: int, saved: bool = true) -> void:
	var key := key_of(region, chapter_seed) if saved else ""
	FadyEngine.start_chapter(region, rng_for(chapter_seed, "fady"))
	TodyManager.start_chapter(region, key)
	Sikidy.start_chapter(rng_for(chapter_seed, "sikidy"), key)
	Notebook.start_chapter(key)
	ChapterManager.start_chapter(region, key)


## La clé qui reconnaît un chapitre dans la sauvegarde : sa région et sa graine (les mêmes
## fady). « east_forest:21 ».
static func key_of(region: StringName, chapter_seed: int) -> String:
	return "%s:%d" % [region, chapter_seed]


## Un générateur par système, dérivé de la graine du chapitre. Ainsi, consulter le sikidy
## ne décale pas le tirage des fady, et chaque système reste reproductible même si on en
## ajoute d'autres plus tard.
static func rng_for(chapter_seed: int, system: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%d:%s" % [chapter_seed, system])
	return rng
