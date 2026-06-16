extends RefCounted
class_name ScoreManager

const HandEvaluatorScript := preload("res://scripts/poker/HandEvaluator.gd")
const HandLevelRulesScript := preload("res://scripts/game/HandLevelRules.gd")
const JokerManagerScript := preload("res://scripts/jokers/JokerManager.gd")


static func calculate_hand_score(cards: Array, jokers: Array = [], context: Dictionary = {}) -> Dictionary:
	var hand_result := HandEvaluatorScript.evaluate(cards)
	var card_chips := 0
	var card_bonus_mult := 0
	for card in cards:
		card_chips += card.score_value()
		card_bonus_mult += card.mult_value()

	var base_chips := int(hand_result["chips"])
	var base_mult := int(hand_result["mult"])
	var hand_levels: Dictionary = context.get("hand_levels", {})
	var hand_level := int(hand_levels.get(hand_result["name"], 1))
	var level_bonus_chips: int = max(hand_level - 1, 0) * HandLevelRulesScript.CHIPS_STEP
	var level_bonus_mult: int = max(hand_level - 1, 0) * HandLevelRulesScript.MULT_STEP
	base_chips += level_bonus_chips
	var mult := float(base_mult + level_bonus_mult + card_bonus_mult)
	var total_chips := base_chips + card_chips
	var result := {
		"hand_name": hand_result["name"],
		"hand_level": hand_level,
		"level_bonus_chips": level_bonus_chips,
		"level_bonus_mult": level_bonus_mult,
		"card_bonus_mult": card_bonus_mult,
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
