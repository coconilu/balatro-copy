extends Resource
class_name CardData

enum Suit { HEARTS, DIAMONDS, CLUBS, SPADES }

var suit: int = Suit.HEARTS
var rank: int = 2


func display_name() -> String:
	return "%s%s" % [rank_name(rank), suit_symbol(suit)]


func score_value() -> int:
	if rank == 14:
		return 11
	return min(rank, 10)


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
