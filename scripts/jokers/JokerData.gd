extends Resource
class_name JokerData

var id := ""
var title := ""
var description := ""
var price := 3
var rarity := "普通"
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
			"id": "flat_chips",
			"title": "红利小丑",
			"description": "每次出牌 +30 筹码。",
			"price": 3,
			"rarity": "普通",
			"effect_type": "flat_chips",
			"chips": 30,
		}),
		_from_config({
			"id": "flat_mult",
			"title": "倍率小丑",
			"description": "每次出牌 +4 倍率。",
			"price": 4,
			"rarity": "普通",
			"effect_type": "flat_mult",
			"mult": 4,
		}),
		_from_config({
			"id": "heart_collector",
			"title": "红心收藏家",
			"description": "每张红心 +8 筹码。",
			"price": 5,
			"rarity": "进阶",
			"effect_type": "suit_chips",
			"suit": 0,
			"chips": 8,
		}),
		_from_config({
			"id": "even_oddity",
			"title": "偶数偏执",
			"description": "每张偶数牌 +2 倍率。",
			"price": 5,
			"rarity": "进阶",
			"effect_type": "even_rank_mult",
			"mult": 2,
		}),
		_from_config({
			"id": "first_hand",
			"title": "首手奖励",
			"description": "本关第一次出牌 +50 筹码。",
			"price": 5,
			"rarity": "进阶",
			"effect_type": "first_hand_chips",
			"chips": 50,
		}),
		_from_config({
			"id": "discard_addict",
			"title": "弃牌成瘾",
			"description": "每次弃牌后，下一手 +3 倍率。",
			"price": 4,
			"rarity": "普通",
			"effect_type": "discard_next_mult",
			"mult": 3,
		}),
		_from_config({
			"id": "high_card_master",
			"title": "高牌大师",
			"description": "高牌牌型额外 +60 筹码。",
			"price": 6,
			"rarity": "稀有",
			"effect_type": "hand_chips",
			"hand_name": "High Card",
			"chips": 60,
		}),
		_from_config({
			"id": "adventurer",
			"title": "冒险家",
			"description": "若只剩最后一次出牌，+6 倍率。",
			"price": 5,
			"rarity": "进阶",
			"effect_type": "last_hand_mult",
			"mult": 6,
		}),
	]


static func _from_config(config: Dictionary):
	var script: Script = load("res://scripts/jokers/JokerData.gd")
	var joker = script.new()
	joker.id = config.get("id", "")
	joker.title = config.get("title", "")
	joker.description = config.get("description", "")
	joker.price = config.get("price", 3)
	joker.rarity = config.get("rarity", "普通")
	joker.effect_type = config.get("effect_type", "")
	joker.hand_name = config.get("hand_name", "")
	joker.suit = config.get("suit", -1)
	joker.chips = config.get("chips", 0)
	joker.mult = config.get("mult", 0)
	joker.mult_factor = config.get("mult_factor", 1.0)
	joker.chance = config.get("chance", 0.0)
	return joker
