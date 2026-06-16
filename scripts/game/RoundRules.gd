extends RefCounted
class_name RoundRules

const STARTING_ROUND := 1
const STARTING_MONEY := 4
const MAX_ROUNDS := 8
const HANDS_PER_ROUND := 4
const DISCARDS_PER_ROUND := 3
const BASE_REWARD := 4
const TARGETS := [300, 450, 680, 1020, 1500, 2200, 3200, 4650]


static func target_for_round(round_number: int) -> int:
	if round_number >= 1 and round_number <= TARGETS.size():
		return TARGETS[round_number - 1]
	return int(round(float(TARGETS[-1]) * pow(1.45, round_number - TARGETS.size())))


static func reward_for_hands_left(hands_left: int) -> int:
	return BASE_REWARD + min(hands_left, 3)


static func is_first_hand(hands_left: int) -> bool:
	return hands_left == HANDS_PER_ROUND


static func is_last_hand(hands_left: int) -> bool:
	return hands_left == 1
