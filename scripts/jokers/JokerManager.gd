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


static func apply_jokers(score_result: Dictionary, cards: Array, jokers: Array, context: Dictionary = {}) -> Dictionary:
	var result := score_result.duplicate(true)
	var chips := int(result["chips"])
	var mult := float(result["mult"])
	var messages: Array[String] = []
	var triggers: Array = []

	for joker in jokers:
		match joker.effect_type:
			"flat_chips":
				chips += joker.chips
				_record_trigger(joker, "%s +%d 筹码" % [joker.title, joker.chips], messages, triggers)
			"flat_mult":
				mult += joker.mult
				_record_trigger(joker, "%s +%d 倍率" % [joker.title, joker.mult], messages, triggers)
			"hand_chips":
				if result["hand_name"] == joker.hand_name:
					chips += joker.chips
					_record_trigger(joker, "%s +%d 筹码" % [joker.title, joker.chips], messages, triggers)
			"hand_mult_factor":
				if result["hand_name"] == joker.hand_name:
					mult *= joker.mult_factor
					_record_trigger(joker, "%s 倍率 x%.1f" % [joker.title, joker.mult_factor], messages, triggers)
			"suit_chips":
				var suit_hits := 0
				for card in cards:
					if card.suit == joker.suit:
						suit_hits += 1
				if suit_hits > 0:
					var suit_bonus: int = suit_hits * joker.chips
					chips += suit_bonus
					_record_trigger(joker, "%s +%d 筹码" % [joker.title, suit_bonus], messages, triggers)
			"even_rank_mult":
				var even_hits := 0
				for card in cards:
					if card.rank % 2 == 0:
						even_hits += 1
				if even_hits > 0:
					var even_bonus: int = even_hits * joker.mult
					mult += even_bonus
					_record_trigger(joker, "%s +%d 倍率" % [joker.title, even_bonus], messages, triggers)
			"first_hand_chips":
				if bool(context.get("is_first_hand", false)):
					chips += joker.chips
					_record_trigger(joker, "%s +%d 筹码" % [joker.title, joker.chips], messages, triggers)
			"last_hand_mult":
				if bool(context.get("is_last_hand", false)):
					mult += joker.mult
					_record_trigger(joker, "%s +%d 倍率" % [joker.title, joker.mult], messages, triggers)
			"discard_next_mult":
				pass
			"suit_chance_chips":
				var hits := 0
				for card in cards:
					if card.suit == joker.suit and randf() <= joker.chance:
						hits += 1
				if hits > 0:
					var bonus: int = hits * joker.chips
					chips += bonus
					_record_trigger(joker, "%s +%d 筹码" % [joker.title, bonus], messages, triggers)
			"growth_mult":
				mult += joker.mult
				_record_trigger(joker, "%s +%d 倍率" % [joker.title, joker.mult], messages, triggers)

	var discard_bonus := int(context.get("discard_bonus_mult", 0))
	if discard_bonus > 0:
		mult += discard_bonus
		messages.append("弃牌蓄力 +%d 倍率" % discard_bonus)
		for trigger in context.get("discard_bonus_triggers", []):
			triggers.append(trigger)

	result["chips"] = chips
	result["mult"] = mult
	result["score"] = int(round(chips * mult))
	result["joker_messages"] = messages
	result["joker_triggers"] = triggers
	return result


static func on_round_won(jokers: Array) -> Array[String]:
	var messages: Array[String] = []
	for joker in jokers:
		if joker.effect_type == "growth_mult":
			joker.mult += 1
			messages.append("%s 成长为 +%d 倍率" % [joker.title, joker.mult])
	return messages


static func on_discard(jokers: Array) -> Dictionary:
	var mult_bonus := 0
	var messages: Array[String] = []
	var triggers: Array = []
	for joker in jokers:
		if joker.effect_type == "discard_next_mult":
			mult_bonus += joker.mult
			_record_trigger(joker, "%s：下一手 +%d 倍率" % [joker.title, joker.mult], messages, triggers)
	return {
		"mult_bonus": mult_bonus,
		"messages": messages,
		"triggers": triggers,
	}


static func _record_trigger(joker, message: String, messages: Array[String], triggers: Array) -> void:
	messages.append(message)
	triggers.append({
		"id": joker.id,
		"title": joker.title,
		"message": message,
	})
