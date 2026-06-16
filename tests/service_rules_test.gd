extends SceneTree

const CardDataScript := preload("res://scripts/cards/CardData.gd")
const CardFormatterScript := preload("res://scripts/cards/CardFormatter.gd")
const DeckScript := preload("res://scripts/cards/Deck.gd")
const HandLevelRulesScript := preload("res://scripts/game/HandLevelRules.gd")
const NumberFormatterScript := preload("res://scripts/game/NumberFormatter.gd")
const RoundRulesScript := preload("res://scripts/game/RoundRules.gd")
const ScoreManagerScript := preload("res://scripts/game/ScoreManager.gd")
const JokerDataScript := preload("res://scripts/jokers/JokerData.gd")
const JokerFormatterScript := preload("res://scripts/jokers/JokerFormatter.gd")
const JokerManagerScript := preload("res://scripts/jokers/JokerManager.gd")
const ShopServiceScript := preload("res://scripts/shop/ShopService.gd")

var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_expect_round_rules()
	_expect_hand_level_rules()
	_expect_formatters()
	_expect_deck_card_modifiers()
	_expect_joker_catalog_depth()
	_expect_joker_art_paths()
	_expect_shop_service()
	_expect_score_manager_uses_hand_rules()
	_expect_game_has_no_forwarding_wrappers()

	if failures.is_empty():
		print("CODEX_SERVICE_RULES_TEST PASS")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _expect_round_rules() -> void:
	_expect(RoundRulesScript.STARTING_ROUND == 1, "starting round is centralized in RoundRules")
	_expect(RoundRulesScript.STARTING_MONEY == 4, "starting money is centralized in RoundRules")
	_expect(RoundRulesScript.MAX_ROUNDS == 8, "max rounds is centralized in RoundRules")
	_expect(RoundRulesScript.HANDS_PER_ROUND == 4, "hands per round is centralized in RoundRules")
	_expect(RoundRulesScript.DISCARDS_PER_ROUND == 3, "discards per round is centralized in RoundRules")
	_expect(RoundRulesScript.target_for_round(1) == 300, "round 1 target is configured in RoundRules")
	_expect(RoundRulesScript.target_for_round(2) == 450, "round 2 target is configured in RoundRules")
	_expect(RoundRulesScript.target_for_round(9) > RoundRulesScript.target_for_round(8), "round targets scale after configured curve")
	_expect(RoundRulesScript.reward_for_hands_left(4) == 7, "round reward caps hand bonus at 3")
	_expect(RoundRulesScript.reward_for_hands_left(1) == 5, "round reward includes remaining hand bonus")
	_expect(RoundRulesScript.is_first_hand(RoundRulesScript.HANDS_PER_ROUND), "first-hand scoring check is centralized")
	_expect(not RoundRulesScript.is_first_hand(RoundRulesScript.HANDS_PER_ROUND - 1), "first-hand scoring check rejects later hands")
	_expect(RoundRulesScript.is_last_hand(1), "last-hand scoring check is centralized")
	_expect(not RoundRulesScript.is_last_hand(2), "last-hand scoring check rejects earlier hands")


func _expect_hand_level_rules() -> void:
	var levels := HandLevelRulesScript.fresh_levels()
	_expect(levels.size() == HandLevelRulesScript.UPGRADE_HAND_NAMES.size(), "fresh hand levels include every upgrade hand")
	_expect(int(levels.get("Pair", 0)) == 1, "fresh hand levels start at 1")
	_expect(HandLevelRulesScript.can_upgrade(levels, "Pair"), "level 1 hands can upgrade")
	levels["Pair"] = HandLevelRulesScript.MAX_LEVEL
	_expect(not HandLevelRulesScript.can_upgrade(levels, "Pair"), "max level hands cannot upgrade")
	_expect(HandLevelRulesScript.upgrade_price({"Pair": 1}, "Pair") == 5, "upgrade price uses current level")
	_expect(HandLevelRulesScript.display_name("Straight Flush") == "同花顺", "hand display name is centralized")
	_expect(HandLevelRulesScript.label_with_level({"hand_name": "Pair", "hand_level": 2}, levels) == "一对 Lv.2", "hand label includes level")


