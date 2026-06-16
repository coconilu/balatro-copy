extends Control

const DeckScript := preload("res://scripts/cards/Deck.gd")
const CardFormatterScript := preload("res://scripts/cards/CardFormatter.gd")
const ScoreManagerScript := preload("res://scripts/game/ScoreManager.gd")
const HandLevelRulesScript := preload("res://scripts/game/HandLevelRules.gd")
const NumberFormatterScript := preload("res://scripts/game/NumberFormatter.gd")
const RoundRulesScript := preload("res://scripts/game/RoundRules.gd")
const JokerManagerScript := preload("res://scripts/jokers/JokerManager.gd")
const JokerFormatterScript := preload("res://scripts/jokers/JokerFormatter.gd")
const ShopServiceScript := preload("res://scripts/shop/ShopService.gd")

const TABLE_FELT_TEXTURE := preload("res://assets/ui/table-felt-prototype.png")
const SHOP_ADD_CARD_ICON := preload("res://assets/ui/shop-add-card-icon.png")
const SHOP_REMOVE_CARD_ICON := preload("res://assets/ui/shop-remove-card-icon.png")
const SHOP_COPY_CARD_ICON := preload("res://assets/ui/shop-copy-card-icon.png")
const SHOP_UPGRADE_ICON := preload("res://assets/ui/shop-upgrade-icon.png")
const SHOP_JOKER_ICON := preload("res://assets/ui/shop-joker-icon.png")
const ACTION_PLAY_ICON := preload("res://assets/ui/action-play-icon.png")
const ACTION_DISCARD_ICON := preload("res://assets/ui/action-discard-icon.png")
const ACTION_REFRESH_ICON := preload("res://assets/ui/action-refresh-icon.png")
const ACTION_NEXT_ROUND_ICON := preload("res://assets/ui/action-next-round-icon.png")
const ACTION_RESTART_ICON := preload("res://assets/ui/action-restart-icon.png")

const HAND_SIZE := 8
const MAX_PLAYED_CARDS := 5
const CARD_SELECTED_LIFT := 18

enum GamePhase { ROUND, SHOP, GAME_OVER, COMPLETE }

var round_label: Label
var score_label: Label
var target_label: Label
var hand_label: Label
var discard_label: Label
var money_label: Label
var deck_label: Label
var selected_label: Label
var preview_label: Label
var last_score_label: Label
var chips_value_label: Label
var mult_value_label: Label
var hand_type_label: Label
var progress_bar: ProgressBar
var score_panel: PanelContainer
var phase_label: Label
var status_label: Label
var score_feedback_label: Label
var score_steps_container: HBoxContainer
var joker_trigger_container: GridContainer
var scored_cards_container: HBoxContainer
var end_state_panel: PanelContainer
var end_state_title_label: Label
var end_state_body_label: Label
var shop_status_label: Label
var joker_container: HBoxContainer
var hand_container: HBoxContainer
var action_container: HBoxContainer
var play_view: VBoxContainer
var shop_view: VBoxContainer
var shop_panel: VBoxContainer

var play_button: Button
var discard_button: Button
var next_round_button: Button
var refresh_shop_button: Button
var new_run_button: Button

var run_deck_cards: Array = []
var deck := DeckScript.new()
var hand: Array = []
var selected_indices: Array[int] = []
var current_score := 0
var target_score := RoundRulesScript.target_for_round(RoundRulesScript.STARTING_ROUND)
var round_number := RoundRulesScript.STARTING_ROUND
var max_rounds := RoundRulesScript.MAX_ROUNDS
var hands_left := RoundRulesScript.HANDS_PER_ROUND
var discards_left := RoundRulesScript.DISCARDS_PER_ROUND
var money := 0
var game_phase := GamePhase.ROUND
var owned_jokers: Array = []
var shop_offers: Array = []
var last_score_result := {}
var last_round_summary := {}
var shop_event_message := ""
var shop_event_color := Color(0.98, 0.83, 0.38)
var round_joker_trigger_counts := {}
var hand_levels := {}
var discard_bonus_mult := 0
var pending_discard_triggers: Array = []
var last_triggered_joker_ids: Array = []
var last_joker_trigger_messages: Array[String] = []


func _ready() -> void:
	randomize()
	_build_ui()
	_start_new_run()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and is_instance_valid(hand_container):
		call_deferred("_refresh_ui")


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_event := event as InputEventKey
		if key_event.pressed and not key_event.echo:
			_handle_key_action(key_event.keycode)


func _handle_key_action(keycode: int) -> void:
	if keycode >= KEY_1 and keycode <= KEY_8:
		var index := keycode - KEY_1
		if index < hand.size():
			_on_card_pressed(index)
		return
	if keycode == KEY_ENTER or keycode == KEY_KP_ENTER:
		if game_phase == GamePhase.ROUND and not play_button.disabled:
			_on_play_pressed()
		elif game_phase == GamePhase.SHOP:
			_advance_to_next_round()
		return
	if keycode == KEY_BACKSPACE or keycode == KEY_DELETE:
		if game_phase == GamePhase.ROUND and not discard_button.disabled:
			_on_discard_pressed()
		return


