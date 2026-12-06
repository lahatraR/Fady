class_name CombatRules
extends RefCounted
## Les réglages du combat, tous au même endroit (conception RPG, section 4).
##
## Un combat « agréable » se règle à la main, manette en main : la vitesse d'un coup, la
## durée d'une esquive, la force d'un recul. Tous ces chiffres sont ici, nommés et expliqués,
## pour qu'on puisse les ajuster sans chercher dans le code du héros ou du lambo.
##
## Les durées sont en secondes, les distances en pixels du monde (un pixel du dessin = 2),
## les vitesses en pixels par seconde.

## Les camps : un coup ne touche jamais quelqu'un de son propre camp.
enum Team {
	HERO, ## Le héros (et plus tard ses compagnons).
	WILD, ## Les créatures, les esprits, les profanateurs.
}

## La couche physique des zones qu'on peut toucher (Hurtbox) : 6e couche (« coups » dans
## les réglages du projet). Les zones de coup (Hitbox) ne regardent qu'elle : un coup ne
## déclenche ni une porte, ni une zone sacrée.
const HURTBOX_LAYER := 1 << 5

## Le groupe des adversaires (le lambo, plus tard les esprits) : la carte et le héros les
## retrouvent ainsi.
const ENEMY_GROUP := &"enemies"

# --- Les coups de bâton du héros (trois, enchaînés) ---------------------------------------
# Chaque tableau a trois cases : le 1er coup, le 2e (un revers), le 3e (de haut en bas, plus
# lent et plus fort, qui finit l'enchaînement).

## Ce que coûte chaque coup à l'adversaire (le courage d'un lambo, plus tard le calme d'un esprit).
const SWING_DAMAGE: Array[int] = [1, 1, 2]
## La force du recul donné à l'adversaire, en pixels par seconde au moment du choc.
const SWING_KNOCKBACK: Array[float] = [150.0, 150.0, 340.0]
## Le geste avant que le bâton ne touche (on lève le bras).
const SWING_WINDUP: Array[float] = [0.05, 0.05, 0.12]
## Le moment où le bâton touche vraiment.
const SWING_ACTIVE: Array[float] = [0.08, 0.08, 0.10]
## Le retour en garde, après le coup. Appuyer de nouveau pendant ce temps enchaîne le coup
## suivant ; esquiver l'interrompt.
const SWING_RECOVERY: Array[float] = [0.16, 0.16, 0.30]
## Le petit pas en avant pendant le coup (vitesse), pour qu'on sente le poids du geste.
const SWING_LUNGE: Array[float] = [110.0, 110.0, 170.0]
## Le pas en avant s'arrête quand un adversaire est déjà plus près que ça devant le héros (de
## pieds à pieds) : on frappe ce qu'on a devant soi, on ne marche pas dessus.
const LUNGE_STOP := 48.0
## L'angle balayé par le bâton, en degrés.
const SWING_ARC: Array[float] = [120.0, 120.0, 150.0]
## La distance entre le héros et le centre de la zone touchée par le bâton.
const SWING_REACH := 30.0
## Le rayon de la zone touchée par le bâton.
const SWING_RADIUS := 24.0
## Après le 3e coup, un court repos avant de pouvoir recommencer.
const COMBO_REST := 0.2

# --- Le bâton en main -----------------------------------------------------------------------

## Le héros sort son bâton (il se met en garde, court bâton en main) quand un adversaire est
## à moins de ... pixels. Loin de tout danger, il marche les mains libres.
const ALERT_RADIUS := 240.0
## Et il le garde en main ... secondes après son dernier geste de combat.
const ALERT_TIME := 2.5

# --- L'esquive ------------------------------------------------------------------------------

## La vitesse de l'esquive au départ ; elle ralentit jusqu'à la fin.
const DODGE_SPEED := 560.0
## Ce qui reste de cette vitesse à la fin de l'esquive (0,3 = 30 %).
const DODGE_END_SPEED := 0.3
## La durée de l'esquive.
const DODGE_TIME := 0.22
## Pendant combien de temps, depuis le début, les coups passent à travers le héros.
const DODGE_INVINCIBLE := 0.2
## Le temps avant de pouvoir esquiver de nouveau.
const DODGE_COOLDOWN := 0.3
## Une silhouette laissée derrière le héros toutes les ... secondes, pendant l'esquive.
const AFTERIMAGE_EVERY := 0.045

# --- La parade ------------------------------------------------------------------------------

