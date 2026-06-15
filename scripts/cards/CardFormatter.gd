extends RefCounted
class_name CardFormatter


static func face_text(card_data) -> String:
	var rank := CardData.rank_name(card_data.rank)
	var suit := suit_symbol(card_data.suit)
	return "%s %s\n\n%s\n\n%s %s" % [rank, suit, suit, suit, rank]


static func compact_text(card_data) -> String:
	return "%s%s" % [CardData.rank_name(card_data.rank), suit_symbol(card_data.suit)]


static func tooltip_text(card_data) -> String:
	return "%s%s：牌面筹码 %d" % [
		suit_name_cn(card_data.suit),
		CardData.rank_name(card_data.rank),
		card_data.score_value(),
	]


static func suit_symbol(suit: int) -> String:
	match suit:
		CardData.Suit.HEARTS:
			return "♥"
		CardData.Suit.DIAMONDS:
			return "♦"
		CardData.Suit.CLUBS:
			return "♣"
		CardData.Suit.SPADES:
			return "♠"
		_:
			return "?"


static func suit_name_cn(suit: int) -> String:
	match suit:
		CardData.Suit.HEARTS:
			return "红心"
		CardData.Suit.DIAMONDS:
			return "方块"
		CardData.Suit.CLUBS:
			return "梅花"
		CardData.Suit.SPADES:
			return "黑桃"
		_:
			return "未知花色"
