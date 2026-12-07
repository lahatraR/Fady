class_name Encounters
extends Node
## Qui l'on rencontre dans les lieux de combat, et quand (lot 8b).
##
## - La clairière du bois sacré : le kalanoro le jour ; la nuit, un angatra et une ronde de
##   lolo. Une fois les razana apaisés (le jugement réussi), le songomby l'occupe seul.
## - La berge de la rivière : des pilleurs de tombeaux le jour ; le lalomena la nuit.
##
## Les adversaires n'existent que pendant que le héros est dans le lieu : ils apparaissent
## quand il entre, s'en vont quand il repart. Si le jour se lève (ou la nuit tombe) pendant
## qu'il y est, ceux de l'autre moment s'effacent et les nouveaux arrivent.
##
## Une rencontre menée à sa fin (tous ses adversaires apaisés, ligotés ou en fuite) est retenue
## par le chapitre (ChapterManager.note_overcome) : elle ne revient pas, même après une reprise.
##
## Ce nœud ne parle pas au joueur : la carte écoute ses signaux et affiche les messages.

## Un adversaire vient d'apparaître (la carte branche ses messages).
signal spawned(foe: Foe)
## Un adversaire a fini son combat (how : &"appeased", &"bound", &"flee", &"calm"...). hasina :
## ce que ça rapporte au héros (déjà donné).
signal foe_ended(foe: Foe, how: StringName, hasina: int)
## Une rencontre entière est menée à sa fin.
signal overcome(encounter: StringName)

enum When {
	DAY, ## Seulement le jour.
	NIGHT, ## Seulement la nuit.
	ANY, ## De jour comme de nuit.
}

## Le temps que met un adversaire à s'effacer quand le moment change.
const FADE_OUT := 0.8
const KALANORO := preload("res://actors/creatures/kalanoro.tscn")
const ANGATRA := preload("res://actors/spirits/angatra.tscn")
const LOLO := preload("res://actors/spirits/lolo.tscn")
const RAIDER_STAFF := preload("res://actors/raiders/raider_staff.tscn")
const RAIDER_SLING := preload("res://actors/raiders/raider_sling.tscn")
const LALOMENA := preload("res://actors/creatures/lalomena.tscn")
const SONGOMBY := preload("res://actors/creatures/songomby.tscn")

## Une rencontre : qui, où, quand.
class Encounter:
	## Son nom pour la sauvegarde (« grove_angatra »).
	var id: StringName
	## Son lieu, dans layout.json (« sacred_grove »).
	var site: String
	var when: When
	## Qui apparaît (une scène par adversaire), et où dans le lieu : une ronde de lolo, c'est
	## plusieurs fois la même scène au même coin.
	var scenes: Array[PackedScene] = []
	var spots: Array[Vector2] = []
	## Ce que rapporte chaque fin, en hasina (« appeased » : 2).
	var rewards: Dictionary[StringName, int] = {}
	## Vrai pour le songomby : n'apparaît qu'une fois les razana apaisés, et seul dans son lieu.
	var after_judgement := false

	func _init(p_id: StringName, p_site: String, p_when: When, p_scenes: Array[PackedScene],
			p_spots: Array[Vector2], p_rewards: Dictionary[StringName, int]) -> void:
		id = p_id
		site = p_site
		when = p_when
		scenes = p_scenes
		spots = p_spots
		rewards = p_rewards

## Le lieu où se trouve le héros (SiteTravel), et l'horloge du monde : branchés par la carte.
var travel: SiteTravel
var clock: WorldClock
## Toutes les rencontres du chapitre.
var all: Array[Encounter] = []

## Les adversaires présents, et la rencontre de chacun. Un adversaire qui quitte le lieu
## (apaisé, enfui, effacé) en sort aussitôt (_forget).
var _present: Dictionary[Foe, Encounter] = {}
## Pour chaque rencontre en cours : combien de ses adversaires n'ont pas encore fini.
var _left: Dictionary[StringName, int] = {}


func _ready() -> void:
	all = catalog()
	travel.entered.connect(_on_entered)
	travel.left.connect(_on_left)
	clock.phase_changed.connect(_on_phase_changed)


