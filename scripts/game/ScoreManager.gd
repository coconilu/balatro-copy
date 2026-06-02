extends RefCounted
class_name ScoreManager


static func calculate_hand_score(cards: Array[CardData]) -> Dictionary:
	var hand_result := HandEvaluator.evaluate(cards)
	var card_chips := 0
	for card in cards:
		card_chips += card.score_value()

	var base_chips := int(hand_result["chips"])
	var mult := int(hand_result["mult"])
	var total_chips := base_chips + card_chips
	var score := total_chips * mult

	return {
		"hand_name": hand_result["name"],
		"base_chips": base_chips,
		"card_chips": card_chips,
		"chips": total_chips,
		"mult": mult,
		"score": score,
	}