func _build_ui() -> void:
	var table_texture := TextureRect.new()
	table_texture.set_anchors_preset(Control.PRESET_FULL_RECT)
	table_texture.texture = TABLE_FELT_TEXTURE
	table_texture.stretch_mode = TextureRect.STRETCH_SCALE
	table_texture.modulate = Color(1, 1, 1, 0.95)
	add_child(table_texture)

	var background := ColorRect.new()
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	background.color = Color(0.04, 0.07, 0.06, 0.62)
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	add_child(margin)

	var root := HBoxContainer.new()
	root.add_theme_constant_override("separation", 18)
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_child(root)

	score_panel = _make_panel(Vector2(300, 0), Color(0.10, 0.15, 0.13))
	score_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(score_panel)

	var score_body := VBoxContainer.new()
	score_body.add_theme_constant_override("separation", 6)
	score_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	score_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	score_panel.add_child(score_body)
	_build_score_panel(score_body)

	var table_panel := _make_panel(Vector2(0, 0), Color(0.10, 0.15, 0.13))
	table_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	table_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(table_panel)

	var table_root := VBoxContainer.new()
	table_root.add_theme_constant_override("separation", 16)
	table_root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	table_root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	table_panel.add_child(table_root)

	play_view = VBoxContainer.new()
	play_view.add_theme_constant_override("separation", 16)
	play_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	play_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	table_root.add_child(play_view)

	var title := Label.new()
	title.text = "小丑牌学习原型"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color(0.94, 0.88, 0.72))
	play_view.add_child(title)

	phase_label = Label.new()
	phase_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	phase_label.add_theme_font_size_override("font_size", 18)
	phase_label.add_theme_color_override("font_color", Color(0.98, 0.83, 0.38))
	play_view.add_child(phase_label)

	joker_container = HBoxContainer.new()
	joker_container.alignment = BoxContainer.ALIGNMENT_CENTER
	joker_container.add_theme_constant_override("separation", 8)
	play_view.add_child(joker_container)

	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.add_theme_color_override("font_color", Color(0.90, 0.94, 0.86))
	play_view.add_child(status_label)

	score_feedback_label = Label.new()
	score_feedback_label.text = "准备出牌"
	score_feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	score_feedback_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	score_feedback_label.custom_minimum_size = Vector2(0, 58)
	score_feedback_label.add_theme_font_size_override("font_size", 24)
	score_feedback_label.add_theme_color_override("font_color", Color(0.98, 0.83, 0.38))
	score_feedback_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.75))
	score_feedback_label.add_theme_constant_override("shadow_offset_x", 2)
	score_feedback_label.add_theme_constant_override("shadow_offset_y", 2)
	score_feedback_label.add_theme_stylebox_override("normal", _label_card_style(Color(0.08, 0.13, 0.14), Color(0.26, 0.38, 0.34)))
	play_view.add_child(score_feedback_label)

	score_steps_container = HBoxContainer.new()
	score_steps_container.alignment = BoxContainer.ALIGNMENT_CENTER
	score_steps_container.add_theme_constant_override("separation", 8)
	score_steps_container.custom_minimum_size = Vector2(0, 42)
	play_view.add_child(score_steps_container)

	joker_trigger_container = GridContainer.new()
	joker_trigger_container.columns = 3
	joker_trigger_container.add_theme_constant_override("h_separation", 8)
	joker_trigger_container.add_theme_constant_override("v_separation", 6)
	joker_trigger_container.custom_minimum_size = Vector2(0, 36)
	play_view.add_child(joker_trigger_container)

	scored_cards_container = HBoxContainer.new()
	scored_cards_container.alignment = BoxContainer.ALIGNMENT_CENTER
	scored_cards_container.add_theme_constant_override("separation", 6)
	scored_cards_container.custom_minimum_size = Vector2(0, 38)
	play_view.add_child(scored_cards_container)

	_build_end_state_panel()

	hand_container = HBoxContainer.new()
	hand_container.alignment = BoxContainer.ALIGNMENT_CENTER
	hand_container.add_theme_constant_override("separation", 8)
	hand_container.custom_minimum_size = Vector2(0, 156)
	hand_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hand_container.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	play_view.add_child(hand_container)

	action_container = HBoxContainer.new()
	action_container.alignment = BoxContainer.ALIGNMENT_CENTER
	action_container.add_theme_constant_override("separation", 10)
	play_view.add_child(action_container)

	shop_view = VBoxContainer.new()
	shop_view.visible = false
	shop_view.add_theme_constant_override("separation", 18)
	shop_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shop_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	table_root.add_child(shop_view)

	var shop_title := Label.new()
	shop_title.text = "商店"
	shop_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	shop_title.add_theme_font_size_override("font_size", 34)
	shop_title.add_theme_color_override("font_color", Color(0.98, 0.83, 0.38))
	shop_view.add_child(shop_title)

	shop_status_label = Label.new()
	shop_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	shop_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	shop_status_label.add_theme_color_override("font_color", Color(0.90, 0.94, 0.86))
	shop_view.add_child(shop_status_label)

	shop_panel = VBoxContainer.new()
	shop_panel.visible = false
	shop_panel.add_theme_constant_override("separation", 10)
	shop_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shop_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	shop_view.add_child(shop_panel)

	_create_action_buttons()


func _build_score_panel(parent: VBoxContainer) -> void:
	var blind_title := Label.new()
	blind_title.text = "大盲注"
	blind_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	blind_title.add_theme_font_size_override("font_size", 28)
	blind_title.add_theme_color_override("font_color", Color.WHITE)
	blind_title.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.7))
	blind_title.add_theme_constant_override("shadow_offset_x", 3)
	blind_title.add_theme_constant_override("shadow_offset_y", 3)
	blind_title.add_theme_stylebox_override("normal", _label_card_style(Color(0.86, 0.48, 0.03), Color(0.34, 0.20, 0.04)))
	parent.add_child(blind_title)

	blind_title.custom_minimum_size = Vector2(0, 46)
	target_label = _make_value_label("300", 36, Color(1.0, 0.20, 0.18))
	var target_tile := _make_titled_value_tile("至少得分", target_label, Color(0.06, 0.11, 0.12), Color(0.18, 0.28, 0.30), Vector2(0, 76))
	parent.add_child(target_tile)

	score_label = _make_value_label("0", 38, Color(0.95, 0.98, 0.95))
	var score_tile := _make_titled_value_tile("回合分数", score_label, Color(0.09, 0.16, 0.17), Color(0.18, 0.28, 0.30), Vector2(0, 70))
	parent.add_child(score_tile)

	var calc_panel := _make_panel(Vector2(0, 90), Color(0.06, 0.11, 0.12))
	parent.add_child(calc_panel)

	var calc_body := VBoxContainer.new()
	calc_body.add_theme_constant_override("separation", 4)
	calc_panel.add_child(calc_body)

	var calc_title := _make_section_label("本手预估")
	calc_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	calc_body.add_child(calc_title)

	var calc_row := HBoxContainer.new()
	calc_row.alignment = BoxContainer.ALIGNMENT_CENTER
	calc_row.add_theme_constant_override("separation", 10)
	calc_body.add_child(calc_row)

	chips_value_label = _make_value_label("0", 32, Color(0.22, 0.64, 1.0))
	mult_value_label = _make_value_label("0", 32, Color(1.0, 0.25, 0.22))
	calc_row.add_child(_make_titled_value_tile("筹码", chips_value_label, Color(0.05, 0.16, 0.26), Color(0.05, 0.37, 0.78), Vector2(108, 56)))
	calc_row.add_child(_make_operator_label("x"))
	calc_row.add_child(_make_titled_value_tile("倍率", mult_value_label, Color(0.24, 0.07, 0.07), Color(0.80, 0.10, 0.10), Vector2(108, 56)))

	hand_type_label = _make_value_label("未选择", 25, Color(0.98, 0.83, 0.38))
	parent.add_child(_make_titled_value_tile("牌组信息", hand_type_label, Color(0.08, 0.15, 0.15), Color(0.18, 0.28, 0.30), Vector2(0, 52)))

	var action_grid := GridContainer.new()
	action_grid.columns = 3
	action_grid.add_theme_constant_override("h_separation", 8)
	action_grid.add_theme_constant_override("v_separation", 6)
	parent.add_child(action_grid)

	hand_label = _make_value_label("4", 26, Color(0.22, 0.64, 1.0))
	discard_label = _make_value_label("3", 26, Color(1.0, 0.25, 0.22))
	round_label = _make_value_label("1/8", 22, Color(1.0, 0.62, 0.02))
	deck_label = _make_value_label("52", 22, Color(0.94, 0.92, 0.74))
	money_label = _make_value_label("$0", 26, Color(1.0, 0.64, 0.04))
	selected_label = _make_value_label("0/5", 22, Color(0.90, 0.94, 0.86))
	action_grid.add_child(_make_titled_value_tile("出牌", hand_label, Color(0.08, 0.15, 0.15), Color(0.18, 0.28, 0.30), Vector2(88, 52)))
	action_grid.add_child(_make_titled_value_tile("弃牌", discard_label, Color(0.08, 0.15, 0.15), Color(0.18, 0.28, 0.30), Vector2(88, 52)))
	action_grid.add_child(_make_titled_value_tile("底注", round_label, Color(0.08, 0.15, 0.15), Color(0.18, 0.28, 0.30), Vector2(88, 52)))
	action_grid.add_child(_make_titled_value_tile("牌堆", deck_label, Color(0.08, 0.15, 0.15), Color(0.18, 0.28, 0.30), Vector2(88, 52)))
	action_grid.add_child(_make_titled_value_tile("金钱", money_label, Color(0.08, 0.15, 0.15), Color(0.18, 0.28, 0.30), Vector2(88, 52)))
	action_grid.add_child(_make_titled_value_tile("已选择", selected_label, Color(0.08, 0.15, 0.15), Color(0.18, 0.28, 0.30), Vector2(88, 52)))

	progress_bar = ProgressBar.new()
	progress_bar.min_value = 0
	progress_bar.max_value = 100
	progress_bar.value = 0
	progress_bar.show_percentage = false
	progress_bar.custom_minimum_size = Vector2(0, 10)
	progress_bar.add_theme_stylebox_override("background", _flat_style(Color(0.06, 0.10, 0.09), Color(0.13, 0.21, 0.18), 8))
	progress_bar.add_theme_stylebox_override("fill", _flat_style(Color(0.93, 0.18, 0.16), Color(0.93, 0.18, 0.16), 8))
	parent.add_child(progress_bar)

	preview_label = Label.new()
	preview_label.text = "未选择牌"
	preview_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	preview_label.custom_minimum_size = Vector2(0, 18)
	preview_label.add_theme_color_override("font_color", Color(0.90, 0.94, 0.86))
	preview_label.visible = true
	parent.add_child(preview_label)

	last_score_label = Label.new()
	last_score_label.text = "上次出牌：暂无"
	last_score_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	last_score_label.custom_minimum_size = Vector2(0, 24)
	last_score_label.add_theme_color_override("font_color", Color(0.90, 0.94, 0.86))
	last_score_label.visible = true
	parent.add_child(last_score_label)


