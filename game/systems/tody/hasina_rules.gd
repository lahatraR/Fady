class_name HasinaRules
extends RefCounted
## Ce que le hasina permet d'obtenir, et à quel prix (GDD, section 7). Uniquement des calculs,
## aucun état, comme TodyRules : on équilibre l'économie en changeant les valeurs d'ici.
##
## Le hasina se gagne en brisant des fady et ne survit pas au chapitre : il faut le dépenser.
## Chaque dépense est un choix entre le pouvoir tout de suite (graines, souffle) et la paix
## avec les ancêtres pour les chapitres suivants (offrande, qui fait baisser le tody).
##
## Ce sont des valeurs de départ : les tests avec des joueurs diront s'il faut les changer.

## Ce que répondent les razana à une offrande.
enum Offering {
	ACCEPTED, ## Le hasina est pris, le tody baisse.
	NOTHING_TO_FORGIVE, ## Le tody de la région est déjà à zéro : rien n'est pris.
	NOT_ENOUGH_HASINA, ## Le joueur n'a pas de quoi payer : rien n'est pris.
}

## Chez l'ombiasy : une poignée de graines de sikidy, pour consulter encore.
const SEED_BUNDLE_PRICE := 2
const SEED_BUNDLE_SIZE := 3
## Chez l'ombiasy : un souffle retrouvé (« soigner »). Jamais au-delà du souffle de départ.
## Plus cher que les graines : un souffle, c'est une erreur de plus permise.
const BREATH_PRICE := 5
## Au tombeau : une offrande aux razana fait baisser le tody de la région.
## Un hasina efface un tody : briser en connaissance de cause un fady « léger » puis le
## réparer par une offrande apaise un peu les ancêtres. C'est la voie de rédemption du GDD.
## Briser par ignorance, lui, coûte toujours plus de tody que l'offrande n'en rachète.
const OFFERING_PRICE := 2
const OFFERING_RELIEF := 2

# --- Ce que rapportent les lieux de combat (étape 6) -----------------------------------------
# Le hasina « se gagne en respectant les fady et en aidant les gens » (conception RPG,
# section 4) : aider une âme perdue à trouver le repos, empêcher le pillage d'un tombeau. Faire
# fuir une bête rapporte moins que l'apaiser.

## Un angatra apaisé par une offrande.
const SPIRIT_APPEASED_HASINA := 2
## Une lolo redevenue papillon (elles vont par quatre).
const LOLO_APPEASED_HASINA := 0
## Le kalanoro débusqué de son buisson.
const KALANORO_FOUND_HASINA := 1
## Un pilleur ligoté (s'il s'enfuit, rien).
const RAIDER_BOUND_HASINA := 1
## Le lalomena reparti dans la rivière.
const LALOMENA_HASINA := 2
## Le songomby calmé (le monde en paix), ou seulement mis en fuite.
const SONGOMBY_CALMED_HASINA := 4
const SONGOMBY_FLED_HASINA := 2


static func can_afford(hasina: int, price: int) -> bool:
	return hasina >= price


## Un souffle ne s'achète que s'il en manque un.
static func can_restore_breath(breath: int, hasina: int) -> bool:
	return breath < ChapterRules.MAX_BREATH and can_afford(hasina, BREATH_PRICE)


## La réponse des razana à une offrande, selon le hasina du joueur et le tody de la région.
static func judge_offering(hasina: int, tody: int) -> Offering:
	if tody <= 0:
		return Offering.NOTHING_TO_FORGIVE
	if not can_afford(hasina, OFFERING_PRICE):
		return Offering.NOT_ENOUGH_HASINA
	return Offering.ACCEPTED


## Le tody effacé par une offrande acceptée : jamais en dessous de zéro.
static func offering_relief(tody: int) -> int:
	return mini(tody, OFFERING_RELIEF)
