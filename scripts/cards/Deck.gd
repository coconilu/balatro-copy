extends RefCounted
class_name Deck

const CardDataScript := preload("res://scripts/cards/CardData.gd")

var cards: Array = []


func reset_standard() -> void:
	reset_from_cards(standard_cards())


func reset_from_cards(source_cards: Array) -> void:
	cards.clear()
	for card in source_cards:
		cards.append(card.copy())


static func standard_cards() -> Array:
	var result: Array = []
	for suit in range(4):
		for rank in range(2, 15):
			var card := CardDataScript.new()
			card.suit = suit
			card.rank = rank
			result.append(card)
	return result


func shuffle() -> void:
	cards.shuffle()


func draw(count: int) -> Array:
	var drawn: Array = []
	for i in range(count):
		if cards.is_empty():
			break
		drawn.append(cards.pop_back())
	return drawn


func remaining() -> int:
	return cards.size()