func _build_end_state_panel() -> void:
	end_state_panel = _make_panel(Vector2(0, 120), Color(0.08, 0.13, 0.14))
	end_state_panel.visible = false
	play_view.add_child(end_state_panel)

	var body := VBoxContainer.new()
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	body.add_theme_constant_override("separation", 8)
	end_state_panel.add_child(body)

	end_state_title_label = Label.new()
	end_state_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_state_title_label.add_theme_font_size_override("font_size", 28)
	end_state_title_label.add_theme_color_override("font_color", Color(0.98, 0.83, 0.38))
	body.add_child(end_state_title_label)

	end_state_body_label = Label.new()
	end_state_body_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_state_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	end_state_body_label.add_theme_color_override("font_color", Color(0.90, 0.94, 0.86))
	body.add_child(end_state_body_label)


func _create_action_buttons() -> void:
	play_button = Button.new()
	play_button.text = "出牌"
	_apply_button_icon(play_button, ACTION_PLAY_ICON)
	play_button.pressed.connect(_on_play_pressed)
	action_container.add_child(play_button)

	discard_button = Button.new()
	discard_button.text = "弃牌"
	_apply_button_icon(discard_button, ACTION_DISCARD_ICON)
	discard_button.pressed.connect(_on_discard_pressed)
	action_container.add_child(discard_button)

	refresh_shop_button = Button.new()
	refresh_shop_button.text = "刷新商品 $%d" % ShopServiceScript.REFRESH_COST
	_apply_button_icon(refresh_shop_button, ACTION_REFRESH_ICON)
	refresh_shop_button.pressed.connect(_on_refresh_shop_pressed)
	shop_view.add_child(refresh_shop_button)

	next_round_button = Button.new()
	next_round_button.text = "跳过商店 / 下一关"
	_apply_button_icon(next_round_button, ACTION_NEXT_ROUND_ICON)
	next_round_button.pressed.connect(_advance_to_next_round)
	shop_view.add_child(next_round_button)

	new_run_button = Button.new()
	new_run_button.text = "重新开始"
	_apply_button_icon(new_run_button, ACTION_RESTART_ICON)
	new_run_button.pressed.connect(_start_new_run)
	action_container.add_child(new_run_button)


func _apply_button_icon(button: Button, icon: Texture2D) -> void:
	button.icon = icon
	button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.expand_icon = false


func _make_stat_label(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_color", Color(0.90, 0.94, 0.86))
	return label


func _make_section_label(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_color", Color(0.98, 0.83, 0.38))
	return label


func _make_value_label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.75))
	label.add_theme_constant_override("shadow_offset_x", 3)
	label.add_theme_constant_override("shadow_offset_y", 3)
	return label


func _apply_button_text_color(button: Button, color: Color) -> void:
	button.add_theme_color_override("font_color", color)
	button.add_theme_color_override("font_hover_color", color)
	button.add_theme_color_override("font_pressed_color", color)
	button.add_theme_color_override("font_hover_pressed_color", color)
	button.add_theme_color_override("font_focus_color", color)
	button.add_theme_color_override("font_disabled_color", color)


func _make_titled_value_tile(title: String, value_label: Label, bg_color: Color, border_color: Color, min_size: Vector2) -> PanelContainer:
	var panel := _make_panel(min_size, bg_color)
	var body := VBoxContainer.new()
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	body.add_theme_constant_override("separation", 2)
	panel.add_child(body)

	var title_label := Label.new()
	title_label.text = title
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 17)
	title_label.add_theme_color_override("font_color", Color(0.94, 0.95, 0.90))
	title_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.7))
	title_label.add_theme_constant_override("shadow_offset_x", 2)
	title_label.add_theme_constant_override("shadow_offset_y", 2)
	body.add_child(title_label)

	body.add_child(value_label)
	panel.add_theme_stylebox_override("panel", _flat_style(bg_color, border_color, 8))
	return panel


func _make_operator_label(text: String) -> Label:
	var label := _make_value_label(text, 32, Color(1.0, 0.25, 0.22))
	label.custom_minimum_size = Vector2(24, 56)
	return label


func _make_panel(min_size: Vector2, color: Color) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = min_size
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = Color(0.24, 0.34, 0.27)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 16
	style.content_margin_bottom = 16
	panel.add_theme_stylebox_override("panel", style)
	return panel


func _flat_style(bg_color: Color, border_color: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg_color
	style.border_color = border_color
	style.set_border_width_all(2)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.25)
	style.shadow_size = 4
	style.shadow_offset = Vector2(2, 3)
	return style


func _set_status(text: String) -> void:
	status_label.text = text
	if is_instance_valid(shop_status_label):
		shop_status_label.text = text


func _set_score_feedback(text: String, color: Color) -> void:
	if not is_instance_valid(score_feedback_label):
		return
	score_feedback_label.text = text
	score_feedback_label.add_theme_color_override("font_color", color)
	score_feedback_label.modulate = Color(1, 1, 1, 1)


