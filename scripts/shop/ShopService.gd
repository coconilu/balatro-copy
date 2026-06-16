extends RefCounted
class_name ShopService

const REFRESH_COST := 2
const JOKER_OFFER_COUNT := 1
const MAX_OFFER_COUNT := 3
const MIN_DECK_SIZE_FOR_REMOVE := 20
const CardDataScript := preload("res://scripts/cards/CardData.gd")
const HandLevelRulesScript := preload("res://scripts/game/HandLevelRules.gd")
const JokerFormatterScript := preload("res://scripts/jokers/JokerFormatter.gd")
const JokerManagerScript := preload("res://scripts/jokers/JokerManager.gd")


static func generate_offers(owned_jokers: Array, hand_levels: Dictionary, deck_cards: Array = []) -> Array:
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

	offers.append(_random_deck_offer(deck_cards))
	offers.shuffle()
	return offers


static func make_deck_add_offer() -> Dictionary:
	var card := CardDataScript.new()
	card.suit = randi_range(0, 3)
	card.rank = randi_range(2, 14)
	card.bonus_chips = [5, 10, 15].pick_random()
	card.bonus_mult = [0, 1, 2].pick_random()
	return {
		"kind": "deck_add",
		"title": "补充包",
		"description": "向本局牌组加入 1 张强化牌。",
		"price": 3,
		"card": card,
	}


static func make_deck_remove_offer() -> Dictionary:
	return {
		"kind": "deck_remove",
		"title": "删牌服务",
		"description": "从本局牌组中移除 1 张随机低点数牌。",
		"price": 2,
	}


static func make_deck_copy_offer() -> Dictionary:
	return {
		"kind": "deck_copy",
		"title": "复制牌",
		"description": "复制本局牌组中的 1 张随机牌。",
		"price": 4,
	}


static func _random_deck_offer(deck_cards: Array) -> Dictionary:
	var options := [make_deck_add_offer(), make_deck_copy_offer()]
	if deck_cards.size() > MIN_DECK_SIZE_FOR_REMOVE:
		options.append(make_deck_remove_offer())
	return options.pick_random()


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
	if _is_deck_offer(offer):
		if offer.get("kind", "") == "deck_add":
			return "加入强化牌"
		if offer.get("kind", "") == "deck_remove":
			return "精简牌组"
		if offer.get("kind", "") == "deck_copy":
			return "复制现有牌"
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
	if _is_deck_offer(offer):
		return "牌组构筑"
	return "特殊"


static func offer_type_color(offer: Dictionary) -> Color:
	if offer.get("kind", "") == "upgrade":
		return Color(0.18, 0.70, 0.46)
	if offer.get("kind", "") == "joker":
		return JokerFormatterScript.type_color(offer["joker"].effect_type)
	if _is_deck_offer(offer):
		return Color(0.82, 0.46, 0.16)
	return Color(0.42, 0.58, 0.48)


static func can_buy_offer(offer: Dictionary, money: int, owned_joker_count: int, hand_levels: Dictionary, deck_cards: Array = []) -> bool:
	if money < offer_price(offer):
		return false
	if offer.get("kind", "") == "joker":
		return owned_joker_count < JokerManagerScript.MAX_JOKERS
	if offer.get("kind", "") == "upgrade":
		var hand_name := str(offer.get("hand_name", ""))
		return HandLevelRulesScript.can_upgrade(hand_levels, hand_name)
	if offer.get("kind", "") == "deck_remove":
		return deck_cards.size() > MIN_DECK_SIZE_FOR_REMOVE
	if offer.get("kind", "") == "deck_copy":
		return not deck_cards.is_empty()
	if offer.get("kind", "") == "deck_add":
		return true
	return false


static func block_reason(offer: Dictionary, money: int, owned_joker_count: int, hand_levels: Dictionary, deck_cards: Array = []) -> String:
	if money < offer_price(offer):
		return "金币不足"
	if offer.get("kind", "") == "joker" and owned_joker_count >= JokerManagerScript.MAX_JOKERS:
		return "槽位满"
	if offer.get("kind", "") == "upgrade":
		return "已满级"
	if offer.get("kind", "") == "deck_remove" and deck_cards.size() <= MIN_DECK_SIZE_FOR_REMOVE:
		return "牌组太薄"
	if offer.get("kind", "") == "deck_copy" and deck_cards.is_empty():
		return "无牌可复制"
	return "不可买"


static func _is_deck_offer(offer: Dictionary) -> bool:
	return str(offer.get("kind", "")).begins_with("deck_")
