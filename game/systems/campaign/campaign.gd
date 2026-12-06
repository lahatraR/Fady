extends Node
## La campagne (autoload « Campaign ») : où le joueur en est dans l'histoire.
##
## FADY n'est pas un roguelike. L'histoire avance chapitre par chapitre, et chaque chapitre
## a ses fady à lui, toujours les mêmes : sa graine est écrite ici, une fois pour toutes, au
## lieu d'être tirée au hasard à chaque lancement. Un chapitre ne se perd pas : on y revient
## (Continuer) avec tout ce qu'on a appris, jusqu'à nommer tous ses fady.
##
## Ce système ne connaît que la progression (quel chapitre, commencé ou pas, terminé ou pas).
## Les règles du chapitre restent dans ChapterManager, le savoir dans Notebook.

## Un chapitre vient d'être terminé (fady tous nommés).
signal chapter_completed(index: int)
## Le héros vient de retrouver quelqu'un de sa famille (sa clé : « grandma_soa »...).
signal relative_found(key: String)
## L'argent du héros a changé (le total, et ce qui vient d'entrer ou de sortir).
signal money_changed(total: int, change: int)

const SAVE_SECTION := "campaign"
## Les sections écrites par les versions d'avant la campagne : un joueur qui les a a déjà
## joué. On lui propose « Continuer » au lieu de lui faire effacer son carnet.
const OLDER_SECTIONS: Array[String] = ["intro", "notebook"]

## Les chapitres, dans l'ordre de l'histoire. « seed » fixe les fady du chapitre : la
## changer change le chapitre pour tous les joueurs. « map_region » : sa région sur la carte
## de Madagascar (MadagascarMap). Avant le premier chapitre, il y a le
## prologue (l'appel, l'avion, Ivato, le taxi-brousse : voir Prologue).
const CHAPTERS: Array[Dictionary] = [
	{
		"region": &"east_forest",
		"map_region": "atsinanana",
		"seed": 21,
		"title": "Chapitre 1",
		"name": "La forêt de l'Est",
	},
]

## La famille du héros qu'on peut retrouver (les places de l'arbre « La famille », sauf
## Dadabe et le père, qu'on ne connaît que par leurs photos).
const RELATIVES: Array[String] = [
	"grandma_soa", "great_uncle", "uncle_haja", "mother", "aunt_voahangy", "aunt_lalao",
	"brother_mamy", "sister_nirina", "cousin_fara", "cousin_toky", "niece_kanto",
	"nephew_tsiry", "baby_ony",
]

## Le chapitre en cours (indice dans CHAPTERS).
var chapter := 0
## Vrai dès que le joueur a lancé une partie : l'écran titre propose alors « Continuer ».
var started := false
## Vrai quand le prologue a été joué jusqu'au bout (ou passé) : « Continuer » mène alors au
## chapitre en cours, sinon au prologue.
var prologue_done := false
## Les régions de Madagascar que le héros a découvertes (leurs clés : « analamanga »...).
## La carte (MadagascarMap) les montre sans le parchemin qui cache les autres.
var discovered_regions: Array[String] = []
## Les membres de la famille que le héros a retrouvés (salués, ou à qui il a parlé). L'écran
## « La famille » les montre ; les autres restent des silhouettes.
var family_found: Array[String] = []
## L'argent du héros, en ariary (il en change à l'aéroport, puis paie le voyage).
var money := 0
## Combien de fois le joueur est entré dans le chapitre en cours (1 à la première fois) : le
## Conteur raconte tout la première fois, puis seulement un rappel.
var visits := 0
## Les chapitres terminés (leurs indices).
var completed: Array[int] = []
## Vrai quand la partie a été lancée depuis l'écran titre, comme le ferait un joueur : le
## Conteur raconte alors l'histoire. Lancée directement (tests, F6 dans l'éditeur), la
## carte se joue sans lui. Pas sauvegardé : vaut pour la session en cours.
var narrated := false


func _ready() -> void:
	_load()
	EventBus.profile_reset.connect(_load)


## Le chapitre en cours : sa région, sa graine, son titre.
func current() -> Dictionary:
	return CHAPTERS[clampi(chapter, 0, CHAPTERS.size() - 1)]


