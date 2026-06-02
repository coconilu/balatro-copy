extends Control

const DeckScript := preload("res://scripts/cards/Deck.gd")
const ScoreManagerScript := preload("res://scripts/game/ScoreManager.gd")
const JokerManagerScript := preload("res://scripts/jokers/JokerManager.gd")

const HAND_SIZE := 8
const MAX_PLAYED_CARDS := 5

var round_label: Label
var score_label: Label
var target_label: Label
var hand_label: Label
var discard_label: Label
var money_label: Label
var status_label: Label
var joker_container: HBoxContainer
var hand_container: HBoxContainer
var action_container: HBoxContainer
var shop_panel: VBoxContainer

var play_button: Button
var discard_button: Button
var next_round_button: Button
var new_run_button: Button

var deck := DeckScript.new()
var hand: Array = []
var selected_indices: Array[int] = []
var current_score := 0
var target_score := 300
var round_number := 1
var max_rounds := 8
var hands_left := 4
var discards_left := 3
var money := 0
var in_round := false
var round_won := false
var owned_jokers: Array = []
var shop_offers: Array = []


func _ready() -> void:
	randomize()
	_build_ui()
	_start_new_run()


func _build_ui() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 16)
	margin.add_child(root)

	var title := Label.new()
	title.text = "Balatro Study Prototype"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	root.add_child(title)

	var stat_row := HBoxContainer.new()
	stat_row.alignment = BoxContainer.ALIGNMENT_CENTER
	stat_row.add_theme_constant_override("separation", 18)
	root.add_child(stat_row)

	round_label = _make_stat_label("Round 1")
	target_label = _make_stat_label("Target 0")
	score_label = _make_stat_label("Score 0")
	hand_label = _make_stat_label("Hands 0")
	discard_label = _make_stat_label("Discards 0")
	money_label = _make_stat_label("$0")
	for label in [round_label, target_label, score_label, hand_label, discard_label, money_label]:
		stat_row.add_child(label)

	joker_container = HBoxContainer.new()
	joker_container.alignment = BoxContainer.ALIGNMENT_CENTER
	joker_container.add_theme_constant_override("separation", 8)
	root.add_child(joker_container)

	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(status_label)

	hand_container = HBoxContainer.new()
	hand_container.alignment = BoxContainer.ALIGNMENT_CENTER
	hand_container.add_theme_constant_override("separation", 8)
	hand_container.custom_minimum_size = Vector2(0, 180)
	root.add_child(hand_container)

	action_container = HBoxContainer.new()
	action_container.alignment = BoxContainer.ALIGNMENT_CENTER
	action_container.add_theme_constant_override("separation", 10)
	root.add_child(action_container)

	shop_panel = VBoxContainer.new()
	shop_panel.visible = false
	shop_panel.add_theme_constant_override("separation", 10)
	root.add_child(shop_panel)

	_create_action_buttons()


func _create_action_buttons() -> void:
	play_button = Button.new()
	play_button.text = "Play Hand"
	play_button.pressed.connect(_on_play_pressed)
	action_container.add_child(play_button)

	discard_button = Button.new()
	discard_button.text = "Discard"
	discard_button.pressed.connect(_on_discard_pressed)
	action_container.add_child(discard_button)

	next_round_button = Button.new()
	next_round_button.text = "Next Round"
	next_round_button.pressed.connect(_advance_to_next_round)
	action_container.add_child(next_round_button)

	new_run_button = Button.new()
	new_run_button.text = "New Run"
	new_run_button.pressed.connect(_start_new_run)
	action_container.add_child(new_run_button)


func _make_stat_label(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 18)
	return label


func _set_status(text: String) -> void:
	status_label.text = text


func _start_new_run() -> void:
	round_number = 1
	money = 4
	owned_jokers.clear()
	shop_offers.clear()
	target_score = _target_for_round(round_number)
	_start_round()


func _start_round() -> void:
	current_score = 0
	target_score = _target_for_round(round_number)
	hands_left = 4
	discards_left = 3
	round_won = false
	in_round = true
	shop_panel.visible = false
	shop_offers.clear()
	deck.reset_standard()
	deck.shuffle()
	hand.clear()
	selected_indices.clear()
	_draw_to_hand_size()
	_set_status("Round %d: score at least %d before hands run out." % [round_number, target_score])
	_refresh_ui()


func _draw_to_hand_size() -> void:
	var needed := HAND_SIZE - hand.size()
	if needed > 0:
		hand.append_array(deck.draw(needed))


func _refresh_ui() -> void:
	round_label.text = "Round %d" % round_number
	target_label.text = "Target %d" % target_score
	score_label.text = "Score %d" % current_score
	hand_label.text = "Hands %d" % hands_left
	discard_label.text = "Discards %d" % discards_left
	money_label.text = "$%d" % money
	play_button.disabled = not in_round or selected_indices.is_empty()
	discard_button.disabled = not in_round or selected_indices.is_empty() or discards_left <= 0
	next_round_button.visible = round_won
	_render_hand()
	_render_jokers()
	_render_shop()


