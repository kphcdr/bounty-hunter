# 地震法杖：岩峰推进动画 v1

## 岩峰震屏

实战在杖头触地、第一段岩峰隆起时启动震屏：开始为短促冲击，随后在岩峰推进期间持续轻震，最后一段隆起后平滑停止。背景、人物和岩峰共用 `BattleVisualRoot` 位移，状态栏及操作按钮保持稳定；背景向四周扩展 16 px，避免震动露边。震动不使用战斗随机数，暂停探索时正常播放，结束、重建队伍或关闭页面时立即归位。

当前录像：`output/earthquake/in-game-earthquake-v2-shake.mp4`。

## 当前预览：v2 双手下砸

用户修正：双手拿着法杖，向下敲击。演示保留原玩家头部，以火柴人关节线条驱动双臂；两个握点绑定杖身，经历抬杖、蓄力、向下砸击、恢复。0.85 秒杖头触地时启动地震波。

- 最新动图：`output/earthquake/earthquake-wave-v2-two-handed.gif`
- 最新视频：`output/earthquake/earthquake-wave-v2-two-handed.mp4`

已接入正式战斗流程：`scripts/wilderness_combat.gd` 调用 `scripts/earthquake_staff_cast.gd` 及岩峰组件。保留独立预览供美术回溯；实战截图和录像位于 `output/earthquake/in-game-earthquake-v1.*`。

画面：从挥杖后的杖尖向前依次升起灰色岩峰，黑色裂纹与法杖一致；每段岩峰原地升起、短暂停留、回落，错开时间构成向前行进的波峰。终点位于最后一个怪物后方。

## 文件

- `rock-eruption-v1.png`：内置 imagegen 生成的透明岩峰素材。
- `scripts/earthquake_wave_effect.gd`：Godot 视觉组件，通过 `rock_texture` 设置素材，`play(from, to)` 接收组件局部坐标中的杖尖、终点位置，已由正式战斗调用。
- `tmp/earthquake-preview/`：独立 Godot 动画演示项目，使用实际玩家、法杖及史莱姆素材。
- `output/earthquake/earthquake-wave-v1.gif`：循环动画预览。
- `output/earthquake/earthquake-wave-v1.mp4`：视频预览。

## 初版节奏

岩峰间距 58 px，传播速度 680 px/s。每段升起 0.16 s、停留 0.07 s、回落 0.32 s，邻段高度略有不同。展示场景中法杖可见长度约为玩家高度的九成。

独立预览中的怪物抖动仅用于展示时机；实战以原有规则结算伤害，在波峰到达后更新血条并清理阵亡目标。实战按目标队列各排自动计算最远终点，结束后清理特效节点并恢复人物。

验证：Godot 4.6.2，`tests/test_earthquake_weapon_integration.gd` 已通过暂停状态动画、左右砸击、十二只混合怪物、逐段血条更新、死亡清理、重复点击锁定、弹药不扣除和施法后恢复检查。