func _set_shop_event(text: String, color: Color = Color(0.98, 0.83, 0.38)) -> void:
	shop_event_message = text
	shop_event_color = color


func _show_score_feedback(score_result: Dictionary, played_cards: Array) -> void:
	_set_score_feedback(
		"%s  +%d" % [HandLevelRulesScript.label_with_level(score_result, hand_levels), score_result["score"]],
		Color(0.98, 0.83, 0.38)
	)
	_render_score_steps(score_result)
	_render_joker_trigger_feed(score_result.get("joker_triggers", []))
	_render_scored_cards(played_cards)
	score_feedback_label.scale = Vector2(0.96, 0.96)
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(score_feedback_label, "scale", Vector2(1.08, 1.08), 0.10)
	tween.tween_property(score_feedback_label, "scale", Vector2.ONE, 0.14)
	_pulse_control(score_label)
	_pulse_control(chips_value_label)
	_pulse_control(mult_value_label)


func _set_triggered_jokers(triggers: Array) -> void:
	last_triggered_joker_ids.clear()
	last_joker_trigger_messages.clear()
	for trigger in triggers:
		var joker_id := str(trigger.get("id", ""))
		if joker_id != "" and not last_triggered_joker_ids.has(joker_id):
			last_triggered_joker_ids.append(joker_id)
		var message := str(trigger.get("message", trigger.get("title", "")))
		if message != "":
			last_joker_trigger_messages.append(message)
		if joker_id != "":
			var entry: Dictionary = round_joker_trigger_counts.get(joker_id, {
				"title": str(trigger.get("title", "")),
				"count": 0,
			})
			entry["count"] = int(entry["count"]) + 1
			round_joker_trigger_counts[joker_id] = entry


func _render_score_steps(score_result: Dictionary) -> void:
	_clear_children(score_steps_container)
	if score_result.is_empty():
		score_steps_container.visible = false
		return

	score_steps_container.visible = true
	score_steps_container.add_child(_make_score_step_label(HandLevelRulesScript.label_with_level(score_result, hand_levels), Color(0.18, 0.14, 0.24), Color(0.54, 0.40, 0.74)))
	score_steps_container.add_child(_make_score_step_label("筹码 %d" % score_result["chips"], Color(0.05, 0.16, 0.26), Color(0.05, 0.37, 0.78)))
	score_steps_container.add_child(_make_score_step_label("倍率 %s" % NumberFormatterScript.format_number(float(score_result["mult"])), Color(0.24, 0.07, 0.07), Color(0.80, 0.10, 0.10)))
	score_steps_container.add_child(_make_score_step_label("+%d 分" % score_result["score"], Color(0.24, 0.18, 0.05), Color(0.80, 0.54, 0.08)))
	var triggers: Array = score_result.get("joker_triggers", [])
	if triggers.size() == 1:
		score_steps_container.add_child(_make_score_step_label("触发 " + str(triggers[0].get("title", "")), Color(0.16, 0.10, 0.24), Color(0.68, 0.48, 0.94)))
	elif triggers.size() > 1:
		score_steps_container.add_child(_make_score_step_label("小丑 x%d" % triggers.size(), Color(0.16, 0.10, 0.24), Color(0.68, 0.48, 0.94)))


func _render_joker_trigger_feed(triggers: Array) -> void:
	_clear_children(joker_trigger_container)
	if triggers.is_empty():
		joker_trigger_container.visible = false
		return

	joker_trigger_container.visible = true
	for trigger in triggers:
		var label := _make_score_step_label("★ " + str(trigger.get("message", trigger.get("title", ""))), Color(0.16, 0.10, 0.24), Color(0.78, 0.56, 1.0))
		label.custom_minimum_size = Vector2(206, 34)
		label.add_theme_font_size_override("font_size", 15)
		joker_trigger_container.add_child(label)
		_pulse_control(label)


func _render_scored_cards(cards: Array) -> void:
	_clear_children(scored_cards_container)
	if cards.is_empty():
		scored_cards_container.visible = false
		return

	scored_cards_container.visible = true
	for card_data in cards:
		var label := Label.new()
		label.text = CardFormatterScript.compact_text(card_data)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.custom_minimum_size = Vector2(56, 32)
		label.add_theme_font_size_override("font_size", 18)
		label.add_theme_color_override("font_color", Color(0.84, 0.06, 0.08) if card_data.is_red() else Color(0.94, 0.95, 0.90))
		label.add_theme_stylebox_override("normal", _label_card_style(Color(0.98, 0.96, 0.90) if card_data.is_red() else Color(0.09, 0.13, 0.15), Color(0.80, 0.62, 0.30)))
		scored_cards_container.add_child(label)