func _render_hand() -> void:
	_clear_children(hand_container)
	for index in range(hand.size()):
		var card_data = hand[index]
		var card := Button.new()
		card.text = card_data.display_name()
		card.toggle_mode = true
		card.button_pressed = selected_indices.has(index)
		card.custom_minimum_size = Vector2(82, 124)
		card.add_theme_font_size_override("font_size", 22)
		if card_data.is_red():
			card.add_theme_color_override("font_color", Color(0.85, 0.1, 0.13))
		else:
			card.add_theme_color_override("font_color", Color(0.05, 0.09, 0.14))
		if selected_indices.has(index):
			card.modulate = Color(1.0, 0.92, 0.55)
		card.pressed.connect(_on_card_pressed.bind(index))
		hand_container.add_child(card)


func _render_jokers() -> void:
	_clear_children(joker_container)
	if owned_jokers.is_empty():
		var empty := Label.new()
		empty.text = "No jokers"
		joker_container.add_child(empty)
		return

	for joker in owned_jokers:
		var item := Button.new()
		item.text = "%s\n%s" % [joker.title, joker.description]
		item.disabled = true
		item.custom_minimum_size = Vector2(150, 74)
		joker_container.add_child(item)


func _render_shop() -> void:
	_clear_children(shop_panel)
	shop_panel.visible = round_won
	if not round_won:
		return

	var title := Label.new()
	title.text = "Shop - Joker slots %d/%d" % [owned_jokers.size(), JokerManagerScript.MAX_JOKERS]
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	shop_panel.add_child(title)

	for index in range(shop_offers.size()):
		var joker = shop_offers[index]
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 10)
		shop_panel.add_child(row)

		var buy := Button.new()
		buy.text = "Buy $%d" % joker.price
		buy.disabled = money < joker.price or owned_jokers.size() >= JokerManagerScript.MAX_JOKERS
		buy.pressed.connect(_on_buy_joker_pressed.bind(index))
		row.add_child(buy)

		var text := Label.new()
		text.text = "%s - %s" % [joker.title, joker.description]
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text.custom_minimum_size = Vector2(520, 0)
		row.add_child(text)


func _on_card_pressed(index: int) -> void:
	if not in_round:
		return
	if selected_indices.has(index):
		selected_indices.erase(index)
	elif selected_indices.size() < MAX_PLAYED_CARDS:
		selected_indices.append(index)
	else:
		_set_status("You can select at most 5 cards.")
	_refresh_ui()


func _on_play_pressed() -> void:
	if selected_indices.is_empty():
		return
	var played := _selected_cards()
	var score_result := ScoreManagerScript.calculate_hand_score(played, owned_jokers)
	current_score += int(score_result["score"])
	hands_left -= 1
	_remove_selected_cards()
	_draw_to_hand_size()
	var message := "%s: (%d base + %d cards) x %s = %d" % [
		score_result["hand_name"],
		score_result["base_chips"],
		score_result["card_chips"],
		_format_number(float(score_result["mult"])),
		score_result["score"],
	]
	if not score_result["joker_messages"].is_empty():
		message += " | " + ", ".join(score_result["joker_messages"])
	_set_status(message)
	if current_score >= target_score:
		_end_round(true)
	elif hands_left <= 0:
		_end_round(false)
	_refresh_ui()


func _on_discard_pressed() -> void:
	if selected_indices.is_empty() or discards_left <= 0:
		return
	_remove_selected_cards()
	discards_left -= 1
	_draw_to_hand_size()
	_set_status("Discarded selected cards.")
	_refresh_ui()


func _selected_cards() -> Array:
	var played: Array = []
	for index in selected_indices:
		played.append(hand[index])
	return played


func _card_chip_total(cards: Array) -> int:
	var total := 0
	for card in cards:
		total += card.score_value()
	return total


func _remove_selected_cards() -> void:
	selected_indices.sort()
	selected_indices.reverse()
	for index in selected_indices:
		hand.remove_at(index)
	selected_indices.clear()


func _end_round(won: bool) -> void:
	in_round = false
	if won:
		round_won = true
		var reward := 3 + hands_left
		money += reward
		var growth_messages := JokerManagerScript.on_round_won(owned_jokers)
		shop_offers = JokerManagerScript.get_shop_offers(3, owned_jokers)
		if round_number >= max_rounds:
			round_won = false
			_set_status("Run complete. You cleared all %d rounds with $%d." % [max_rounds, money])
		else:
			var message := "Round cleared. Earned $%d. Buy a joker or continue." % reward
			if not growth_messages.is_empty():
				message += " " + ", ".join(growth_messages)
			_set_status(message)
	else:
		round_won = false
		_set_status("Run failed. Start a new run to try again.")


func _advance_to_next_round() -> void:
	if not round_won:
		return
	round_number += 1
	_start_round()


func _target_for_round(value: int) -> int:
	return int(round(300.0 * pow(1.55, value - 1)))


func _on_buy_joker_pressed(index: int) -> void:
	if index < 0 or index >= shop_offers.size():
		return
	if owned_jokers.size() >= JokerManagerScript.MAX_JOKERS:
		_set_status("Joker slots are full.")
		return

	var joker = shop_offers[index]
	if money < joker.price:
		_set_status("Not enough money for %s." % joker.title)
		return

	money -= joker.price
	owned_jokers.append(joker)
	shop_offers.remove_at(index)
	_set_status("Bought %s." % joker.title)
	_refresh_ui()


func _format_number(value: float) -> String:
	if abs(value - round(value)) < 0.001:
		return str(int(round(value)))
	return "%.2f" % value


func _clear_children(node: Node) -> void:
	for child in node.get_children():
		child.queue_free()
