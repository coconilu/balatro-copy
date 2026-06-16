# 试玩版发布说明

更新日期：2026-06-16

## 版本定位

这是一个 Godot 4.6 学习用扑克 Roguelike 卡牌原型试玩版。当前目标不是商业完整度，而是提供一轮可验证、可扩展、可继续平衡的核心玩法。

## 当前可试玩内容

- 8 关完整局流程。
- 52 张基础牌组，并支持商店修改本局牌组。
- 出牌、弃牌、计分、过关、失败、通关。
- 18 张小丑牌。
- 牌型升级商品。
- 牌组构筑商品：
  - 补充包：加入 1 张强化牌。
  - 删牌服务：移除 1 张低点数牌。
  - 复制牌：复制 1 张现有牌。
- 增强牌：
  - 额外筹码。
  - 额外倍率。
- 鼠标操作和键盘操作。
- 左侧计分板、得分拆解、小丑触发反馈、商店事件反馈。
- 原创 SVG/PNG 占位美术：桌面纹理、商店图标、卡背和小丑占位图。
- 操作按钮图标和 6 张小丑原型插画已接入主界面与商店。

## 运行方式

1. 使用 Godot 4.6 打开项目根目录。
2. 运行 `res://scenes/Main.tscn`。
3. 选择手牌后点击 `出牌`，或用 `1` 到 `8` 选牌、`Enter` 出牌。
4. 过关后进入商店，购买强化或直接进入下一关。

## Windows 试玩包

本机 Windows 导出配置已写入 `export_presets.cfg`，构建说明见 `docs/build_release_cn.md`。

默认构建产物：

```text
builds/windows/balatro2.exe
builds/windows/balatro2.pck
builds/balatro2-windows-playtest.zip
```

交付试玩时可以直接发送 `builds/balatro2-windows-playtest.zip`，或把 `builds/windows/` 目录整体打包。

## 验收命令

```powershell
& 'E:\dev\game_studio\Godot_v4.6.3-stable_mono_win64\Godot_v4.6.3-stable_mono_win64_console.exe' --path 'E:\dev\game_studio\games\balatro-2' --headless --script 'res://tests/service_rules_test.gd'
```

```powershell
& 'E:\dev\game_studio\Godot_v4.6.3-stable_mono_win64\Godot_v4.6.3-stable_mono_win64_console.exe' --path 'E:\dev\game_studio\games\balatro-2' --headless --script 'res://tests/smoke_test.gd'
```

## 已知限制

- 牌组构筑商品目前是立即生效，不是打开补充包后多选一。
- 删牌和复制牌目前由系统自动选择目标牌。
- 没有正式音效资源。
- 动画仍是轻量 UI 动效，不是完整逐张飞牌演出。
- 平衡曲线仍需多轮人工试玩记录。

## 反馈重点

- 8 关目标分数是否过易或过难。
- 商店商品是否有明显优先级失衡。
- 牌组构筑商品是否足够清晰。
- 键盘操作是否符合直觉。
- 失败原因是否容易理解。
