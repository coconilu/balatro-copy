extends RefCounted
class_name JokerFormatter


static func type_label(effect_type: String) -> String:
	match effect_type:
		"flat_chips", "suit_chips", "hand_chips", "first_hand_chips":
			return "筹码"
		"flat_mult", "even_rank_mult", "last_hand_mult", "discard_next_mult", "growth_mult":
			return "倍率"
		"hand_mult_factor":
			return "牌型倍率"
		"suit_chance_chips":
			return "概率"
		_:
			return "特殊"


static func type_color(effect_type: String) -> Color:
	match effect_type:
		"flat_chips", "suit_chips", "hand_chips", "first_hand_chips":
			return Color(0.16, 0.52, 0.86)
		"flat_mult", "even_rank_mult", "last_hand_mult", "discard_next_mult", "growth_mult":
			return Color(0.86, 0.20, 0.20)
		"hand_mult_factor":
			return Color(0.64, 0.36, 0.86)
		"suit_chance_chips":
			return Color(0.86, 0.56, 0.18)
		_:
			return Color(0.42, 0.58, 0.48)
