extends SceneTree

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
	_expect(scene.play_button.disabled, "play button disabled before selecting")
	_expect(int(scene.hand_levels.get("Pair", 0)) == 1, "hand levels start at 1")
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
		scene.shop_offers = scene._generate_shop_offers()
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
	_expect(int(score_result["level_bonus_chips"]) == scene.HAND_LEVEL_CHIPS_STEP, "score applies level chip bonus")
	_expect(int(score_result["level_bonus_mult"]) == scene.HAND_LEVEL_MULT_STEP, "score applies level mult bonus")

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
