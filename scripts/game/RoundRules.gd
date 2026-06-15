extends RefCounted
class_name RoundRules

const BASE_REWARD := 4
const TARGETS := [300, 450, 680, 1020, 1500, 2200, 3200, 4650]


static func target_for_round(round_number: int) -> int:
	if round_number >= 1 and round_number <= TARGETS.size():
		return TARGETS[round_number - 1]
	return int(round(float(TARGETS[-1]) * pow(1.45, round_number - TARGETS.size())))


static func reward_for_hands_left(hands_left: int) -> int:
	return BASE_REWARD + min(hands_left, 3)
