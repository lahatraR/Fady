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
## Le panneau de dialogue (lot 7), prêté lui aussi par le Prologue. Null : les conversations
## sont passées (ce qu'elles changent, l'argent, la famille retrouvée, a lieu quand même).
var dialogue: DialoguePanel

var _finished := false
## Les parents retrouvés pendant la conversation en cours : le message les nomme quand elle
## finit (un message en haut pendant qu'on lit le dialogue, ce serait deux choses à lire).
var _found_names := PackedStringArray()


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


## Une conversation dans le panneau de dialogue : des répliques de GameText ({"who", "mood",
## "say", "gloss", "do"}), chacune avec le visage de celui qui parle. On attend que le
## joueur les ait lues.
##
## answers : ce que le héros peut répondre après la dernière ({"text", "reply"}) ; la
## réplique qui suit sa réponse est dite aussi. Renvoie le rang de la réponse, ou -1.
## Le panneau reste ouvert (une autre conversation peut suivre) : end_conversation() le ferme.
func converse(lines: Array, answers: Array = []) -> int:
	var texts: Array[String] = []
	for answer: Dictionary in answers:
		texts.append(str(answer["text"]))
	var choice := -1
	for index: int in lines.size():
		if dialogue == null or is_stopped():
			return -1
		var line := lines[index] as Dictionary
		var choices: Array[String] = []
		if index == lines.size() - 1:
			choices = texts
		_on_line_spoken(str(line.get("who", "")))
		choice = await dialogue.say_line(line, choices)
	if choice >= 0 and not is_stopped():
		var reply := (answers[choice] as Dictionary)["reply"] as Dictionary
		_on_line_spoken(str(reply.get("who", "")))
		await dialogue.say_line(reply)
	return choice


## La conversation est finie : le panneau de dialogue s'en va, et le message dit qui l'on a
## retrouvé.
func end_conversation() -> void:
	if dialogue != null:
		dialogue.close()
	if not _found_names.is_empty():
		notify(GameText.FAMILY_FOUND % ", ".join(_found_names))
		_found_names.clear()


## Le héros a retrouvé ces parents (clés de GameText.PEOPLE), juste avant de leur parler :
## l'arbre « La famille » se remplit tout de suite, et un message le dit à la fin de la
## conversation (end_conversation). Ceux déjà retrouvés ne comptent pas deux fois.
func find_relatives(keys: Array[String]) -> void:
	for key: String in keys:
		if not Campaign.has_found(key):
			Campaign.find_relative(key)
			_found_names.append(GameText.person(key))


## Quelqu'un parle dans le panneau de dialogue (who : sa clé, par exemple « aunt_lalao »).
## À remplacer pour qu'on le voie parler dans le décor.
func _on_line_spoken(_who: String) -> void:
	pass


## Attend quelques secondes de jeu (le temps s'arrête pendant la pause).
func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout


## « Ton but » : ce qu'il y a à faire maintenant dans ce tableau (vide : plus rien). Un
## tableau où l'on joue montre aussi où aller (target, voir PlaceTableau).
func set_goal(text: String, _target: Node2D = null, _height := GoalMarker.HEAD) -> void:
	if prologue != null and not is_stopped():
		prologue.set_goal(text)


## Un petit message en haut de l'écran (« Tu as ton billet »).
func notify(text: String) -> void:
	if prologue != null and not is_stopped():
		prologue.notify(text)
