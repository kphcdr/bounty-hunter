# 赝人向右慢速跛行 v3（已接入）

以“美丽的建模3”的变体 A 为身份参考：自然向下的无描边红牙、白色圆头与小号竖向红眼。行走头朝右，向左整套镜像。停下切回变体 A 的正面待机图。

- 原图：`yanren-walk-limp-right-v3-source.png`。
- 运行时透明 PNG：`yanren-walk-limp-right-v3.png`，1448×1086、4×2、8 帧。
- 动画资源：`yanren-limp-sprite-frames-v3.tres`，4 FPS，每轮 2.3 秒，拖腿与承重阶段适当停顿。
- 使用 AtlasTexture 裁切区域及透明边距对齐脚底；图像像素与源图一致。
- 场景：`scenes/yanren.tscn`；`scripts/yanren.gd` 处理左右镜像、移动/待机切换及统一 70 像素画布高度。
- 已用 Godot 4.6.2 实际验证野区生成保留行走帧、动画推进、左右朝向、停止待机和缩放一致性；直接截图在 `tmp/yanren-walk-integrated-check.png`。

工具：内置 imagegen。提示词方向沿用 `yanren-walk-limp-right-v2.md` 的右向跛行规范，并以最新编辑进一步要求缩小头部、匹配原立绘的长躯干比例、统一逐帧尺寸与脚底基准。v1 的正面行走及向上牙齿方案不使用。
