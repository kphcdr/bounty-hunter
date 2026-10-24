# 战斗页面与状态模块

## 当前推荐 v3

- `combatant-status-row-v3.png`：872 × 150 透明 PNG，连续血量槽连接空武器框，不画分格线，整体等比缩放。
- `health-fill-v1.png`：独立红色填充纹理，按实际血量从右侧裁切，不拉伸剩余部分。
- `wilderness-battle-background-v1.png`：1280 × 720 专用野区背景，远处血眼蘑、荒丘、红草与小石头，中间保留动画空间。
- `layout-v3.json`：素材坐标、显示规则与人数容量。
- `PROMPTS.md`：内置 ImageGen 完整提示词。人物复用现有精灵，没有生成进背景图。

v2 十格版、`layout-v2.json`、`combat-layout-v2-preview.html` 和 `combat-layout-v2-preview.png` 是历史方案，已停止推荐。

## 运行独立 Godot 页面

```bash
godot --path . res://scenes/battle_page.tscn
```

`battle_status_row.gd` 负责一体框、血量裁切、数字和装备。`battle_roster_panel.gd` 负责前三人、展开、滚动与本人固定。`battle_page.gd` 负责背景、站位与动画/视频区域。以上文件位于 `scripts/`。

主游戏入口仍为 `scenes/main.tscn`。本次未接入野区遭遇入口及真实战斗规则；预览攻击仅改变页面数据，不改写 GameState 的探索血量。

## 血量

数字显示“当前血量/最大血量”，例如 `5/10`、`36/37`，不显示百分比。清蒸黄鳝满血 10 点；敌人读取各自最大血量。

连续条按 `health/max_health` 裁切，每减少一点扣除全长的 `1/max_health`，减少两点扣除 `2/max_health`。计算上逐点变化，视觉上没有刻度或分格线。0 血时红条消失。数字同步更新。

无装备只显示空槽，不补拳头、问号或文字。装备图标等比缩放，装备状态不改变行尺寸。

## 队列与手势

每方默认显示前三名，超过三名才出现“展开其余 N 名成员”。展开把全部剩余成员加入同一列表，无分页；在固定窗口内上下滚动。

清蒸黄鳝通过稳定玩家 id 置顶，无论传入顺序如何都位于小红之前。他的行独立固定在滚动区域之外，始终可见。

鼠标按住列表上下拖动，位移一一对应；同一输入事件直接提交浮点位置，不用 Tween 追赶。支持滚轮高精度 factor、触控板 PanGesture、触屏双指质心移动。双方分别滚动；收起回到前三人。

手势依据 [Godot PanGesture 文档](https://docs.godotengine.org/en/stable/classes/class_inputeventpangesture.html) 和 [MouseButton.factor 文档](https://docs.godotengine.org/en/stable/classes/class_inputeventmousebutton.html#class-inputeventmousebutton-property-factor)。事件已通过自动输入检查，未声称完成实体触屏硬件测试。

## 阵型与动画

每方最多 10 人，按前排 4、中排 3、后排最多 4 的容量分配；由于总数上限 10，满员实际为 4+3+3。预览默认双方各 10 人，用于检查最大人数。

后排错位、缩小和淡化。前排脚底贴平台顶边，后排脚底落在上方地面区域；按现有素材可见脚底定位，扣除图片留白，避免悬空。双方中间保留攻击移动通道。

人物都是独立 Sprite 节点，可前进、受击后退、变色并回到原位。赝人原始素材是 RGB 浅棋盘底，`yanren-background-clear.gdshader` 仅在显示时清除脸外浅底并保留白色圆脸，不覆盖原图。

动画区域为 `Rect2(36, 318, 1208, 316)`。正式动画可接 `CombatAnimationRoot`，视频可用 `play_combat_video(stream)`。状态队列不随攻击移动。

正式接入时关闭 `preview_mode`，调用 `set_participants(allies, enemies)`。成员字段为 `id`、`name`、`health`、`max_health`、`weapon`（Texture2D 或 null）。`set_member_health(id, value)` 更新血量；`attack_requested` 发出攻击意图。`play_attack` 演示移动、命中扣血、受击效果，不代替正式伤害规则、目标选择、回合与胜负系统。

## 验证及实机截图

```bash
godot --headless --path . --script res://tests/test_battle_page.gd
godot --path . --script res://tests/capture_battle_page.gd
```

检查覆盖不同上限逐点扣血、5/10 文本、本人置顶、前三人/全部展开、鼠标/滚轮/双指事件、0–10 人阵型、可见脚底对齐、攻击命中同步扣血与返回站位。

以下为 Godot 1280 × 720 直接截图，不是合成图：

- `battle-page-v3-preview.png`：双方各 10 个精灵，默认前三人状态。
- `battle-page-v3-health-preview.png`：清蒸黄鳝显示 5/10。
- `battle-page-v3-expanded-preview.png`：列表滚到底，本人仍在第一行。
- `battle-page-v3-hit-preview.png`：攻击/受击动画及敌人血量变化。
