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
var art_path := ""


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
		_from_config({
			"id": "spade_collector",
			"title": "黑桃收藏家",
			"description": "每张黑桃 +8 筹码。",
			"price": 5,
			"rarity": "进阶",
			"effect_type": "suit_chips",
			"suit": 3,
			"chips": 8,
		}),
		_from_config({
			"id": "diamond_collector",
			"title": "方块收藏家",
			"description": "每张方块 +8 筹码。",
			"price": 5,
			"rarity": "进阶",
			"effect_type": "suit_chips",
			"suit": 1,
			"chips": 8,
		}),
		_from_config({
			"id": "club_collector",
			"title": "梅花收藏家",
			"description": "每张梅花 +8 筹码。",
			"price": 5,
			"rarity": "进阶",
			"effect_type": "suit_chips",
			"suit": 2,
			"chips": 8,
		}),
		_from_config({
			"id": "pair_engine",
			"title": "对子引擎",
			"description": "一对牌型额外 +45 筹码。",
			"price": 5,
			"rarity": "进阶",
			"effect_type": "hand_chips",
			"hand_name": "Pair",
			"chips": 45,
		}),
		_from_config({
			"id": "straight_path",
			"title": "顺路人",
			"description": "顺子牌型额外 +70 筹码。",
			"price": 6,
			"rarity": "稀有",
			"effect_type": "hand_chips",
			"hand_name": "Straight",
			"chips": 70,
		}),
		_from_config({
			"id": "flush_multiplier",
			"title": "同花放大器",
			"description": "同花牌型倍率 x1.5。",
			"price": 7,
			"rarity": "稀有",
			"effect_type": "hand_mult_factor",
			"hand_name": "Flush",
			"mult_factor": 1.5,
		}),
		_from_config({
			"id": "full_house_broker",
			"title": "葫芦经纪人",
			"description": "葫芦牌型倍率 x1.4。",
			"price": 7,
			"rarity": "稀有",
			"effect_type": "hand_mult_factor",
			"hand_name": "Full House",
			"mult_factor": 1.4,
		}),
		_from_config({
			"id": "quad_anchor",
			"title": "四条锚点",
			"description": "四条牌型倍率 x2。",
			"price": 8,
			"rarity": "稀有",
			"effect_type": "hand_mult_factor",
			"hand_name": "Four of a Kind",
			"mult_factor": 2.0,
		}),
		_from_config({
			"id": "lucky_heart",
			"title": "幸运红心",
			"description": "每张红心有 50% 概率 +40 筹码。",
			"price": 6,
			"rarity": "稀有",
			"effect_type": "suit_chance_chips",
			"suit": 0,
			"chips": 40,
			"chance": 0.5,
		}),
		_from_config({
			"id": "growing_interest",
			"title": "滚利小丑",
			"description": "每次出牌 +当前成长倍率；每过一关成长 +1。",
			"price": 6,
			"rarity": "稀有",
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
	joker.rarity = config.get("rarity", "普通")
	joker.effect_type = config.get("effect_type", "")
	joker.hand_name = config.get("hand_name", "")
	joker.suit = config.get("suit", -1)
	joker.chips = config.get("chips", 0)
	joker.mult = config.get("mult", 0)
	joker.mult_factor = config.get("mult_factor", 1.0)
	joker.chance = config.get("chance", 0.0)
	joker.art_path = config.get("art_path", _default_art_path(joker))
	return joker


static func _default_art_path(joker) -> String:
	match joker.id:
		"flat_chips", "first_hand", "high_card_master":
			return "res://assets/ui/jokers/joker-chip-bonus.png"
		"flat_mult", "even_oddity", "flush_multiplier", "full_house_broker", "quad_anchor":
			return "res://assets/ui/jokers/joker-multiplier-magic.png"
		"heart_collector", "spade_collector", "diamond_collector", "club_collector", "lucky_heart":
			return "res://assets/ui/jokers/joker-heart-collector.png"
		"discard_addict":
			return "res://assets/ui/jokers/joker-discard-trickster.png"
		"pair_engine", "straight_path", "adventurer":
			return "res://assets/ui/jokers/joker-straight-path.png"
		"growing_interest":
			return "res://assets/ui/jokers/joker-growing-interest.png"
		_:
			return "res://assets/ui/joker-placeholder-prototype.png"