func _expect_formatters() -> void:
	var card = CardDataScript.new()
	card.rank = 14
	card.suit = CardDataScript.Suit.HEARTS
	card.bonus_chips = 15
	card.bonus_mult = 2
	_expect(CardFormatterScript.compact_text(card) == "A♥", "card compact text uses formatter")
	_expect(CardFormatterScript.tooltip_text(card).contains("牌面筹码 26"), "card tooltip shows enhanced score value")
	_expect(CardFormatterScript.tooltip_text(card).contains("+2 倍率"), "card tooltip shows enhanced mult value")
	_expect(JokerFormatterScript.type_label("flat_chips") == "筹码", "joker chip type label is centralized")
	_expect(JokerFormatterScript.type_label("discard_next_mult") == "倍率", "joker mult type label is centralized")
	_expect(NumberFormatterScript.format_number(12.0) == "12", "integer-like numbers format without decimals")
	_expect(NumberFormatterScript.format_number(12.345) == "12.35", "fractional numbers format with two decimals")


func _expect_deck_card_modifiers() -> void:
	var card = CardDataScript.new()
	card.rank = 10
	card.suit = CardDataScript.Suit.SPADES
	card.bonus_chips = 5
	card.bonus_mult = 2
	_expect(card.score_value() == 15, "enhanced cards add bonus chips to score value")
	_expect(card.mult_value() == 2, "enhanced cards expose bonus mult")
	var clone = card.copy()
	_expect(clone != card, "card copy creates a new resource")
	_expect(clone.rank == card.rank and clone.suit == card.suit, "card copy keeps rank and suit")
	_expect(clone.bonus_chips == card.bonus_chips and clone.bonus_mult == card.bonus_mult, "card copy keeps enhancements")

	var standard_cards := DeckScript.standard_cards()
	_expect(standard_cards.size() == 52, "standard deck template has 52 cards")
	var deck = DeckScript.new()
	deck.reset_from_cards(standard_cards)
	_expect(deck.remaining() == 52, "deck can reset from run deck template")
	standard_cards[0].bonus_chips = 99
	var drawn := deck.draw(1)
	_expect(drawn.size() == 1, "deck draws from template copy")
	_expect(drawn[0].bonus_chips != 99, "deck reset copies template cards instead of sharing resources")


func _expect_joker_catalog_depth() -> void:
	var catalog := JokerDataScript.catalog()
	_expect(catalog.size() >= 15, "joker catalog has at least 15 jokers for content expansion")
	_expect(_find_joker_by_id("growing_interest") != null, "growth joker exists")
	_expect(_find_joker_by_id("flush_multiplier") != null, "hand multiplier joker exists")


func _expect_joker_art_paths() -> void:
	for joker in JokerDataScript.catalog():
		_expect(str(joker.art_path) != "", "joker has art path: %s" % joker.id)
		_expect(ResourceLoader.exists(joker.art_path), "joker art file exists: %s" % joker.id)
		var art := load(joker.art_path)
		_expect(art is Texture2D, "joker art loads as texture: %s" % joker.id)


