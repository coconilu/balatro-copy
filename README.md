# Balatro Study Prototype

Godot 4.6 prototype for learning how to build a poker roguelike card game. This project is inspired by the genre loop, but uses original placeholder UI, names, and simple rules for study.

## Current MVP

Chinese design document and UI explanation: `docs/design_document_cn.md`.
Art asset workflow: `docs/art_pipeline_cn.md`.
Asset source shortlist: `docs/asset_sources_cn.md`.
Asset credit ledger: `docs/asset_credits.md`.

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
- Six prototype jokers are implemented:
  - Bonus Joker
  - Multiplier Joker
  - Pair Expert
  - Flush Fever
  - Heart Luck
  - Growing Joker

## How To Test

1. Open the folder in Godot 4.6.
2. Run the project. The main scene is `res://scenes/Main.tscn`.
3. Select cards in the hand row.
4. Use `Play Hand` to score or `Discard` to redraw.
5. Clear the target score to enter the shop.
6. Buy jokers if you have enough money, then press `Next Round`.

## Phase Commits

- `feat: add godot game shell`
- `feat: implement poker hand loop`
- `feat: add scoring manager and round progression`
- `feat: add joker shop loop`