func _make_score_step_label(text: String, bg_color: Color, border_color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.custom_minimum_size = Vector2(116, 34)
	label.add_theme_font_size_override("font_size", 17)
	label.add_theme_color_override("font_color", Color(0.94, 0.95, 0.90))
	label.add_theme_stylebox_override("normal", _label_card_style(bg_color, border_color))
	return label


func _pulse_control(control: Control) -> void:
	if not is_instance_valid(control):
		return
	control.scale = Vector2(0.95, 0.95)
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(control, "scale", Vector2(1.10, 1.10), 0.09)
	tween.tween_property(control, "scale", Vector2.ONE, 0.13)


func _start_new_run() -> void:
	round_number = RoundRulesScript.STARTING_ROUND
	money = RoundRulesScript.STARTING_MONEY
	run_deck_cards = DeckScript.standard_cards()
	game_phase = GamePhase.ROUND
	owned_jokers.clear()
	shop_offers.clear()
	last_score_result.clear()
	last_round_summary.clear()
	shop_event_message = ""
	round_joker_trigger_counts.clear()
	_reset_hand_levels()
	discard_bonus_mult = 0
	pending_discard_triggers.clear()
	last_triggered_joker_ids.clear()
	last_joker_trigger_messages.clear()
	target_score = RoundRulesScript.target_for_round(round_number)
	_start_round()


func _reset_hand_levels() -> void:
	hand_levels = HandLevelRulesScript.fresh_levels()


func _start_round() -> void:
	current_score = 0
	target_score = RoundRulesScript.target_for_round(round_number)
	hands_left = RoundRulesScript.HANDS_PER_ROUND
	discards_left = RoundRulesScript.DISCARDS_PER_ROUND
	game_phase = GamePhase.ROUND
	discard_bonus_mult = 0
	pending_discard_triggers.clear()
	last_triggered_joker_ids.clear()
	last_joker_trigger_messages.clear()
	round_joker_trigger_counts.clear()
	shop_event_message = ""
	shop_panel.visible = false
	shop_offers.clear()
	deck.reset_from_cards(run_deck_cards)
	deck.shuffle()
	hand.clear()
	selected_indices.clear()
	_draw_to_hand_size()
	_render_score_steps({})
	_render_joker_trigger_feed([])
	_render_scored_cards([])
	_set_score_feedback("第 %d 关开始" % round_number, Color(0.98, 0.83, 0.38))
	_set_status("第 %d 关：在出牌次数用完前至少得到 %d 分。" % [round_number, target_score])
	_refresh_ui()


func _draw_to_hand_size() -> void:
	var needed := HAND_SIZE - hand.size()
	if needed > 0:
		hand.append_array(deck.draw(needed))
	_sort_hand_by_rank()


func _sort_hand_by_rank() -> void:
	hand.sort_custom(func(a, b): return a.rank > b.rank if a.rank != b.rank else a.suit < b.suit)


func _refresh_ui() -> void:
	round_label.text = "%d/%d" % [round_number, max_rounds]
	target_label.text = str(target_score)
	score_label.text = str(current_score)
	hand_label.text = str(hands_left)
	discard_label.text = str(discards_left)
	money_label.text = "$%d" % money
	deck_label.text = str(deck.remaining())
	selected_label.text = "%d/%d" % [selected_indices.size(), MAX_PLAYED_CARDS]
	progress_bar.max_value = max(target_score, 1)
	progress_bar.value = clamp(current_score, 0, target_score)
	_update_preview()
	_update_last_score()
	_update_phase_ui()
	play_button.visible = game_phase == GamePhase.ROUND
	play_button.disabled = game_phase != GamePhase.ROUND or selected_indices.is_empty()
	play_button.tooltip_text = "打出当前选择" if not play_button.disabled else "先选择手牌"
	discard_button.visible = game_phase == GamePhase.ROUND
	discard_button.disabled = game_phase != GamePhase.ROUND or selected_indices.is_empty() or discards_left <= 0
	discard_button.tooltip_text = "弃掉当前选择并补牌" if not discard_button.disabled else "先选择手牌，且需要有弃牌次数"
	next_round_button.visible = game_phase == GamePhase.SHOP
	next_round_button.tooltip_text = "保留金币，进入下一关"
	refresh_shop_button.visible = game_phase == GamePhase.SHOP
	refresh_shop_button.text = "刷新商品 $%d" % ShopServiceScript.REFRESH_COST
	refresh_shop_button.disabled = money < ShopServiceScript.REFRESH_COST
	refresh_shop_button.tooltip_text = "花费 $%d 重新生成商品" % ShopServiceScript.REFRESH_COST if money >= ShopServiceScript.REFRESH_COST else "金币不足，无法刷新"
	new_run_button.visible = game_phase != GamePhase.ROUND
	play_view.visible = game_phase != GamePhase.SHOP
	shop_view.visible = game_phase == GamePhase.SHOP
	_render_hand()
	_render_jokers()
	_render_shop()


func _update_phase_ui() -> void:
	match game_phase:
		GamePhase.ROUND:
			phase_label.text = "选牌阶段"
			phase_label.add_theme_color_override("font_color", Color(0.98, 0.83, 0.38))
			end_state_panel.visible = false
		GamePhase.SHOP:
			phase_label.text = "商店阶段"
			phase_label.add_theme_color_override("font_color", Color(0.98, 0.83, 0.38))
			end_state_panel.visible = false
		GamePhase.GAME_OVER:
			phase_label.text = "挑战失败"
			phase_label.add_theme_color_override("font_color", Color(1.0, 0.32, 0.28))
			end_state_panel.visible = true
			end_state_title_label.text = "挑战失败"
			end_state_title_label.add_theme_color_override("font_color", Color(1.0, 0.32, 0.28))
			end_state_body_label.text = "本关得分 %d/%d。调整出牌顺序、利用弃牌找牌，或购买更适合的牌型加成。" % [current_score, target_score]
		GamePhase.COMPLETE:
			phase_label.text = "通关完成"
			phase_label.add_theme_color_override("font_color", Color(0.52, 1.0, 0.62))
			end_state_panel.visible = true
			end_state_title_label.text = "通关完成"
			end_state_title_label.add_theme_color_override("font_color", Color(0.52, 1.0, 0.62))
			end_state_body_label.text = "你完成了全部 %d 关，最终金币 $%d。" % [max_rounds, money]


func _render_hand() -> void:
	_clear_children(hand_container)
	var card_size := _responsive_card_size()
	for index in range(hand.size()):
		var card_data = hand[index]
		var selected := selected_indices.has(index)
		var slot := MarginContainer.new()
		slot.custom_minimum_size = Vector2(card_size.x, card_size.y + CARD_SELECTED_LIFT)
		slot.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		slot.add_theme_constant_override("margin_top", 0 if selected else CARD_SELECTED_LIFT)
		slot.add_theme_constant_override("margin_bottom", CARD_SELECTED_LIFT if selected else 0)

		var card := Button.new()
		card.text = CardFormatterScript.face_text(card_data)
		card.toggle_mode = true
		card.button_pressed = selected
		card.disabled = game_phase != GamePhase.ROUND
		card.custom_minimum_size = card_size
		card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		card.tooltip_text = CardFormatterScript.tooltip_text(card_data)
		card.add_theme_font_size_override("font_size", int(clamp(card_size.x * 0.26, 16.0, 26.0)))
		card.add_theme_stylebox_override("normal", _card_style(card_data, selected, false))
		card.add_theme_stylebox_override("hover", _card_style(card_data, selected, true))
		card.add_theme_stylebox_override("pressed", _card_style(card_data, true, false))
		card.add_theme_stylebox_override("focus", _card_style(card_data, true, true))
		var text_color := Color(0.80, 0.05, 0.08) if card_data.is_red() else Color(0.04, 0.06, 0.08)
		_apply_button_text_color(card, text_color)
		card.pivot_offset = card_size * 0.5
		card.pressed.connect(_on_card_pressed.bind(index))
		slot.add_child(card)
		hand_container.add_child(slot)


func _render_jokers() -> void:
	_clear_children(joker_container)
	if owned_jokers.is_empty():
		var empty := Label.new()
		empty.text = "暂无小丑牌"
		joker_container.add_child(empty)
		return

	for joker in owned_jokers:
		var triggered := last_triggered_joker_ids.has(joker.id)
		var item := _make_owned_joker_card(joker, triggered)
		joker_container.add_child(item)
		if triggered:
			_pulse_control(item)


func _render_shop() -> void:
	_clear_children(shop_panel)
	shop_panel.visible = game_phase == GamePhase.SHOP
	if game_phase != GamePhase.SHOP:
		return

	var title := Label.new()
	title.text = "小丑牌槽位 %d/%d  ·  牌组 %d 张  ·  金币 $%d" % [owned_jokers.size(), JokerManagerScript.MAX_JOKERS, run_deck_cards.size(), money]
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(0.98, 0.83, 0.38))
	shop_panel.add_child(title)

	var hint := Label.new()
	hint.text = "选择一张强化牌，刷新商品，或保留金币进入下一关。"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_color_override("font_color", Color(0.72, 0.78, 0.72))
	shop_panel.add_child(hint)

	if shop_event_message != "":
		shop_panel.add_child(_make_shop_event_label(shop_event_message, shop_event_color))

	if not last_round_summary.is_empty():
		shop_panel.add_child(_make_round_summary_panel())

	if shop_offers.is_empty():
		var empty := Label.new()
		empty.text = "商店暂无新小丑牌，可以直接进入下一关。"
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty.add_theme_color_override("font_color", Color(0.90, 0.94, 0.86))
		shop_panel.add_child(empty)
		return

	var offers_grid := GridContainer.new()
	offers_grid.columns = 3
	offers_grid.add_theme_constant_override("h_separation", 12)
	offers_grid.add_theme_constant_override("v_separation", 12)
	offers_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shop_panel.add_child(offers_grid)

	for index in range(shop_offers.size()):
		var offer: Dictionary = shop_offers[index]
		offers_grid.add_child(_make_shop_offer_card(index, offer))