## Vrai s'il y a une partie à continuer.
func has_progress() -> bool:
	return started


## Une nouvelle partie depuis le début de l'histoire. Le profil (carnet, tody, histoire vue)
## doit avoir été effacé avant : c'est l'écran titre qui le demande, après confirmation.
func new_campaign() -> void:
	chapter = 0
	completed.clear()
	visits = 0
	started = true
	prologue_done = false
	discovered_regions.clear()
	family_found.clear()
	money = 0
	_save()


## Le prologue est fini (ou passé) : la suite, c'est le premier chapitre.
func finish_prologue() -> void:
	prologue_done = true
	_save()


## Une région de Madagascar vient d'être découverte (une seule fois par partie).
func discover_region(slug: String) -> void:
	if discovered_regions.has(slug):
		return
	discovered_regions.append(slug)
	_save()


func is_discovered(slug: String) -> bool:
	return discovered_regions.has(slug)


## Le héros retrouve quelqu'un de sa famille (une seule fois par partie).
func find_relative(key: String) -> void:
	if family_found.has(key):
		return
	family_found.append(key)
	_save()
	relative_found.emit(key)


func has_found(key: String) -> bool:
	return family_found.has(key)


## Vrai si cette personne est de la famille du héros (et peut donc être retrouvée).
static func is_relative(key: String) -> bool:
	return RELATIVES.has(key)


## Le héros reçoit de l'argent (change, avance de Toky...).
func earn(amount: int) -> void:
	money += amount
	_save()
	money_changed.emit(money, amount)


## Le héros paie. Faux (et rien ne change) s'il n'a pas assez.
func spend(amount: int) -> bool:
	if amount > money:
		return false
	money -= amount
	_save()
	money_changed.emit(money, -amount)
	return true


## Le joueur entre dans le chapitre en cours (la première fois, ou en revenant) : une visite
## de plus.
func begin_chapter() -> void:
	started = true
	visits += 1
	_save()


## Le chapitre en cours est terminé (tous ses fady nommés). Il reste le chapitre en cours tant
## qu'il n'y a pas de chapitre suivant : le joueur peut continuer d'y explorer.
func complete_chapter() -> void:
	if not completed.has(chapter):
		completed.append(chapter)
	chapter_completed.emit(chapter)
	if chapter + 1 < CHAPTERS.size():
		chapter += 1
		visits = 0
	_save()


## Vrai si le chapitre en cours a déjà été réussi au moins une fois.
func is_completed(index: int) -> bool:
	return completed.has(index)


func _load() -> void:
	var data: Dictionary = SaveManager.get_section(SAVE_SECTION)
	chapter = clampi(int(data.get("chapter", 0)), 0, CHAPTERS.size() - 1)
	started = data.get("started", _played_before_campaign()) == true
	# « attempts » : le nom d'avant (quand on réessayait un chapitre perdu).
	visits = maxi(int(data.get("visits", data.get("attempts", 0))), 0)
	completed.clear()
	for index: Variant in data.get("completed", []):
		completed.append(int(index))
	# Une partie commencée avant le prologue n'a pas à le rejouer.
	prologue_done = data.get("prologue_done", started) == true
	discovered_regions.clear()
	for slug: Variant in data.get("regions", []):
		discovered_regions.append(str(slug))
	family_found.clear()
	for key: Variant in data.get("family", []):
		family_found.append(str(key))
	money = maxi(int(data.get("money", 0)), 0)


## Vrai si le profil vient d'une version d'avant la campagne (il a déjà une histoire vue,
## un carnet...). Sert une seule fois : dès la première sauvegarde, « started » est écrit.
func _played_before_campaign() -> bool:
	for section: String in OLDER_SECTIONS:
		var data: Dictionary = SaveManager.get_section(section)
		if not data.is_empty():
			return true
	return false


func _save() -> void:
	SaveManager.set_section(SAVE_SECTION, {
		"chapter": chapter,
		"started": started,
		"visits": visits,
		"completed": completed,
		"prologue_done": prologue_done,
		"regions": discovered_regions,
		"family": family_found,
		"money": money,
	})