## En garde, le héros avance lentement (40 % de sa vitesse).
const GUARD_SPEED := 0.4
## La garde arrête les coups venus de face : jusqu'à cet angle de part et d'autre du regard.
const GUARD_ANGLE := 70.0
## Une parade levée moins de ... secondes avant le coup est parfaite : l'adversaire est
## déséquilibré, et le héros ne recule pas.
const PARRY_WINDOW := 0.2
## Un coup arrêté par la garde pousse quand même un peu : cette part de son recul.
const GUARD_PUSH := 0.35

# --- Le héros touché ------------------------------------------------------------------------

## Le héros, sonné, ne répond plus pendant ce temps (il recule).
const HURT_TIME := 0.3
## Puis il clignote : les coups passent à travers pendant ce temps (depuis le choc).
const HURT_INVINCIBLE := 1.0
## Le clignotement : une image visible, une image cachée, toutes les ... secondes.
const BLINK_EVERY := 0.06
## Un recul (le héros ou un adversaire poussé par un coup) s'amortit vite : plus ce nombre
## est grand, plus il s'arrête tôt (8 : il a perdu les deux tiers de sa vitesse en 0,14 s).
const KNOCKBACK_DAMPING := 8.0

# --- L'arrêt sur image (« hit stop ») -------------------------------------------------------
# Au moment du choc, le jeu se fige une fraction de seconde : c'est ce qui donne du poids aux
# coups. Trop long, le jeu paraît haché ; trop court, on ne le sent pas.

## Un coup de bâton qui touche (le 3e : HIT_STOP_HEAVY).
const HIT_STOP := 0.045
const HIT_STOP_HEAVY := 0.08
## Le héros touché.
const HIT_STOP_HURT := 0.1
## Une parade parfaite.
const HIT_STOP_PARRY := 0.12
## La vitesse du jeu pendant l'arrêt sur image (presque figé, pas tout à fait).
const HIT_STOP_SCALE := 0.05

# --- Le lambo (sanglier sauvage) ------------------------------------------------------------

## Son courage : quand il tombe à zéro, il s'enfuit. Deux enchaînements complets suffisent.
const BOAR_COURAGE := 8
## Il remarque le héros à cette distance.
const BOAR_NOTICE_RADIUS := 230.0
## Il abandonne si le héros s'éloigne à cette distance de son coin.
const BOAR_GIVE_UP_RADIUS := 520.0
## Il flâne autour de son coin, dans ce rayon, à cette vitesse.
const BOAR_ROAM_RADIUS := 70.0
const BOAR_ROAM_SPEED := 35.0
## Il grogne, figé, avant d'approcher.
const BOAR_ALERT_TIME := 0.6
## Il trotte vers le héros jusqu'à cette distance, puis se prépare à charger.
const BOAR_TROT_SPEED := 85.0
const BOAR_CHARGE_DISTANCE := 210.0
## La préparation (il gratte le sol) : sa durée, et le moment où il ne vise plus (il fixe
## sa direction un peu avant de partir, pour qu'on puisse l'esquiver de côté).
const BOAR_WINDUP_TIME := 0.8
const BOAR_AIM_LOCK := 0.25
## La charge, en ligne droite.
const BOAR_CHARGE_SPEED := 400.0
const BOAR_CHARGE_TIME := 0.75
## Ce que coûte sa charge au héros (en souffles), et son recul.
const BOAR_CHARGE_DAMAGE := 1
const BOAR_CHARGE_KNOCKBACK := 420.0
## Après la charge, il souffle : c'est le moment de frapper.
const BOAR_RECOVER_TIME := 1.0
## Touché (hors charge), il recule et ne répond plus pendant ce temps.
const BOAR_HURT_TIME := 0.32
## Déséquilibré par une parade parfaite, ou étourdi contre un arbre : il ne bouge plus.
const BOAR_STAGGER_TIME := 1.3
const BOAR_DAZE_TIME := 1.8
## En fuite, il court plus vite qu'en charge... et disparaît dans les fourrés.
const BOAR_FLEE_SPEED := 300.0
const BOAR_FLEE_TIME := 1.6
## Il revient dans son coin après ce temps, quand le héros n'est pas tout près.
const BOAR_RETURN_TIME := 25.0
const BOAR_RETURN_DISTANCE := 400.0

# --- Les esprits (l'angatra, les lolo) ------------------------------------------------------
# On ne les frappe pas : le bâton les traverse. Parer leur coup les calme (leur agitation
# baisse) ; calmés, l'angatra attend une offrande, une lolo s'en va en papillon de nuit.

## Ce que la garde retire à leur agitation : un coup arrêté, une parade au bon moment.
const SPIRIT_GUARD_CALM := 1
const SPIRIT_PARRY_CALM := 2