func _make_round_summary_panel() -> PanelContainer:
	var panel := _make_panel(Vector2(0, 96), Color(0.07, 0.12, 0.13))
	var body := GridContainer.new()
	body.columns = 4
	body.add_theme_constant_override("h_separation", 10)
	body.add_theme_constant_override("v_separation", 6)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_child(body)

	body.add_child(_make_summary_stat("本关得分", "%d/%d" % [last_round_summary.get("score", 0), last_round_summary.get("target", 0)], Color(0.98, 0.83, 0.38)))
	body.add_child(_make_summary_stat("奖励", "$%d" % last_round_summary.get("reward", 0), Color(1.0, 0.64, 0.04)))
	body.add_child(_make_summary_stat("高频小丑", str(last_round_summary.get("top_joker", "无")), Color(0.86, 0.70, 1.0)))
	body.add_child(_make_summary_stat("下一关", "%d 分" % last_round_summary.get("next_target", 0), Color(0.58, 0.78, 1.0)))
	return panel


func _make_summary_stat(title: String, value: String, color: Color) -> PanelContainer:
	var panel := _make_panel(Vector2(130, 60), Color(0.08, 0.15, 0.15))
	var body := VBoxContainer.new()
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	body.add_theme_constant_override("separation", 2)
	panel.add_child(body)

	var title_label := Label.new()
	title_label.text = title
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 14)
	title_label.add_theme_color_override("font_color", Color(0.82, 0.86, 0.80))
	body.add_child(title_label)

	var value_label := Label.new()
	value_label.text = value
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	value_label.add_theme_font_size_override("font_size", 18)
	value_label.add_theme_color_override("font_color", color)
	body.add_child(value_label)
	return panel


func _make_owned_joker_card(joker, triggered: bool) -> PanelContainer:
	var bg_color := Color(0.30, 0.18, 0.08) if triggered else Color(0.19, 0.13, 0.28)
	var border_color := Color(0.98, 0.72, 0.18) if triggered else Color(0.54, 0.40, 0.74)
	var card := _make_panel(Vector2(184, 116), bg_color)
	card.add_theme_stylebox_override("panel", _flat_style(bg_color, border_color, 8))
	card.tooltip_text = joker.description

	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 8)
	card.add_child(body)

	body.add_child(_make_joker_art_rect(joker, Vector2(50, 76)))

	var text_box := VBoxContainer.new()
	text_box.add_theme_constant_override("separation", 2)
	text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(text_box)

	var title := Label.new()
	title.text = "%s%s" % ["触发! " if triggered else "", joker.title]
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.add_theme_font_size_override("font_size", 15)
	title.add_theme_color_override("font_color", Color(1.0, 0.93, 0.58) if triggered else Color(0.95, 0.90, 0.76))
	text_box.add_child(title)

	var meta := Label.new()
	meta.text = "%s · %s" % [joker.rarity, JokerFormatterScript.type_label(joker.effect_type)]
	meta.add_theme_font_size_override("font_size", 12)
	meta.add_theme_color_override("font_color", Color(0.78, 0.72, 0.90))
	text_box.add_child(meta)

	var description := Label.new()
	description.text = joker.description
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.add_theme_font_size_override("font_size", 12)
	description.add_theme_color_override("font_color", Color(0.88, 0.84, 0.74))
	description.size_flags_vertical = Control.SIZE_EXPAND_FILL
	text_box.add_child(description)

	return card


func _make_shop_offer_card(index: int, offer: Dictionary) -> PanelContainer:
	var can_buy: bool = ShopServiceScript.can_buy_offer(offer, money, owned_jokers.size(), hand_levels, run_deck_cards)
	var bg_color: Color = Color(0.09, 0.12, 0.17) if can_buy else Color(0.08, 0.09, 0.10)
	var border_color: Color = ShopServiceScript.offer_type_color(offer)
	var card := _make_panel(Vector2(220, 238), bg_color)
	card.add_theme_stylebox_override("panel", _flat_style(bg_color, border_color, 8))
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 6)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_child(body)

	var icon := _make_shop_offer_icon(offer)
	body.add_child(icon)

	var tag := Label.new()
	tag.text = ShopServiceScript.offer_type_label(offer)
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.add_theme_font_size_override("font_size", 14)
	tag.add_theme_color_override("font_color", Color(0.96, 0.94, 0.86))
	tag.add_theme_stylebox_override("normal", _label_card_style(border_color.darkened(0.45), border_color))
	body.add_child(tag)

	var title := Label.new()
	title.text = ShopServiceScript.offer_title(offer)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 21)
	title.add_theme_color_override("font_color", Color(0.98, 0.83, 0.38))
	body.add_child(title)

	var description := Label.new()
	description.text = ShopServiceScript.offer_description(offer)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.add_theme_color_override("font_color", Color(0.88, 0.92, 0.86))
	description.custom_minimum_size = Vector2(0, 44)
	description.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(description)

	var meta := Label.new()
	meta.text = ShopServiceScript.offer_meta_line(offer, owned_jokers.size(), hand_levels)
	meta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	meta.add_theme_font_size_override("font_size", 14)
	meta.add_theme_color_override("font_color", Color(0.72, 0.78, 0.72))
	body.add_child(meta)

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	footer.add_theme_constant_override("separation", 8)
	body.add_child(footer)

	var price := Label.new()
	price.text = "$%d" % ShopServiceScript.offer_price(offer)
	price.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	price.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	price.custom_minimum_size = Vector2(48, 36)
	price.add_theme_font_size_override("font_size", 20)
	price.add_theme_color_override("font_color", Color(1.0, 0.64, 0.04))
	price.add_theme_stylebox_override("normal", _label_card_style(Color(0.16, 0.12, 0.04), Color(0.62, 0.42, 0.06)))
	footer.add_child(price)

	var block_reason := ShopServiceScript.block_reason(offer, money, owned_jokers.size(), hand_levels, run_deck_cards)
	var buy := Button.new()
	buy.text = "买入" if can_buy else block_reason
	buy.disabled = not can_buy
	buy.custom_minimum_size = Vector2(96, 36)
	buy.tooltip_text = "购买 %s" % ShopServiceScript.offer_title(offer) if can_buy else block_reason
	buy.pressed.connect(_on_buy_shop_offer_pressed.bind(index))
	footer.add_child(buy)

	return card


func _make_shop_offer_icon(offer: Dictionary) -> TextureRect:
	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(54, 54)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture = _shop_offer_icon_texture(offer)
	return icon


