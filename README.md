# Balatro Study Prototype

Godot 4.6 prototype for learning how to build a poker roguelike card game. This project is inspired by the genre loop, but uses original placeholder UI, names, and simple rules for study.

## Current MVP

Chinese design document and UI explanation: `docs/design_document_cn.md`.
Art asset workflow: `docs/art_pipeline_cn.md`.
Asset source shortlist: `docs/asset_sources_cn.md`.
Asset credit ledger: `docs/asset_credits.md`.
Playtest checklist: `docs/playtest_checklist_cn.md`.
Windows build notes: `docs/build_release_cn.md`.

- 52-card deck with shuffle and draw.
- 8-card hand.
- Select up to 5 cards.
- Play selected cards to score.
- Discard selected cards with limited discards.
- Poker hand evaluator:
  - High Card
  - Pair
  - Two Pair
  - Three of a Kind
  - Straight
  - Flush
  - Full House
  - Four of a Kind
  - Straight Flush
- Round targets scale over 8 rounds.
- Round rewards grant money.
- Shop appears after each cleared round.
- Up to 5 jokers can be owned.
- Poker hand levels start at Lv.1 and can be upgraded in the shop.
- Shop offers mix joker cards, hand upgrade cards, and deck-building cards.
- Deck-building shop cards can add an enhanced card, remove a low card, or copy an existing card.
- Enhanced cards can add chips and multiplier when scored.
- Keyboard actions are supported:
  - `1` to `8` select hand cards.
  - `Enter` plays the selected hand or advances from the shop.
  - `Backspace` / `Delete` discards selected cards.
- Eighteen starter jokers are implemented:
  - 红利小丑
  - 倍率小丑
  - 红心收藏家
  - 偶数偏执
  - 首手奖励
  - 弃牌成瘾
  - 高牌大师
  - 冒险家
  - 黑桃收藏家
  - 方块收藏家
  - 梅花收藏家
  - 对子引擎
  - 顺路人
  - 同花放大器
  - 葫芦经纪人
  - 四条锚点
  - 幸运红心
  - 滚利小丑

## How To Test

1. Open the folder in Godot 4.6.
2. Run the project. The main scene is `res://scenes/Main.tscn`.
3. Select cards in the hand row.
4. Use `出牌` to score or `弃牌` to redraw.
5. Clear the target score to enter the shop.
6. Buy jokers, hand upgrades, or deck-building cards if you have enough money.
7. Refresh or skip the shop, then press `跳过商店 / 下一关`.

## Smoke Test

Run the automated gameplay smoke test with Godot 4.6:

```powershell
& 'E:\dev\game_studio\Godot_v4.6.3-stable_mono_win64\Godot_v4.6.3-stable_mono_win64_console.exe' --path 'E:\dev\game_studio\games\balatro-2' --headless --script 'res://tests/smoke_test.gd'
```

Run the Phase 1 rules/service boundary test:

```powershell
& 'E:\dev\game_studio\Godot_v4.6.3-stable_mono_win64\Godot_v4.6.3-stable_mono_win64_console.exe' --path 'E:\dev\game_studio\games\balatro-2' --headless --script 'res://tests/service_rules_test.gd'
```

## Windows Build

Build a local playable package with:

```powershell
New-Item -ItemType Directory -Force builds/windows
& 'E:\dev\game_studio\Godot_v4.6.3-stable_mono_win64\Godot_v4.6.3-stable_mono_win64_console.exe' --path 'E:\dev\game_studio\games\balatro-2' --headless --export-release 'Windows Desktop' 'builds/windows/balatro2.exe'
```

The generated `.exe` and `.pck` in `builds/windows/` must stay together.

## Phase Commits

- `feat: add godot game shell`
- `feat: implement poker hand loop`
- `feat: add scoring manager and round progression`
- `feat: add joker shop loop`