## L'angatra, esprit errant : son agitation au départ.
const ANGATRA_UNREST := 3
## Il remarque le héros à cette distance, et l'abandonne au-delà de celle-ci (de son coin).
const ANGATRA_NOTICE_RADIUS := 280.0
const ANGATRA_GIVE_UP_RADIUS := 560.0
## Il flotte autour de son coin, puis se tient à distance du héros pour souffler.
const ANGATRA_DRIFT_RADIUS := 60.0
const ANGATRA_DRIFT_SPEED := 30.0
const ANGATRA_FLOAT_SPEED := 75.0
const ANGATRA_KEEP_DISTANCE := 170.0
## Il se gonfle (sa préparation), souffle, puis reprend son souffle.
const ANGATRA_TELEGRAPH_TIME := 0.6
const ANGATRA_RECOVER_TIME := 1.5
## Son souffle de brume froide : sa vitesse, sa portée (en secondes), ce qu'il coûte.
const ANGATRA_MIST_SPEED := 200.0
const ANGATRA_MIST_TIME := 1.6
const ANGATRA_MIST_DAMAGE := 1
const ANGATRA_MIST_KNOCKBACK := 140.0
## Calmé, il attend une offrande. Sans offrande pendant ce temps, il s'agite de nouveau.
const ANGATRA_WAIT_TIME := 12.0

## Les lolo, petites lueurs : combien dans un groupe, et la taille de leur ronde.
const LOLO_COUNT := 4
const LOLO_ORBIT_RADIUS := 46.0
const LOLO_ORBIT_SPEED := 1.6
## Elles remarquent le héros à cette distance.
const LOLO_NOTICE_RADIUS := 240.0
const LOLO_GIVE_UP_RADIUS := 520.0
## Elles tournent autour du héros, puis l'une après l'autre grossit (sa préparation) et fonce.
const LOLO_CIRCLE_RADIUS := 110.0
const LOLO_TELEGRAPH_TIME := 0.45
const LOLO_DASH_SPEED := 330.0
const LOLO_DASH_TIME := 0.4
const LOLO_DAMAGE := 1
const LOLO_KNOCKBACK := 120.0
## Le temps entre deux élans d'une même lolo (un peu de hasard s'y ajoute).
const LOLO_REST_TIME := 2.2

# --- Les pilleurs de tombeaux (au bâton, à la fronde) ----------------------------------------
# Des humains : on les met hors de combat, jamais à mort. À bout de courage, ils se rendent (à
# genoux) : le héros a un moment pour les ligoter (E), sinon ils s'enfuient.

const RAIDER_COURAGE := 5
const RAIDER_NOTICE_RADIUS := 260.0
const RAIDER_GIVE_UP_RADIUS := 620.0
const RAIDER_ROAM_RADIUS := 50.0
const RAIDER_ROAM_SPEED := 30.0
const RAIDER_ALERT_TIME := 0.5
const RAIDER_RUN_SPEED := 115.0
## Au bâton, il frappe de tout près ; à la fronde, il garde ses distances.
const RAIDER_STAFF_REACH := 58.0
const RAIDER_SLING_DISTANCE := 230.0
## Sa préparation (le bâton levé, la fronde qui tourne).
const RAIDER_TELEGRAPH_TIME := 0.55
const RAIDER_STAFF_DAMAGE := 1
const RAIDER_STAFF_KNOCKBACK := 260.0
## Le petit pas en avant pendant le coup de bâton.
const RAIDER_STAFF_LUNGE := 90.0
const RAIDER_STONE_SPEED := 330.0
const RAIDER_STONE_DAMAGE := 1
const RAIDER_STONE_KNOCKBACK := 120.0
const RAIDER_RECOVER_TIME := 0.9
const RAIDER_HURT_TIME := 0.3
## Paré au bon moment, il est déséquilibré.
const RAIDER_STAGGER_TIME := 1.2
## À genoux : le temps qu'a le héros pour le ligoter avant qu'il s'enfuie.
const RAIDER_SURRENDER_TIME := 7.0
const RAIDER_FLEE_SPEED := 260.0
const RAIDER_FLEE_TIME := 1.4

# --- Le kalanoro ----------------------------------------------------------------------------
# Trop vif pour le bâton : il lance ses graines de loin, chipe ce que le héros a en main, et
# file se cacher dans un buisson. Le trouver (E sur le bon buisson) le fait fuir.

