class_name Guidance
extends RefCounted
## Les règles du conseil « prochaine étape » du panneau « Ton but » : à partir de ce que le
## joueur a déjà fait, quelle est la chose utile à faire maintenant ?
##
## Comme RunRules ou TodyRules, cette classe ne fait que calculer : elle ne lit aucun
## système. On lui donne une photo de la progression (Progress), elle rend une étape. Le
## conseil ne dit jamais QUELS sont les fady : il rappelle seulement la marche à suivre
## (observer, noter, vérifier, nommer), pour que le joueur ne reste jamais sans savoir quoi
## faire.

enum Step {
	EXPLORE,       ## Rien trouvé encore : parler, observer.
	WRITE_DOWN,    ## Des indices, mais rien de noté : ouvrir le carnet.
	CONSULT,       ## Des soupçons, jamais vérifiés : aller voir l'ombiasy.
	KEEP_LOOKING,  ## Pas encore assez de pistes pour tous les fady.
	GO_TO_TREE,    ## Assez de pistes : aller au jugement.
	HURRY,         ## Dernière nuit : le jugement est à l'aube.
}


## La progression du joueur dans le chapitre, à un instant donné.
class Progress:
	extends RefCounted
	## Indices relevés pendant ce chapitre.
	var clues := 0
	## Consultations du sikidy pendant ce chapitre.
	var readings := 0
	## Soupçons notés dans le carnet.
	var hypotheses := 0
	## Fady confirmés dans le carnet (brisés, donc sûrs).
	var known := 0
	## Le nombre de fady à nommer.
	var fady_count := 0
	var day := 1
	var run_days := 3
	var is_night := false


static func next_step(progress: Progress) -> Step:
	if progress.day >= progress.run_days and progress.is_night:
		return Step.HURRY
	# Chaque fady à nommer a sa piste (connue ou soupçonnée) : on peut aller au jugement.
	if progress.fady_count > 0 and progress.known + progress.hypotheses >= progress.fady_count:
		return Step.GO_TO_TREE
	if progress.clues == 0 and progress.known == 0 and progress.hypotheses == 0:
		return Step.EXPLORE
	if progress.hypotheses == 0 and progress.known == 0:
		return Step.WRITE_DOWN
	if progress.readings == 0 and progress.hypotheses > 0:
		return Step.CONSULT
	# Le dernier jour, mieux vaut nommer ce qu'on a que de ne rien nommer du tout.
	if progress.day >= progress.run_days:
		return Step.GO_TO_TREE
	return Step.KEEP_LOOKING


## Combien de jours entiers restent avant le jugement, le jour en cours compris.
static func days_left(day: int, run_days: int) -> int:
	return maxi(run_days - day + 1, 0)
