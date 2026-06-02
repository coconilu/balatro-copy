extends RefCounted
class_name JokerManager

const MAX_JOKERS := 5
const JokerDataScript := preload("res://scripts/jokers/JokerData.gd")


static func get_shop_offers(count: int, owned_jokers: Array) -> Array:
	var owned_ids := {}
	for joker in owned_jokers:
		owned_ids[joker.id] = true

	var candidates := JokerDataScript.catalog()
	candidates.shuffle()

	var offers: Array = []
	for candidate in candidates:
		if not owned_ids.has(candidate.id):
			offers.append(candidate)
		if offers.size() >= count:
			break
	return offers


static func apply_jokers(score_result: Dictionary, cards: Array, jokers: Array) -> Dictionary:
	var result := score_result.duplicate(true)
	var chips := int(result["chips"])
	var mult := float(result["mult"])
	var messages: Array[String] = []

	for joker in jokers:
		match joker.effect_type:
			"flat_chips":
				chips += joker.chips
				messages.append("%s +%d chips" % [joker.title, joker.chips])
			"flat_mult":
				mult += joker.mult
				messages.append("%s +%d mult" % [joker.title, joker.mult])
			"hand_chips":
				if result["hand_name"] == joker.hand_name:
					chips += joker.chips
					messages.append("%s +%d chips" % [joker.title, joker.chips])
			"hand_mult_factor":
				if result["hand_name"] == joker.hand_name:
					mult *= joker.mult_factor
					messages.append("%s x%.1f mult" % [joker.title, joker.mult_factor])
			"suit_chance_chips":
				var hits := 0
				for card in cards:
					if card.suit == joker.suit and randf() <= joker.chance:
						hits += 1
				if hits > 0:
					var bonus: int = hits * joker.chips
					chips += bonus
					messages.append("%s +%d chips" % [joker.title, bonus])
			"growth_mult":
				mult += joker.mult
				messages.append("%s +%d mult" % [joker.title, joker.mult])

	result["chips"] = chips
	result["mult"] = mult
	result["score"] = int(round(chips * mult))
	result["joker_messages"] = messages
	return result


static func on_round_won(jokers: Array) -> Array[String]:
	var messages: Array[String] = []
	for joker in jokers:
		if joker.effect_type == "growth_mult":
			joker.mult += 1
			messages.append("%s grew to +%d mult" % [joker.title, joker.mult])
	return messages
