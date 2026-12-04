class_name RunRules
extends RefCounted
## Les règles de fin de partie (GDD, section 4, étape 6 : « mort ou victoire »).
##
## Le prototype n'a pas de combat : le gardien de la région devient une épreuve de
## DÉDUCTION, le « jugement des razana ». Le joueur y désigne les fady qui pèsent sur la
## forêt ; il gagne s'il les nomme tous. La « mort » est l'épuisement de son souffle (aina) :
## chaque fady brisé par ignorance lui en coûte un.
##
## Comme TodyRules : uniquement des réglages et des calculs, sans état. On les teste et on
## les équilibre sans lancer de partie.

## Comment une partie s'est terminée. Nouveaux cas toujours ajoutés à la fin.
enum Ending {
	ALL_NAMED, ## Victoire : tous les fady de la forêt ont été nommés au jugement.
	SOME_HIDDEN, ## Le jugement a eu lieu, mais des fady restent dans l'ombre.
	BREATH_LOST, ## Le souffle s'est éteint avant le jugement.
}

## Le verdict sur une accusation du jugement.
enum Verdict {
	RIGHT, ## Elle désigne un fady actif, nommé pour la première fois.
	REPEATED, ## Elle désigne un fady déjà nommé par une autre accusation : sans effet.
	WRONG, ## Aucun fady actif ne correspond : fausse accusation.
}

## Souffles au début de chaque partie.
const STARTING_BREATH := 3
## Durée d'une partie, en jours. Au lever du jour suivant, le gardien convoque le joueur.
const RUN_DAYS := 3
## Tody ajouté par fausse accusation : accuser la forêt d'un interdit qu'elle n'a pas
## offense les ancêtres. Assez cher pour qu'on ne coche pas tout « au cas où ».
const FALSE_ACCUSATION_TODY := 3


## Souffle perdu en brisant un fady. Seule l'ignorance coûte du souffle : briser un fady
## qu'on connaît est un choix (il coûte du tody), pas une erreur.
static func breath_cost(deliberate: bool) -> int:
	return 0 if deliberate else 1


## Le nombre de noms que le gardien attend : autant que de fady actifs. Le joueur l'apprend
## au jugement seulement ; cela l'empêche aussi d'accuser au hasard tout son carnet.
static func accusation_slots(active_fady: Array[FadyDefinition]) -> int:
	return active_fady.size()


## Le fady actif que désigne une accusation, ou null si aucun.
static func designated_fady(accusation: Accusation, active_fady: Array[FadyDefinition]) -> FadyDefinition:
	for fady: FadyDefinition in active_fady:
		if accusation.designates(fady):
			return fady
	return null


## Le jugement des razana. Au-delà du nombre de noms attendus, les accusations ne
## comptent pas (l'écran du jugement ne permet pas d'en choisir plus).
static func judge(accusations: Array[Accusation], active_fady: Array[FadyDefinition]) -> Judgement:
	var judgement := Judgement.new()
	var slots := accusation_slots(active_fady)
	for index: int in mini(accusations.size(), slots):
		var fady := designated_fady(accusations[index], active_fady)
		if fady == null:
			judgement.verdicts.append(Verdict.WRONG)
			judgement.wrong_count += 1
		elif judgement.named.has(fady):
			judgement.verdicts.append(Verdict.REPEATED)
		else:
			judgement.verdicts.append(Verdict.RIGHT)
			judgement.named.append(fady)
	judgement.hidden_count = active_fady.size() - judgement.named.size()
	judgement.ending = Ending.ALL_NAMED if judgement.hidden_count == 0 else Ending.SOME_HIDDEN
	return judgement
