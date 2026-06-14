extends RefCounted
class_name ScoreManager

const HandEvaluatorScript := preload("res://scripts/poker/HandEvaluator.gd")
const JokerManagerScript := preload("res://scripts/jokers/JokerManager.gd")


static func calculate_hand_score(cards: Array, jokers: Array = [], context: Dictionary = {}) -> Dictionary:
	var hand_result := HandEvaluatorScript.evaluate(cards)
	var card_chips := 0
	for card in cards:
		card_chips += card.score_value()

	var base_chips := int(hand_result["chips"])
	var mult := float(int(hand_result["mult"]))
	var total_chips := base_chips + card_chips
	var result := {
		"hand_name": hand_result["name"],
		"base_chips": base_chips,
		"card_chips": card_chips,
		"chips": total_chips,
		"mult": mult,
		"score": int(round(total_chips * mult)),
		"joker_messages": [],
		"joker_triggers": [],
	}

	if not jokers.is_empty():
		result = JokerManagerScript.apply_jokers(result, cards, jokers, context)
	return result
