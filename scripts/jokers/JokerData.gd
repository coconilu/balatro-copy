extends Resource
class_name JokerData

var id := ""
var title := ""
var description := ""
var price := 3
var effect_type := ""
var hand_name := ""
var suit := -1
var chips := 0
var mult := 0
var mult_factor := 1.0
var chance := 0.0


static func catalog() -> Array:
	return [
		_from_config({
			"id": "bonus",
			"title": "Bonus Joker",
			"description": "+20 chips on every played hand.",
			"price": 3,
			"effect_type": "flat_chips",
			"chips": 20,
		}),
		_from_config({
			"id": "mult",
			"title": "Multiplier Joker",
			"description": "+2 mult on every played hand.",
			"price": 4,
			"effect_type": "flat_mult",
			"mult": 2,
		}),
		_from_config({
			"id": "pair_expert",
			"title": "Pair Expert",
			"description": "+50 chips when the hand is Pair.",
			"price": 5,
			"effect_type": "hand_chips",
			"hand_name": "Pair",
			"chips": 50,
		}),
		_from_config({
			"id": "flush_fever",
			"title": "Flush Fever",
			"description": "x2 mult when the hand is Flush.",
			"price": 6,
			"effect_type": "hand_mult_factor",
			"hand_name": "Flush",
			"mult_factor": 2.0,
		}),
		_from_config({
			"id": "heart_luck",
			"title": "Heart Luck",
			"description": "Each Heart has a 50% chance to add +10 chips.",
			"price": 5,
			"effect_type": "suit_chance_chips",
			"suit": 0,
			"chips": 10,
			"chance": 0.5,
		}),
		_from_config({
			"id": "growing",
			"title": "Growing Joker",
			"description": "+1 mult, then gains +1 mult after each cleared round.",
			"price": 6,
			"effect_type": "growth_mult",
			"mult": 1,
		}),
	]


static func _from_config(config: Dictionary):
	var script: Script = load("res://scripts/jokers/JokerData.gd")
	var joker = script.new()
	joker.id = config.get("id", "")
	joker.title = config.get("title", "")
	joker.description = config.get("description", "")
	joker.price = config.get("price", 3)
	joker.effect_type = config.get("effect_type", "")
	joker.hand_name = config.get("hand_name", "")
	joker.suit = config.get("suit", -1)
	joker.chips = config.get("chips", 0)
	joker.mult = config.get("mult", 0)
	joker.mult_factor = config.get("mult_factor", 1.0)
	joker.chance = config.get("chance", 0.0)
	return joker
