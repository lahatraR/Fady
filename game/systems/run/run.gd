class_name Run
extends RefCounted
## Lance une partie : prépare chaque système, chacun avec son propre générateur aléatoire.
##
## Un seul endroit pour démarrer une partie : la démo et le prototype l'utilisent tous les
## deux. Quand un nouveau système aura besoin d'être prévenu, on l'ajoutera ici, une fois.


static func start(region: StringName, run_seed: int) -> void:
	FadyEngine.start_run(region, rng_for(run_seed, "fady"))
	TodyManager.start_run(region)
	Sikidy.start_run(rng_for(run_seed, "sikidy"))
	Notebook.start_run()
	RunManager.start_run(region)


## Un générateur par système, dérivé de la graine de la partie. Ainsi, consulter le sikidy
## ne décale pas le tirage des fady, et chaque système reste reproductible même si on en
## ajoute d'autres plus tard.
static func rng_for(run_seed: int, system: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%d:%s" % [run_seed, system])
	return rng
