# 回合落币动画 v1

布局：右侧落币，左侧上行「第    回合」、下行「我方回合」或「敌方回合」。正面使用原 S 币，背面使用同画风的菱形徽记。翻转下落后轻弹、停稳，随后显示文字。没有烘焙具体回合数字。

## 交付

- 正面：assets/currency/s-coin.png（原素材）。
- 背面：assets/ui/battle/turn_banner/s-coin-back-v1.png（内置 imagegen，透明 PNG）。
- 可复用场景：scenes/battle_turn_banner.tscn。
- 动画脚本：scripts/battle_turn_banner.gd。
- 两种空数字预览：output/turn_banner/own-turn-v1.gif、enemy-turn-v1.gif，另有同名 MP4。
- 录制脚本：tests/capture_turn_banner.gd，通过 BOUNTY_TURN_SIDE=own/enemy 选择版本。

## 运行时填号

实例化场景并加入界面后调用：
```gdscript
banner.play(round_number, true) # 我方，正面 S
banner.play(round_number, false) # 敌方，背面菱形
await banner.finished
```
传入 0 则保留数字空位。文字完全由 Godot 叠加，不在硬币图片或预览素材中写死数字。场景使用独立透明 UI 层，暗背景可通过 dim_background=false 关闭；暂停探索时也可播放。动画只表现给定的行动方，不调用随机数或改变回合判定。

正式野区战斗已在每次新回合开始时播放该组件，直接传入 `CombatSession.round_number` 和实际抽中的行动方。动画结束后才开放我方攻击或启动敌方行动；战斗提前结束时会停止动画并释放等待状态。

## 背面生成提示词
```text
Use case: precise-object-edit. Edit this existing S-coin sprite for a hand-drawn 2D game. Create its REVERSE face. Replace ONLY the large central S with one simple bold near-black four-point diamond-shaped engraved emblem, a compact hollow lozenge with four short outward notches, centered. This reverse must be immediately distinguishable from the S front at small sizes. Preserve the exact coin outline, circular frontal view, size, concentric inner ring, golden yellow acrylic-marker flat fills, restrained hand-painted shading and thick dark slightly irregular hand-inked outlines. Match all non-central pixels as closely as possible. No S, letters, numbers, text, skull, stars, realistic reflectivity, 3D bevel or extra objects. Keep transparent background and entire circular coin with existing margins. Output only one reverse-face coin matching the supplied front, not two faces or a sheet.
```
