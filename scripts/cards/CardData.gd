extends Resource
class_name CardData

enum Suit { HEARTS, DIAMONDS, CLUBS, SPADES }

var suit: int = Suit.HEARTS
var rank: int = 2
var bonus_chips := 0
var bonus_mult := 0


func display_name() -> String:
	return "%s%s" % [rank_name(rank), suit_symbol(suit)]


func score_value() -> int:
	var base_value := 0
	if rank == 14:
		base_value = 11
	else:
		base_value = min(rank, 10)
	return base_value + bonus_chips


func mult_value() -> int:
	return bonus_mult


func is_red() -> bool:
	return suit == Suit.HEARTS or suit == Suit.DIAMONDS


static func rank_name(value: int) -> String:
	match value:
		11:
			return "J"
		12:
			return "Q"
		13:
			return "K"
		14:
			return "A"
		_:
			return str(value)


static func suit_symbol(value: int) -> String:
	match value:
		Suit.HEARTS:
			return "H"
		Suit.DIAMONDS:
			return "D"
		Suit.CLUBS:
			return "C"
		Suit.SPADES:
			return "S"
		_:
			return "?"


func copy():
	var script: Script = load("res://scripts/cards/CardData.gd")
	var card = script.new()
	card.suit = suit
	card.rank = rank
	card.bonus_chips = bonus_chips
	card.bonus_mult = bonus_mult
	return card
