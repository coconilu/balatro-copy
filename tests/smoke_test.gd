extends SceneTree

const HandLevelRulesScript := preload("res://scripts/game/HandLevelRules.gd")
const RoundRulesScript := preload("res://scripts/game/RoundRules.gd")
const ShopServiceScript := preload("res://scripts/shop/ShopService.gd")

var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var scene = load("res://scenes/Main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	await process_frame

	_expect(scene.hand.size() == 8, "initial hand has 8 cards")
	_expect(scene.game_phase == scene.GamePhase.ROUND, "starts in round phase")
	_expect(scene.round_number == RoundRulesScript.STARTING_ROUND, "starts at configured first round")
	_expect(scene.max_rounds == RoundRulesScript.MAX_ROUNDS, "uses configured max rounds")
	_expect(scene.hands_left == RoundRulesScript.HANDS_PER_ROUND, "uses configured hands per round")
	_expect(scene.discards_left == RoundRulesScript.DISCARDS_PER_ROUND, "uses configured discards per round")
	_expect(scene.money == RoundRulesScript.STARTING_MONEY, "uses configured starting money")
	_expect(scene.play_button.disabled, "play button disabled before selecting")
	_expect(scene.play_button.icon != null, "play button has an icon")
	_expect(scene.discard_button.icon != null, "discard button has an icon")
	_expect(scene.refresh_shop_button.icon != null, "refresh shop button has an icon")
	_expect(scene.next_round_button.icon != null, "next round button has an icon")
	_expect(scene.new_run_button.icon != null, "new run button has an icon")
	_expect(int(scene.hand_levels.get("Pair", 0)) == 1, "hand levels start at 1")
	_expect(_hand_is_sorted(scene.hand), "initial hand is sorted by rank")
	_expect(_count_nodes_of_class(scene, "ScrollContainer") == 0, "main HUD avoids scroll containers")
	await _expect_score_panel_fits(scene, Vector2i(1600, 900), "score panel fits at desktop size")
	await _expect_score_panel_fits(scene, Vector2i(1280, 720), "score panel fits at minimum size")

	scene.selected_indices.clear()
	scene.selected_indices.append(0)
	scene.target_score = 1
	scene._refresh_ui()
	_expect(not scene.play_button.disabled, "play button enabled after selecting")
	scene._on_play_pressed()
	await process_frame

	_expect(scene.game_phase == scene.GamePhase.SHOP, "reaches shop after clearing target")
	_expect(scene.shop_offers.size() > 0, "shop has offers")
	scene.money = 0
	scene._refresh_ui()
	_expect(scene.refresh_shop_button.disabled, "refresh is disabled when money is short")
	if not scene.shop_offers.is_empty():
		_expect(not ShopServiceScript.can_buy_offer(scene.shop_offers[0], scene.money, scene.owned_jokers.size(), scene.hand_levels), "shop offer cannot be bought without money")

	var upgrade_index := _find_offer_index(scene.shop_offers, "upgrade")
	_expect(upgrade_index >= 0, "shop includes a hand upgrade offer")
	if upgrade_index >= 0:
		var upgrade_offer: Dictionary = scene.shop_offers[upgrade_index]
		var hand_name := str(upgrade_offer.get("hand_name", ""))
		scene.money = 99
		scene._on_buy_shop_offer_pressed(upgrade_index)
		await process_frame
		_expect(int(scene.hand_levels.get(hand_name, 0)) == 2, "buying upgrade raises hand level")

	var joker_index := _find_offer_index(scene.shop_offers, "joker")
	if joker_index < 0:
		scene.shop_offers = ShopServiceScript.generate_offers(scene.owned_jokers, scene.hand_levels, scene.run_deck_cards)
		joker_index = _find_offer_index(scene.shop_offers, "joker")
	_expect(joker_index >= 0, "shop includes a joker offer")
	if joker_index >= 0:
		scene.money = 99
		scene._on_buy_shop_offer_pressed(joker_index)
		await process_frame
		_expect(scene.owned_jokers.size() >= 1, "can buy a joker")

	scene.hand_levels["High Card"] = 2
	var score_result: Dictionary = scene.ScoreManagerScript.calculate_hand_score([scene.hand[0]], [], {"hand_levels": scene.hand_levels})
	_expect(int(score_result["hand_level"]) == 2, "score reports upgraded hand level")
	_expect(int(score_result["level_bonus_chips"]) == HandLevelRulesScript.CHIPS_STEP, "score applies level chip bonus")
	_expect(int(score_result["level_bonus_mult"]) == HandLevelRulesScript.MULT_STEP, "score applies level mult bonus")

	await _expect_shop_refresh_and_next_round(scene)
	await _expect_joker_trigger_feedback(scene)
	await _expect_deck_building_offer(scene)
	await _expect_keyboard_actions(scene)
	await _expect_failure_state(scene)
	await _expect_complete_state(scene)

	if failures.is_empty():
		print("CODEX_SMOKE_TEST PASS")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _find_offer_index(offers: Array, kind: String) -> int:
	for index in range(offers.size()):
		var offer: Dictionary = offers[index]
		if str(offer.get("kind", "")) == kind:
			return index
	return -1


func _find_first_deck_offer_index(offers: Array) -> int:
	for index in range(offers.size()):
		var offer: Dictionary = offers[index]
		if str(offer.get("kind", "")).begins_with("deck_"):
			return index
	return -1


func _find_joker_by_id(jokers: Array, joker_id: String):
	for joker in jokers:
		if joker.id == joker_id:
			return joker
	return null


func _hand_is_sorted(cards: Array) -> bool:
	for index in range(1, cards.size()):
		var previous = cards[index - 1]
		var current = cards[index]
		if previous.rank < current.rank:
			return false
		if previous.rank == current.rank and previous.suit > current.suit:
			return false
	return true


func _node_text_contains(node: Node, needle: String) -> bool:
	if node is Label:
		var label := node as Label
		if label.text.contains(needle):
			return true
	elif node is Button:
		var button := node as Button
		if button.text.contains(needle):
			return true
	for child in node.get_children():
		if _node_text_contains(child, needle):
			return true
	return false


func _select_first_card(scene) -> void:
	scene.selected_indices.clear()
	scene.selected_indices.append(0)
	scene._refresh_ui()


func _expect_shop_refresh_and_next_round(scene) -> void:
	scene._start_new_run()
	_select_first_card(scene)
	scene.target_score = 1
	scene._refresh_ui()
	scene._on_play_pressed()
	await process_frame
	_expect(scene.game_phase == scene.GamePhase.SHOP, "shop refresh setup reaches shop")
	scene.money = 99
	scene._refresh_ui()
	scene._on_refresh_shop_pressed()
	await process_frame
	_expect(scene.money == 99 - ShopServiceScript.REFRESH_COST, "refresh spends the configured cost")
	_expect(scene.shop_offers.size() > 0, "refresh keeps shop stocked")
	_expect(_node_text_contains(scene.shop_panel, "商店已刷新"), "shop event shows refresh feedback")
	scene._advance_to_next_round()
	await process_frame
	_expect(scene.game_phase == scene.GamePhase.ROUND, "next round returns to round phase")
	_expect(scene.round_number == 2, "next round increments round number")
	_expect(scene.target_score == RoundRulesScript.target_for_round(2), "round 2 target uses tuned target curve")
	_expect(_hand_is_sorted(scene.hand), "hand stays sorted after entering next round")


func _expect_joker_trigger_feedback(scene) -> void:
	var joker_data_script = load("res://scripts/jokers/JokerData.gd")
	var flat_joker = _find_joker_by_id(joker_data_script.catalog(), "flat_chips")
	_expect(flat_joker != null, "flat chips joker exists")
	if flat_joker == null:
		return

	scene._start_new_run()
	scene.owned_jokers.append(flat_joker)
	_select_first_card(scene)
	scene.target_score = 999999
	scene._refresh_ui()
	scene._on_play_pressed()
	await process_frame
	_expect(scene.last_triggered_joker_ids.has("flat_chips"), "flat chips joker records trigger")
	_expect(_node_text_contains(scene.score_steps_container, "红利小丑"), "score steps show triggered joker")
	_expect(_node_text_contains(scene.joker_trigger_container, "+30"), "joker trigger feed shows trigger message")
	_expect(_node_text_contains(scene.joker_container, "红利小丑"), "owned joker remains visible after trigger")
	_expect(_count_nodes_of_class(scene.joker_container, "TextureRect") > 0, "owned joker renders artwork")


func _expect_deck_building_offer(scene) -> void:
	scene._start_new_run()
	_select_first_card(scene)
	scene.target_score = 1
	scene._refresh_ui()
	scene._on_play_pressed()
	await process_frame
	_expect(scene.game_phase == scene.GamePhase.SHOP, "deck building setup reaches shop")
	var deck_offer_index := _find_first_deck_offer_index(scene.shop_offers)
	_expect(deck_offer_index >= 0, "shop includes deck-building offer")
	if deck_offer_index < 0:
		return

	var before_count: int = scene.run_deck_cards.size()
	scene.money = 99
	scene._on_buy_shop_offer_pressed(deck_offer_index)
	await process_frame
	var after_count: int = scene.run_deck_cards.size()
	_expect(after_count != before_count or _node_text_contains(scene.shop_panel, "牌组"), "buying deck offer changes deck or reports deck action")


func _expect_keyboard_actions(scene) -> void:
	scene._start_new_run()
	_expect(scene.selected_indices.is_empty(), "keyboard setup starts with no selected cards")
	scene._handle_key_action(KEY_1)
	await process_frame
	_expect(scene.selected_indices.size() == 1 and scene.selected_indices[0] == 0, "number key selects matching hand card")
	scene.target_score = 1
	scene._handle_key_action(KEY_ENTER)
	await process_frame
	_expect(scene.game_phase == scene.GamePhase.SHOP, "enter key plays selected hand")


func _expect_failure_state(scene) -> void:
	scene._start_new_run()
	scene.target_score = 999999
	scene.hands_left = 1
	_select_first_card(scene)
	scene._on_play_pressed()
	await process_frame
	_expect(scene.game_phase == scene.GamePhase.GAME_OVER, "using final hand below target fails the round")
	_expect(scene.new_run_button.visible, "game over shows restart action")


func _expect_complete_state(scene) -> void:
	scene._start_new_run()
	scene.round_number = scene.max_rounds
	scene._start_round()
	scene.target_score = 1
	_select_first_card(scene)
	scene._on_play_pressed()
	await process_frame
	_expect(scene.game_phase == scene.GamePhase.COMPLETE, "clearing final round completes the run")
	_expect(scene.new_run_button.visible, "complete state shows restart action")


func _expect(condition: bool, label: String) -> void:
	if not condition:
		failures.append(label)


func _count_nodes_of_class(node: Node, wanted_class: String) -> int:
	var count := 1 if node.is_class(wanted_class) else 0
	for child in node.get_children():
		count += _count_nodes_of_class(child, wanted_class)
	return count


func _controls_fit_inside(node: Node, container: Control) -> bool:
	var bounds := container.get_global_rect().grow(1.0)
	for child in node.get_children():
		if child is Control and child.visible:
			var child_control := child as Control
			if not bounds.encloses(child_control.get_global_rect()):
				return false
		if not _controls_fit_inside(child, container):
			return false
	return true


func _expect_score_panel_fits(scene, size: Vector2i, label: String) -> void:
	root.size = size
	scene.size = Vector2(size)
	scene._refresh_ui()
	await process_frame
	await process_frame
	_expect(_controls_fit_inside(scene.score_panel, scene.score_panel), label)
