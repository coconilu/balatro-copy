extends RefCounted
class_name HandEvaluator

const HAND_VALUES := {
	"High Card": {"chips": 5, "mult": 1},
	"Pair": {"chips": 10, "mult": 2},
	"Two Pair": {"chips": 20, "mult": 2},
	"Three of a Kind": {"chips": 30, "mult": 3},
	"Straight": {"chips": 30, "mult": 4},
	"Flush": {"chips": 35, "mult": 4},
	"Full House": {"chips": 40, "mult": 4},
	"Four of a Kind": {"chips": 60, "mult": 7},
	"Straight Flush": {"chips": 100, "mult": 8},
}


static func evaluate(cards: Array[CardData]) -> Dictionary:
	if cards.is_empty():
		return _result("No Hand")

	var rank_counts := {}
	var suit_counts := {}
	var ranks: Array[int] = []
	for card in cards:
		rank_counts[card.rank] = rank_counts.get(card.rank, 0) + 1
		suit_counts[card.suit] = suit_counts.get(card.suit, 0) + 1
		ranks.append(card.rank)

	var group_counts := rank_counts.values()
	group_counts.sort()
	group_counts.reverse()

	var pair_count := 0
	for count in group_counts:
		if int(count) == 2:
			pair_count += 1

	var is_flush := cards.size() == 5 and suit_counts.size() == 1
	var is_straight := cards.size() == 5 and _is_straight(ranks)
	var max_kind := int(group_counts[0])

	if is_flush and is_straight:
		return _result("Straight Flush")
	if max_kind == 4:
		return _result("Four of a Kind")
	if max_kind == 3 and pair_count == 1:
		return _result("Full House")
	if is_flush:
		return _result("Flush")
	if is_straight:
		return _result("Straight")
	if max_kind == 3:
		return _result("Three of a Kind")
	if pair_count == 2:
		return _result("Two Pair")
	if pair_count == 1:
		return _result("Pair")
	return _result("High Card")


static func _is_straight(ranks: Array[int]) -> bool:
	var unique: Array[int] = []
	for rank in ranks:
		if not unique.has(rank):
			unique.append(rank)
	if unique.size() != 5:
		return false

	unique.sort()
	if unique == [2, 3, 4, 5, 14]:
		return true

	for i in range(1, unique.size()):
		if unique[i] != unique[0] + i:
			return false
	return true


static func _result(hand_name: String) -> Dictionary:
	var values := HAND_VALUES.get(hand_name, {"chips": 0, "mult": 0})
	return {
		"name": hand_name,
		"chips": values["chips"],
		"mult": values["mult"],
	}
