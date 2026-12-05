class_name ChapterRules
extends RefCounted
## Les règles d'un chapitre (conception RPG, section 4) : le souffle, l'évanouissement, et le
## jugement des razana.
##
## FADY n'est plus un roguelike : un chapitre ne se perd pas. À bout de souffle, le héros
## s'évanouit et se réveille chez Bebe Soa, un peu plus pauvre. Devant l'Arbre des razana, il
## nomme les fady de la forêt quand il se sent prêt ; s'il en manque, il peut revenir un autre
## jour. Le chapitre est terminé quand tous ses fady sont nommés.
##
## Comme TodyRules : uniquement des réglages et des calculs, sans état. On les teste et on
## les équilibre sans lancer le jeu.

## Ce que le jugement a donné. Nouveaux cas toujours ajoutés à la fin.
enum Ending {
	ALL_NAMED, ## Tous les fady de la forêt ont été nommés : le chapitre est terminé.
	SOME_HIDDEN, ## Des fady restent dans l'ombre : les razana attendront.
}

## Le verdict sur une accusation du jugement.
enum Verdict {
	RIGHT, ## Elle désigne un fady actif, nommé pour la première fois.
	REPEATED, ## Elle désigne un fady déjà nommé par une autre accusation : sans effet.
	WRONG, ## Aucun fady actif ne correspond : fausse accusation.
}

## Ce que coûte un évanouissement (voir faint_loss).
class FaintLoss:
	extends RefCounted
	## L'argent perdu, en ariary.
	var money := 0
	## Le hasina perdu.
	var hasina := 0


## Les souffles du héros, quand il est en pleine forme.
const MAX_BREATH := 5
## Tody ajouté par fausse accusation : accuser la forêt d'un interdit qu'elle n'a pas
## offense les ancêtres. Assez cher pour qu'on ne coche pas tout « au cas où ».
const FALSE_ACCUSATION_TODY := 3
## À bout de souffle, le héros perd cette part de son argent (un dixième)...
const FAINT_MONEY_SHARE := 0.1
## ... arrondie à la centaine d'ariary inférieure (on ne perd pas de petite monnaie)...
const FAINT_MONEY_ROUNDING := 100
## ... et ce hasina (ou ce qui lui en reste, s'il en a moins).
const FAINT_HASINA := 2


## Souffle perdu en brisant un fady. Seule l'ignorance coûte du souffle : briser un fady
## qu'on connaît est un choix (il coûte du tody), pas une erreur.
static func breath_cost(deliberate: bool) -> int:
	return 0 if deliberate else 1


## Ce que perd le héros qui s'évanouit, selon ce qu'il a sur lui. Il garde tout ce qu'il a
## appris : on ne perd jamais de savoir.
static func faint_loss(money: int, hasina: int) -> FaintLoss:
	var loss := FaintLoss.new()
	var share := int(floor(money * FAINT_MONEY_SHARE))
	loss.money = share - share % FAINT_MONEY_ROUNDING
	loss.hasina = mini(FAINT_HASINA, maxi(hasina, 0))
	return loss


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