func _shop_offer_icon_texture(offer: Dictionary) -> Texture2D:
	match str(offer.get("kind", "")):
		"joker":
			return _joker_art_texture(offer.get("joker", null))
		"upgrade":
			return SHOP_UPGRADE_ICON
		"deck_add":
			return SHOP_ADD_CARD_ICON
		"deck_remove":
			return SHOP_REMOVE_CARD_ICON
		"deck_copy":
			return SHOP_COPY_CARD_ICON
		_:
			return SHOP_JOKER_ICON


func _make_joker_art_rect(joker, size: Vector2) -> TextureRect:
	var art := TextureRect.new()
	art.custom_minimum_size = size
	art.texture = _joker_art_texture(joker)
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	return art


func _joker_art_texture(joker) -> Texture2D:
	if joker != null and str(joker.art_path) != "":
		var texture := load(str(joker.art_path))
		if texture is Texture2D:
			return texture
	return SHOP_JOKER_ICON


func _make_shop_event_label(text: String, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.custom_minimum_size = Vector2(0, 34)
	label.add_theme_font_size_override("font_size", 17)
	label.add_theme_color_override("font_color", color)
	label.add_theme_stylebox_override("normal", _label_card_style(Color(0.08, 0.13, 0.14), color.darkened(0.35)))
	return label


func _on_card_pressed(index: int) -> void:
	if game_phase != GamePhase.ROUND:
		return
	if selected_indices.has(index):
		selected_indices.erase(index)
		_set_selection_status()
	elif selected_indices.size() < MAX_PLAYED_CARDS:
		selected_indices.append(index)
		_set_selection_status()
	else:
		_set_status("最多只能选择 5 张牌。")
	_refresh_ui()


func _set_selection_status() -> void:
	if selected_indices.is_empty():
		_set_status("已清空选择。")
		return

	var result := ScoreManagerScript.calculate_hand_score(_selected_cards(), owned_jokers, _score_context())
	_set_status("已选择 %d/%d：%s，预计 %d 分。" % [
		selected_indices.size(),
		MAX_PLAYED_CARDS,
		HandLevelRulesScript.label_with_level(result, hand_levels),
		result["score"],
	])


func _on_play_pressed() -> void:
	if selected_indices.is_empty():
		return
	var played := _selected_cards()
	var score_result := ScoreManagerScript.calculate_hand_score(played, owned_jokers, _score_context())
	_set_triggered_jokers(score_result.get("joker_triggers", []))
	current_score += int(score_result["score"])
	last_score_result = score_result
	hands_left -= 1
	discard_bonus_mult = 0
	pending_discard_triggers.clear()
	_remove_selected_cards()
	_draw_to_hand_size()
	var message := "%s：筹码 %d x 倍率 %s = +%d，本关累计 %d/%d" % [
		HandLevelRulesScript.label_with_level(score_result, hand_levels),
		score_result["chips"],
		NumberFormatterScript.format_number(float(score_result["mult"])),
		score_result["score"],
		current_score,
		target_score,
	]
	if not score_result["joker_messages"].is_empty():
		message += " | " + ", ".join(score_result["joker_messages"])
	_set_status(message)
	_show_score_feedback(score_result, played)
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
	var discard_result := JokerManagerScript.on_discard(owned_jokers)
	discard_bonus_mult += int(discard_result["mult_bonus"])
	pending_discard_triggers.append_array(discard_result.get("triggers", []))
	_set_triggered_jokers(discard_result.get("triggers", []))
	_render_joker_trigger_feed(discard_result.get("triggers", []))
	var message := "已弃掉选中的牌。"
	if not discard_result["messages"].is_empty():
		message += " " + ", ".join(discard_result["messages"])
	_set_score_feedback("弃牌蓄力 +%d 倍率" % discard_bonus_mult, Color(0.58, 0.78, 1.0))
	if discard_bonus_mult <= 0:
		_set_score_feedback("已弃牌", Color(0.90, 0.94, 0.86))
	_set_status(message)
	_refresh_ui()


func _selected_cards() -> Array:
	var played: Array = []
	for index in selected_indices:
		played.append(hand[index])
	return played


func _score_context() -> Dictionary:
	return {
		"is_first_hand": RoundRulesScript.is_first_hand(hands_left),
		"is_last_hand": RoundRulesScript.is_last_hand(hands_left),
		"discard_bonus_mult": discard_bonus_mult,
		"discard_bonus_triggers": pending_discard_triggers,
		"hand_levels": hand_levels,
	}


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
	if won:
		var reward := RoundRulesScript.reward_for_hands_left(hands_left)
		money += reward
		var growth_messages := JokerManagerScript.on_round_won(owned_jokers)
		last_round_summary = {
			"score": current_score,
			"target": target_score,
			"reward": reward,
			"top_joker": _top_triggered_joker_label(),
			"next_target": RoundRulesScript.target_for_round(min(round_number + 1, max_rounds)),
		}
		shop_offers = ShopServiceScript.generate_offers(owned_jokers, hand_levels, run_deck_cards)
		if round_number >= max_rounds:
			game_phase = GamePhase.COMPLETE
			_set_score_feedback("通关完成", Color(0.52, 1.0, 0.62))
			_set_status("通关完成！你完成了全部 %d 关，剩余金币 $%d。" % [max_rounds, money])
		else:
			game_phase = GamePhase.SHOP
			var message := "过关！获得 $%d。进入商店购买小丑牌，或直接下一关。" % reward
			if not growth_messages.is_empty():
				message += " " + ", ".join(growth_messages)
			_set_score_feedback("过关  +$%d" % reward, Color(0.52, 1.0, 0.62))
			_set_shop_event("过关奖励 +$%d，可在商店强化本局。" % reward, Color(0.52, 1.0, 0.62))
			_set_status(message)
	else:
		last_round_summary = {
			"score": current_score,
			"target": target_score,
			"reward": 0,
			"top_joker": _top_triggered_joker_label(),
			"next_target": target_score,
		}
		game_phase = GamePhase.GAME_OVER
		_set_score_feedback("挑战失败", Color(1.0, 0.32, 0.28))
		_set_status("本轮失败。点击重新开始再试一次。")


func _advance_to_next_round() -> void:
	if game_phase != GamePhase.SHOP:
		return
	round_number += 1
	shop_event_message = ""
	_start_round()


func _top_triggered_joker_label() -> String:
	var best_title := "无"
	var best_count := 0
	for entry in round_joker_trigger_counts.values():
		var count := int(entry.get("count", 0))
		if count > best_count:
			best_count = count
			best_title = "%s x%d" % [entry.get("title", "小丑牌"), count]
	return best_title


func _on_buy_shop_offer_pressed(index: int) -> void:
	if index < 0 or index >= shop_offers.size():
		return
	var offer: Dictionary = shop_offers[index]
	if not ShopServiceScript.can_buy_offer(offer, money, owned_jokers.size(), hand_levels, run_deck_cards):
		var block_reason := ShopServiceScript.block_reason(offer, money, owned_jokers.size(), hand_levels, run_deck_cards)
		_set_shop_event("无法购买：%s。" % block_reason, Color(1.0, 0.32, 0.28))
		_set_status("无法购买：%s。" % block_reason)
		_refresh_ui()
		return

	if offer.get("kind", "") == "joker":
		_buy_joker_offer(index, offer)
	elif offer.get("kind", "") == "upgrade":
		_buy_upgrade_offer(index, offer)
	elif str(offer.get("kind", "")).begins_with("deck_"):
		_buy_deck_offer(index, offer)


func _buy_joker_offer(index: int, offer: Dictionary) -> void:
	var joker = offer["joker"]
	money -= ShopServiceScript.offer_price(offer)
	owned_jokers.append(joker)
	shop_offers.remove_at(index)
	_set_score_feedback("购买：%s" % joker.title, Color(0.98, 0.83, 0.38))
	_set_shop_event("已购买 %s，下一次出牌会参与结算。" % joker.title, Color(0.98, 0.83, 0.38))
	_set_status("已购买 %s。" % joker.title)
	_refresh_ui()


func _buy_upgrade_offer(index: int, offer: Dictionary) -> void:
	var hand_name := str(offer.get("hand_name", ""))
	var next_level := int(hand_levels.get(hand_name, 1)) + 1
	money -= ShopServiceScript.offer_price(offer)
	hand_levels[hand_name] = min(next_level, HandLevelRulesScript.MAX_LEVEL)
	shop_offers.remove_at(index)
	_set_score_feedback("%s Lv.%d" % [HandLevelRulesScript.display_name(hand_name), hand_levels[hand_name]], Color(0.52, 1.0, 0.62))
	_set_shop_event("%s 已升至 Lv.%d。" % [HandLevelRulesScript.display_name(hand_name), hand_levels[hand_name]], Color(0.52, 1.0, 0.62))
	_set_status("已升级 %s 至 Lv.%d。该牌型永久 +%d 筹码、+%d 倍率。" % [HandLevelRulesScript.display_name(hand_name), hand_levels[hand_name], HandLevelRulesScript.CHIPS_STEP, HandLevelRulesScript.MULT_STEP])
	_refresh_ui()


func _buy_deck_offer(index: int, offer: Dictionary) -> void:
	money -= ShopServiceScript.offer_price(offer)
	shop_offers.remove_at(index)
	var message := ""
	match str(offer.get("kind", "")):
		"deck_add":
			var card = offer.get("card", null)
			if card != null:
				run_deck_cards.append(card.copy())
				message = "已向牌组加入 %s。" % CardFormatterScript.tooltip_text(card)
		"deck_remove":
			var removed = _remove_low_card_from_run_deck()
			if removed != null:
				message = "已从牌组移除 %s。" % CardFormatterScript.compact_text(removed)
		"deck_copy":
			var copied = _copy_random_card_to_run_deck()
			if copied != null:
				message = "已复制 %s 加入牌组。" % CardFormatterScript.compact_text(copied)
	if message == "":
		message = "牌组已调整。"
	_set_score_feedback("牌组调整", Color(0.98, 0.83, 0.38))
	_set_shop_event("%s 当前牌组 %d 张。" % [message, run_deck_cards.size()], Color(0.98, 0.83, 0.38))
	_set_status(message)
	_refresh_ui()


func _remove_low_card_from_run_deck():
	if run_deck_cards.is_empty():
		return null
	var best_index := 0
	for index in range(1, run_deck_cards.size()):
		var current = run_deck_cards[index]
		var best = run_deck_cards[best_index]
		if current.score_value() < best.score_value():
			best_index = index
		elif current.score_value() == best.score_value() and current.rank < best.rank:
			best_index = index
	var removed = run_deck_cards[best_index]
	run_deck_cards.remove_at(best_index)
	return removed


func _copy_random_card_to_run_deck():
	if run_deck_cards.is_empty():
		return null
	var source = run_deck_cards.pick_random()
	var copied = source.copy()
	run_deck_cards.append(copied)
	return copied


func _on_refresh_shop_pressed() -> void:
	if game_phase != GamePhase.SHOP:
		return
	if money < ShopServiceScript.REFRESH_COST:
		_set_shop_event("金币不足，无法刷新商店。", Color(1.0, 0.32, 0.28))
		_set_status("金币不足，无法刷新商店。")
		_refresh_ui()
		return

	money -= ShopServiceScript.REFRESH_COST
	shop_offers = ShopServiceScript.generate_offers(owned_jokers, hand_levels, run_deck_cards)
	_set_score_feedback("商店刷新", Color(0.98, 0.83, 0.38))
	_set_shop_event("商店已刷新，花费 $%d。" % ShopServiceScript.REFRESH_COST, Color(0.98, 0.83, 0.38))
	_set_status("商店已刷新，花费 $%d。" % ShopServiceScript.REFRESH_COST)
	_refresh_ui()


func _update_preview() -> void:
	if selected_indices.is_empty():
		preview_label.text = "本手预览：未选择"
		chips_value_label.text = "0"
		mult_value_label.text = "0"
		hand_type_label.text = "未选择"
		return

	var selected := _selected_cards()
	var result := ScoreManagerScript.calculate_hand_score(selected, owned_jokers, _score_context())
	chips_value_label.text = str(result["chips"])
	mult_value_label.text = NumberFormatterScript.format_number(float(result["mult"]))
	hand_type_label.text = HandLevelRulesScript.label_with_level(result, hand_levels)
	preview_label.text = "本手预览：%s  筹码 %d x 倍率 %s = %d" % [
		HandLevelRulesScript.label_with_level(result, hand_levels),
		result["chips"],
		NumberFormatterScript.format_number(float(result["mult"])),
		result["score"],
	]


func _update_last_score() -> void:
	if last_score_result.is_empty():
		last_score_label.text = "上次出牌：暂无"
		return

	last_score_label.text = "上次出牌：%s  基础 %d + 牌面 %d，筹码 %d x 倍率 %s = %d" % [
		HandLevelRulesScript.label_with_level(last_score_result, hand_levels),
		last_score_result["base_chips"],
		last_score_result["card_chips"],
		last_score_result["chips"],
		NumberFormatterScript.format_number(float(last_score_result["mult"])),
		last_score_result["score"],
	]


func _responsive_card_size() -> Vector2:
	var available_width: float = max(hand_container.size.x, 760.0)
	var gap_total: float = max(HAND_SIZE - 1, 0) * 8.0
	var width: float = floor((available_width - gap_total) / HAND_SIZE)
	width = clamp(width, 78.0, 104.0)
	return Vector2(width, width * 1.38)


func _card_style(card_data, selected: bool, hover: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.98, 0.96, 0.90)
	if selected:
		style.bg_color = Color(1.0, 0.90, 0.52)
	elif hover:
		style.bg_color = Color(1.0, 0.98, 0.88)

	style.border_color = Color(0.74, 0.65, 0.44)
	if card_data.is_red():
		style.border_color = Color(0.86, 0.36, 0.34)
	if selected:
		style.border_color = Color(0.95, 0.64, 0.08)
	style.set_border_width_all(4 if selected else 2)
	style.set_corner_radius_all(8)
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.28)
	style.shadow_size = 6
	style.shadow_offset = Vector2(2, 4)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style


func _label_card_style(bg_color: Color, border_color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg_color
	style.border_color = border_color
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style


func _clear_children(node: Node) -> void:
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()
