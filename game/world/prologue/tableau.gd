class_name Tableau
extends Node2D
## Un tableau du prologue : un moment de l'histoire (l'appel, l'avion, Ivato...).
##
## Le Prologue pose le tableau sur la scène, le fait sortir du noir, puis appelle begin() :
## à partir de là, le tableau raconte ce qu'il a à raconter, à son rythme. Quand il a fini,
## il appelle finish(), et le Prologue passe au suivant.
##
## Un tableau ne connaît ni celui d'avant ni celui d'après : l'ordre est dans le Prologue
## (une liste de scènes, dans l'Inspecteur).

## Le tableau est terminé : on peut passer au suivant.
signal finished

## Le carton du lieu, en bas de l'écran à l'arrivée (« Aéroport d'Ivato »). Vide : pas de
## carton (les illustrations parlent d'elles-mêmes).
@export var place_title := ""
@export var place_subtitle := ""
## Le fond sonore du lieu, en boucle (le jour, la nuit), ou rien.
@export var ambience: AudioStream

## Le Prologue qui joue ce tableau : il prête son Conteur et ses messages. Null quand on
## lance le tableau tout seul (tests) : le tableau se joue alors sans Conteur.
var prologue: Prologue

var _finished := false


## Le tableau commence (il est sorti du noir). À remplacer dans chaque tableau.
func begin() -> void:
	pass


## Vrai une fois le tableau terminé.
func is_finished() -> bool:
	return _finished


## Vrai si le Prologue a arrêté ce tableau (on a passé le prologue) : ce qui était en cours
## peut se terminer, mais en silence.
func is_stopped() -> bool:
	return process_mode == Node.PROCESS_MODE_DISABLED


## Le tableau est terminé.
func finish() -> void:
	if _finished:
		return
	_finished = true
	finished.emit()


## Le Conteur raconte ces lignes ; on attend qu'il ait fini (await tell(...)).
func tell(lines: Array[String], title: String = "", subtitle: String = "") -> void:
	# Un tableau arrêté (le prologue a été passé) ne fait plus parler le Conteur.
	if prologue == null or lines.is_empty() or is_stopped():
		return
	prologue.narrator.tell(lines, title, subtitle)
	await prologue.narrator.finished


## Attend quelques secondes de jeu (le temps s'arrête pendant la pause).
func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout


## Un petit message en haut de l'écran (« Tu as ton billet »).
func notify(text: String) -> void:
	if prologue != null and not is_stopped():
		prologue.notify(text)