const KALANORO_NOTICE_RADIUS := 260.0
const KALANORO_GIVE_UP_RADIUS := 640.0
const KALANORO_ROAM_RADIUS := 60.0
const KALANORO_ROAM_SPEED := 40.0
const KALANORO_RUN_SPEED := 210.0
## Il lance ses graines de cette distance.
const KALANORO_KEEP_DISTANCE := 190.0
## Plus près que ça, il chipe ce que le héros a en main, ou détale.
const KALANORO_TOO_CLOSE := 70.0
const KALANORO_TELEGRAPH_TIME := 0.45
const KALANORO_SEED_SPEED := 260.0
const KALANORO_SEED_DAMAGE := 1
const KALANORO_SEED_KNOCKBACK := 80.0
## Trois graines en éventail, écartées de cet angle (en degrés).
const KALANORO_SEED_SPREAD := 14.0
## Le nombre de volées avant d'aller se cacher.
const KALANORO_VOLLEYS := 2
## Caché trop longtemps sans être trouvé, il ressort ailleurs.
const KALANORO_HIDE_TIME := 14.0
## Le buisson où il se cache remue plus vite que les autres (l'indice).
const KALANORO_BUSH_SHAKE := 3.0

# --- Le lalomena (mini-boss de la berge, la nuit) -------------------------------------------

const LALOMENA_COURAGE := 14
const LALOMENA_NOTICE_RADIUS := 320.0
const LALOMENA_GIVE_UP_RADIUS := 760.0
const LALOMENA_ROAM_RADIUS := 60.0
const LALOMENA_ROAM_SPEED := 30.0
const LALOMENA_WALK_SPEED := 70.0
## Plus près que ça, il charge ; plus loin, il lance une vague.
const LALOMENA_CHARGE_DISTANCE := 210.0
const LALOMENA_TELEGRAPH_TIME := 0.8
const LALOMENA_CHARGE_SPEED := 360.0
const LALOMENA_CHARGE_TIME := 0.6
const LALOMENA_CHARGE_DAMAGE := 2
const LALOMENA_CHARGE_KNOCKBACK := 460.0
## La vague ne se pare pas : il faut l'esquiver (trois vagues en éventail).
const LALOMENA_WAVE_SPEED := 190.0
const LALOMENA_WAVE_TIME := 2.2
const LALOMENA_WAVE_SPREAD := 22.0
const LALOMENA_WAVE_DAMAGE := 1
const LALOMENA_WAVE_KNOCKBACK := 260.0
const LALOMENA_RECOVER_TIME := 1.3
const LALOMENA_HURT_TIME := 0.25
const LALOMENA_STAGGER_TIME := 1.6
## Les coups le font peu reculer : il est lourd.
const LALOMENA_WEIGHT := 0.35
const LALOMENA_FLEE_TIME := 1.6

# --- Le songomby (le boss, après le jugement) -----------------------------------------------
# Trois attaques, chacune annoncée : la charge (de loin), le nuage qui gratte (à mi-distance),
# le piétinement (de près : son onde ne se pare pas). Si la région est en colère (tody haut),
# il entre à mi-courage dans une seconde phase, plus vive. À bout de courage, il se calme si le
# monde est en paix ; sinon il s'enfuit, toujours en colère.

const SONGOMBY_COURAGE := 24
const SONGOMBY_NOTICE_RADIUS := 360.0
const SONGOMBY_GIVE_UP_RADIUS := 900.0
const SONGOMBY_WALK_SPEED := 80.0
const SONGOMBY_CHARGE_DISTANCE := 260.0
const SONGOMBY_STOMP_DISTANCE := 110.0
const SONGOMBY_CHARGE_SPEED := 420.0
const SONGOMBY_CHARGE_TIME := 0.9
const SONGOMBY_CHARGE_DAMAGE := 2
const SONGOMBY_CHARGE_KNOCKBACK := 520.0
const SONGOMBY_CLOUD_SPEED := 120.0
const SONGOMBY_CLOUD_TIME := 2.6
const SONGOMBY_CLOUD_DAMAGE := 1
const SONGOMBY_CLOUD_KNOCKBACK := 100.0
const SONGOMBY_STOMP_TIME := 0.6
const SONGOMBY_STOMP_GROW := 3.0
const SONGOMBY_STOMP_DAMAGE := 2
const SONGOMBY_STOMP_KNOCKBACK := 380.0
const SONGOMBY_RECOVER_TIME := 1.2
const SONGOMBY_HURT_TIME := 0.2
const SONGOMBY_STAGGER_TIME := 1.8
const SONGOMBY_WEIGHT := 0.25
## Le palier de tody (TodyRules.Tier) à partir duquel il entre dans sa seconde phase.
const SONGOMBY_PHASE2_TIER := TodyRules.Tier.ANCESTORS_GAZE
## En seconde phase, tout va plus vite.
const SONGOMBY_PHASE2_SPEED := 1.3
const SONGOMBY_FLEE_SPEED := 300.0
const SONGOMBY_FLEE_TIME := 1.8