func _expect_shop_service() -> void:
	var levels := HandLevelRulesScript.fresh_levels()
	var flat_joker = _find_joker_by_id("flat_chips")
	_expect(flat_joker != null, "flat chips joker exists for shop service test")
	if flat_joker == null:
		return

	var joker_offer := {
		"kind": "joker",
		"joker": flat_joker,
	}
	_expect(ShopServiceScript.offer_title(joker_offer) == flat_joker.title, "shop service formats joker title")
	_expect(ShopServiceScript.offer_type_label(joker_offer).contains("筹码"), "shop service formats joker type")
	_expect(not ShopServiceScript.can_buy_offer(joker_offer, 0, 0, levels), "shop service blocks short money")
	_expect(ShopServiceScript.block_reason(joker_offer, 0, 0, levels) == "金币不足", "shop service reports short money")
	_expect(ShopServiceScript.can_buy_offer(joker_offer, flat_joker.price, 0, levels), "shop service allows affordable joker")
	_expect(not ShopServiceScript.can_buy_offer(joker_offer, 99, JokerManagerScript.MAX_JOKERS, levels), "shop service blocks full joker slots")
	_expect(ShopServiceScript.block_reason(joker_offer, 99, JokerManagerScript.MAX_JOKERS, levels) == "槽位满", "shop service reports full slots")

	var upgrade_offer := HandLevelRulesScript.random_upgrade_offer(levels)
	_expect(not upgrade_offer.is_empty(), "hand level rules produce upgrade offer")
	_expect(ShopServiceScript.offer_type_label(upgrade_offer) == "牌型升级", "shop service formats upgrade type")
	_expect(ShopServiceScript.can_buy_offer(upgrade_offer, ShopServiceScript.offer_price(upgrade_offer), 0, levels), "shop service allows affordable upgrade")
	levels[str(upgrade_offer.get("hand_name", ""))] = HandLevelRulesScript.MAX_LEVEL
	_expect(not ShopServiceScript.can_buy_offer(upgrade_offer, 99, 0, levels), "shop service blocks max level upgrade")
	_expect(ShopServiceScript.block_reason(upgrade_offer, 99, 0, levels) == "已满级", "shop service reports max level")

	var offers := ShopServiceScript.generate_offers([], HandLevelRulesScript.fresh_levels())
	_expect(offers.size() > 0, "shop service generates offers")
	_expect(offers.size() <= ShopServiceScript.MAX_OFFER_COUNT, "shop service keeps offer count bounded")
	_expect(_find_offer_index(offers, "deck_add") >= 0 or _find_offer_index(offers, "deck_remove") >= 0 or _find_offer_index(offers, "deck_copy") >= 0, "shop includes a deck-building offer")

	var deck_cards := DeckScript.standard_cards()
	var deck_add := ShopServiceScript.make_deck_add_offer()
	_expect(ShopServiceScript.can_buy_offer(deck_add, ShopServiceScript.offer_price(deck_add), 0, levels, deck_cards), "shop service allows add-card offer")
	_expect(ShopServiceScript.offer_type_label(deck_add) == "牌组构筑", "shop service formats deck offer type")
	var deck_remove := ShopServiceScript.make_deck_remove_offer()
	_expect(ShopServiceScript.can_buy_offer(deck_remove, ShopServiceScript.offer_price(deck_remove), 0, levels, deck_cards), "shop service allows remove-card offer with enough deck cards")
	_expect(not ShopServiceScript.can_buy_offer(deck_remove, 99, 0, levels, []), "shop service blocks remove-card offer without deck cards")
	_expect(ShopServiceScript.block_reason(deck_remove, 99, 0, levels, []) == "牌组太薄", "shop service reports thin deck")


func _expect_score_manager_uses_hand_rules() -> void:
	var card = CardDataScript.new()
	card.rank = 14
	card.suit = CardDataScript.Suit.SPADES
	card.bonus_mult = 2
	var result := ScoreManagerScript.calculate_hand_score([card], [], {"hand_levels": {"High Card": 3}})
	_expect(int(result["level_bonus_chips"]) == HandLevelRulesScript.CHIPS_STEP * 2, "score manager uses hand level chip step")
	_expect(int(result["level_bonus_mult"]) == HandLevelRulesScript.MULT_STEP * 2, "score manager uses hand level mult step")
	_expect(int(result["card_bonus_mult"]) == 2, "score manager applies enhanced card bonus mult")


func _expect_game_has_no_forwarding_wrappers() -> void:
	var source := FileAccess.get_file_as_string("res://scripts/game/Game.gd")
	var forbidden := [
		"func _generate_shop_offers",
		"func _make_random_upgrade_offer",
		"func _upgrade_price",
		"func _offer_title",
		"func _offer_description",
		"func _offer_meta_line",
		"func _offer_price",
		"func _offer_type_label",
		"func _offer_type_color",
		"func _can_buy_offer",
		"func _joker_type_label",
		"func _joker_type_color",
		"func _shop_block_reason",
		"func _target_for_round",
		"func _round_reward",
		"func _format_number",
		"func _hand_name_cn",
		"func _hand_label_with_level",
		"func _card_face_text",
		"func _compact_card_text",
		"func _card_tooltip_text",
		"func _suit_symbol",
		"func _suit_name_cn",
		"max_rounds := 8",
		"hands_left := 4",
		"discards_left := 3",
		"money = 4",
		"hands_left == 4",
		"is_last_hand\": hands_left == 1",
	]
	for pattern in forbidden:
		_expect(not source.contains(pattern), "Game.gd removed forwarding wrapper: %s" % pattern)


func _find_joker_by_id(joker_id: String):
	for joker in JokerDataScript.catalog():
		if joker.id == joker_id:
			return joker
	return null


func _find_offer_index(offers: Array, kind: String) -> int:
	for index in range(offers.size()):
		if str(offers[index].get("kind", "")) == kind:
			return index
	return -1


func _expect(condition: bool, label: String) -> void:
	if not condition:
		failures.append(label)
