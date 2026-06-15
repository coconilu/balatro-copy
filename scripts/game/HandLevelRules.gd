extends RefCounted
class_name HandLevelRules

const MAX_LEVEL := 5
const CHIPS_STEP := 10
const MULT_STEP := 1
const UPGRADE_HAND_NAMES := [
	"High Card",
	"Pair",
	"Two Pair",
	"Three of a Kind",
	"Straight",
	"Flush",
	"Full House",
	"Four of a Kind",
	"Straight Flush",
]


static func fresh_levels() -> Dictionary:
	var levels := {}
	for hand_name in UPGRADE_HAND_NAMES:
		levels[hand_name] = 1
	return levels


static func upgrade_price(hand_levels: Dictionary, hand_name: String) -> int:
	return 3 + int(hand_levels.get(hand_name, 1)) * 2


static func can_upgrade(hand_levels: Dictionary, hand_name: String) -> bool:
	return int(hand_levels.get(hand_name, 1)) < MAX_LEVEL


static func random_upgrade_offer(hand_levels: Dictionary) -> Dictionary:
	var candidates: Array[String] = []
	for hand_name in UPGRADE_HAND_NAMES:
		if can_upgrade(hand_levels, hand_name):
			candidates.append(hand_name)
	if candidates.is_empty():
		return {}

	var hand_name: String = candidates.pick_random()
	var next_level := int(hand_levels.get(hand_name, 1)) + 1
	return {
		"kind": "upgrade",
		"hand_name": hand_name,
		"title": "升级 %s" % display_name(hand_name),
		"description": "升至 Lv.%d：该牌型永久 +%d 筹码、+%d 倍率。" % [next_level, CHIPS_STEP, MULT_STEP],
		"price": upgrade_price(hand_levels, hand_name),
		"effect_type": "upgrade",
	}


static func display_name(hand_name: String) -> String:
	match hand_name:
		"High Card":
			return "高牌"
		"Pair":
			return "一对"
		"Two Pair":
			return "两对"
		"Three of a Kind":
			return "三条"
		"Straight":
			return "顺子"
		"Flush":
			return "同花"
		"Full House":
			return "葫芦"
		"Four of a Kind":
			return "四条"
		"Straight Flush":
			return "同花顺"
		"No Hand":
			return "未选择"
		_:
			return hand_name


static func label_with_level(score_result: Dictionary, hand_levels: Dictionary) -> String:
	var hand_name := str(score_result.get("hand_name", "No Hand"))
	var level := int(score_result.get("hand_level", hand_levels.get(hand_name, 1)))
	if hand_name == "No Hand":
		return display_name(hand_name)
	return "%s Lv.%d" % [display_name(hand_name), level]
