# 素材获取清单

## 当前策略

先不要急着替换所有画面。当前阶段优先获取：

1. UI 音效：点击、发牌、计分、金币。
2. 桌面背景纹理。
3. 小丑牌插画或头像。
4. 卡牌背面。
5. 字体。

普通扑克牌牌面继续使用程序化生成，等交互和布局稳定后再换美术。

## 推荐来源

### Kenney

官网：https://kenney.nl/assets

用途：

- UI 包。
- 音效。
- 简单图标。
- 卡牌背面或通用纹理参考。

优先搜索：

- `UI`
- `Audio`
- `Board Game`
- `Playing Cards`

### OpenGameArt

官网：https://opengameart.org

用途：

- 音效。
- 桌面/背景纹理。
- 小丑、角色、图标类素材。

注意：

- 每个素材的 license 可能不同。
- CC0 最省心。
- CC-BY 需要署名。
- CC-BY-SA 会要求衍生作品使用同协议，商业项目要谨慎。

### itch.io Game Assets

官网：https://itch.io/game-assets

用途：

- 付费或免费的完整 UI 包。
- 像素风、手绘风、卡牌风素材包。
- 音效和字体包。

注意：

- 每个素材包授权不同。
- 购买前确认是否允许商业使用、修改和 Godot 项目打包。

## 项目目录约定

```text
assets/
  audio/       音效和音乐
  fonts/       字体
  generated/   AI 或程序生成素材
  licenses/    授权文本、购买记录、来源截图说明
  source/      原始下载包或未处理素材
  ui/          UI 图标、背景、卡背等
```

## 导入流程

1. 下载素材到 `assets/source/`。
2. 把 license 或来源说明保存到 `assets/licenses/`。
3. 在 `docs/asset_credits.md` 添加记录。
4. 只把真正使用的文件整理到 `assets/audio/`、`assets/ui/` 等目录。
5. 在 Godot 里确认资源能加载。

## 第一批建议

先找 CC0 或明确可商用的素材：

- 点击按钮音效。
- 发牌音效。
- 金币奖励音效。
- 计分跳动音效。
- 深绿色或深色桌面纹理。
- 1 套小丑牌占位头像。
