extends RefCounted
class_name ShopService

const REFRESH_COST := 2
const JOKER_OFFER_COUNT := 2
const HandLevelRulesScript := preload("res://scripts/game/HandLevelRules.gd")
const JokerFormatterScript := preload("res://scripts/jokers/JokerFormatter.gd")
const JokerManagerScript := preload("res://scripts/jokers/JokerManager.gd")


static func generate_offers(owned_jokers: Array, hand_levels: Dictionary) -> Array:
	var offers: Array = []
	var joker_candidates := JokerManagerScript.get_shop_offers(JOKER_OFFER_COUNT + 1, owned_jokers)
	var joker_count: int = min(JOKER_OFFER_COUNT, joker_candidates.size())
	for index in range(joker_count):
		offers.append({
			"kind": "joker",
			"joker": joker_candidates[index],
		})

	var upgrade_offer := HandLevelRulesScript.random_upgrade_offer(hand_levels)
	if not upgrade_offer.is_empty():
		offers.append(upgrade_offer)
	elif joker_candidates.size() > joker_count:
		offers.append({
			"kind": "joker",
			"joker": joker_candidates[joker_count],
		})

	offers.shuffle()
	return offers


static func offer_title(offer: Dictionary) -> String:
	if offer.get("kind", "") == "joker":
		return offer["joker"].title
	return str(offer.get("title", "未知商品"))


static func offer_description(offer: Dictionary) -> String:
	if offer.get("kind", "") == "joker":
		return offer["joker"].description
	return str(offer.get("description", ""))


static func offer_meta_line(offer: Dictionary, owned_joker_count: int, hand_levels: Dictionary) -> String:
	if offer.get("kind", "") == "joker":
		return "买入后加入槽位 %d/%d" % [owned_joker_count + 1, JokerManagerScript.MAX_JOKERS]
	if offer.get("kind", "") == "upgrade":
		var hand_name := str(offer.get("hand_name", ""))
		var current_level := int(hand_levels.get(hand_name, 1))
		return "Lv.%d → Lv.%d" % [current_level, min(current_level + 1, HandLevelRulesScript.MAX_LEVEL)]
	return ""


static func offer_price(offer: Dictionary) -> int:
	if offer.get("kind", "") == "joker":
		return int(offer["joker"].price)
	return int(offer.get("price", 0))


static func offer_type_label(offer: Dictionary) -> String:
	if offer.get("kind", "") == "upgrade":
		return "牌型升级"
	if offer.get("kind", "") == "joker":
		var joker = offer["joker"]
		return "%s · %s" % [joker.rarity, JokerFormatterScript.type_label(joker.effect_type)]
	return "特殊"


static func offer_type_color(offer: Dictionary) -> Color:
	if offer.get("kind", "") == "upgrade":
		return Color(0.18, 0.70, 0.46)
	if offer.get("kind", "") == "joker":
		return JokerFormatterScript.type_color(offer["joker"].effect_type)
	return Color(0.42, 0.58, 0.48)


static func can_buy_offer(offer: Dictionary, money: int, owned_joker_count: int, hand_levels: Dictionary) -> bool:
	if money < offer_price(offer):
		return false
	if offer.get("kind", "") == "joker":
		return owned_joker_count < JokerManagerScript.MAX_JOKERS
	if offer.get("kind", "") == "upgrade":
		var hand_name := str(offer.get("hand_name", ""))
		return HandLevelRulesScript.can_upgrade(hand_levels, hand_name)
	return false


static func block_reason(offer: Dictionary, money: int, owned_joker_count: int, hand_levels: Dictionary) -> String:
	if money < offer_price(offer):
		return "金币不足"
	if offer.get("kind", "") == "joker" and owned_joker_count >= JokerManagerScript.MAX_JOKERS:
		return "槽位满"
	if offer.get("kind", "") == "upgrade":
		return "已满级"
	return "不可买"