## Les rencontres du chapitre 1 (Atsinanana).
static func catalog() -> Array[Encounter]:
	var lolo: Array[PackedScene] = []
	var lolo_ring: Array[Vector2] = []
	for i: int in CombatRules.LOLO_COUNT:
		lolo.append(LOLO)
		lolo_ring.append(Vector2(400, 380))
	var list: Array[Encounter] = [
		Encounter.new(&"grove_kalanoro", "sacred_grove", When.DAY, [KALANORO],
				[Vector2(760, 440)], {&"flee": HasinaRules.KALANORO_FOUND_HASINA}),
		Encounter.new(&"grove_angatra", "sacred_grove", When.NIGHT, [ANGATRA],
				[Vector2(780, 380)], {&"appeased": HasinaRules.SPIRIT_APPEASED_HASINA}),
		Encounter.new(&"grove_lolo", "sacred_grove", When.NIGHT, lolo,
				lolo_ring, {&"appeased": HasinaRules.LOLO_APPEASED_HASINA}),
		Encounter.new(&"bank_raiders", "riverbank", When.DAY, [RAIDER_STAFF, RAIDER_SLING],
				[Vector2(660, 560), Vector2(900, 520)], {&"bound": HasinaRules.RAIDER_BOUND_HASINA}),
		Encounter.new(&"bank_lalomena", "riverbank", When.NIGHT, [LALOMENA],
				[Vector2(620, 540)], {&"flee": HasinaRules.LALOMENA_HASINA}),
	]
	var boss := Encounter.new(&"grove_songomby", "sacred_grove", When.ANY, [SONGOMBY],
			[Vector2(580, 400)], {&"calm": HasinaRules.SONGOMBY_CALMED_HASINA, &"flee": HasinaRules.SONGOMBY_FLED_HASINA})
	boss.after_judgement = true
	list.append(boss)
	return list


## Les rencontres de ce lieu à ce moment, pas encore menées à leur fin.
func available(site: String, is_night: bool) -> Array[Encounter]:
	var result: Array[Encounter] = []
	for encounter: Encounter in all:
		if encounter.site != site or ChapterManager.is_overcome(encounter.id):
			continue
		if encounter.after_judgement:
			if not Campaign.is_completed(Campaign.chapter):
				continue
			# Le songomby occupe la clairière seul.
			var alone: Array[Encounter] = [encounter]
			return alone
		if encounter.when == When.ANY or (encounter.when == When.NIGHT) == is_night:
			result.append(encounter)
	return result


## Les adversaires présents dans le lieu.
func present() -> Array[Foe]:
	var result: Array[Foe] = []
	result.assign(_present.keys())
	return result


## Les adversaires n'attendent que dans les lieux de combat (pas dans les maisons).
func _on_entered(place: Place) -> void:
	if place is BattleSite:
		_spawn(place as BattleSite)


func _on_left(_place: Place) -> void:
	for foe: Foe in _present.keys():
		foe.queue_free()
	_present.clear()
	_left.clear()


## Le jour se lève, ou la nuit tombe, pendant que le héros est dans le lieu : ceux de l'autre
## moment s'effacent, les nouveaux arrivent.
func _on_phase_changed(is_night: bool) -> void:
	var site := travel.current as BattleSite
	if site == null:
		return
	var staying := available(site.site, is_night)
	for foe: Foe in _present.keys():
		var encounter: Encounter = _present[foe]
		if staying.has(encounter):
			continue
		_present.erase(foe)
		_left.erase(encounter.id)
		if not foe.is_queued_for_deletion():
			_fade_away(foe)
	_spawn(site)


## Fait apparaître les rencontres du lieu qui ne sont pas déjà là.
func _spawn(site: BattleSite) -> void:
	var here: Array[Encounter] = []
	here.assign(_present.values())
	for encounter: Encounter in available(site.site, clock.is_night):
		if here.has(encounter):
			continue
		for i: int in encounter.spots.size():
			var foe := encounter.scenes[i].instantiate() as Foe
			foe.position = encounter.spots[i]
			# Les lolo d'une ronde se répartissent le cercle.
			if foe is Lolo:
				(foe as Lolo).orbit_angle = TAU * i / encounter.spots.size()
			site.add_child(foe)
			_present[foe] = encounter
			_left[encounter.id] = int(_left.get(encounter.id, 0)) + 1
			foe.ended.connect(_on_foe_ended.bind(foe))
			foe.tree_exiting.connect(_forget.bind(foe))
			spawned.emit(foe)


func _on_foe_ended(how: StringName, foe: Foe) -> void:
	if not _present.has(foe):
		return
	var encounter: Encounter = _present[foe]
	var hasina: int = encounter.rewards.get(how, 0)
	if hasina > 0:
		TodyManager.gain_hasina(hasina)
	foe_ended.emit(foe, how, hasina)
	_left[encounter.id] = int(_left.get(encounter.id, 1)) - 1
	if _left[encounter.id] <= 0:
		_left.erase(encounter.id)
		ChapterManager.note_overcome(encounter.id)
		overcome.emit(encounter.id)


## Un adversaire quitte le lieu : il n'est plus présent.
func _forget(foe: Foe) -> void:
	_present.erase(foe)


## Un adversaire de l'autre moment s'efface doucement (l'angatra au lever du jour).
func _fade_away(foe: Foe) -> void:
	foe.set_physics_process(false)
	var tween := foe.create_tween()
	tween.tween_property(foe, "modulate:a", 0.0, FADE_OUT)
	tween.tween_callback(foe.queue_free)
