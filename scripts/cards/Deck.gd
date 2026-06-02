extends RefCounted
class_name Deck

var cards: Array[CardData] = []


func reset_standard() -> void:
	cards.clear()
	for suit in range(4):
		for rank in range(2, 15):
			var card := CardData.new()
			card.suit = suit
			card.rank = rank
			cards.append(card)


func shuffle() -> void:
	cards.shuffle()


func draw(count: int) -> Array[CardData]:
	var drawn: Array[CardData] = []
	for i in range(count):
		if cards.is_empty():
			break
		drawn.append(cards.pop_back())
	return drawn


func remaining() -> int:
	return cards.size()
