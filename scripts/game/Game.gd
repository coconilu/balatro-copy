extends Control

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


func _ready() -> void:
	randomize()
	_build_ui()
	_set_status("Poker roguelike prototype ready. Gameplay systems will land in the next phases.")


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

	_render_placeholder()


func _render_placeholder() -> void:
	for i in range(8):
		var card := Button.new()
		card.text = "Card"
		card.custom_minimum_size = Vector2(82, 124)
		card.disabled = true
		hand_container.add_child(card)

	var play_button := Button.new()
	play_button.text = "Play Hand"
	play_button.disabled = true
	action_container.add_child(play_button)

	var discard_button := Button.new()
	discard_button.text = "Discard"
	discard_button.disabled = true
	action_container.add_child(discard_button)


func _make_stat_label(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 18)
	return label


func _set_status(text: String) -> void:
	status_label.text = text
