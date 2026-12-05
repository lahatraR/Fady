class_name TicketCard
extends TimedCard
## Le billet de taxi-brousse (lot 7, cards/ticket_taxi_brousse) : il apparaît quand on
## l'achète au guichet de la gare routière.
##
## Le dessin est vierge : le nom de la coopérative, le prix et les quatre lignes (départ,
## arrivée, place, toit) sont posés ici, depuis GameText (TICKET_...). La scène a quatre
## lignes, comme le dessin : une cinquième n'aurait pas de place.

@onready var _company: Label = %Company
@onready var _price: Label = %Price
@onready var _rows: GridContainer = %Rows


func _ready() -> void:
	super()
	_company.text = GameText.TICKET_COMPANY
	assert(GameText.TICKET_ROWS.size() * 2 == _rows.get_child_count(), "Le billet a quatre lignes")
	for index: int in GameText.TICKET_ROWS.size():
		var row: Array = GameText.TICKET_ROWS[index]
		(_rows.get_child(2 * index) as Label).text = str(row[0])
		(_rows.get_child(2 * index + 1) as Label).text = str(row[1])


## Montre le billet, payé ce prix (en ariary).
func present(price: int) -> void:
	_price.text = GameText.ariary(price)
	_present()


## Le prix écrit sur le billet (pour les tests).
func price_text() -> String:
	return _price.text
