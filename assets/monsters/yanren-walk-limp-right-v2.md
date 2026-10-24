# 赝人向右慢速跛行 v2

## 用户最新确认的造型

身份原图为“美丽的建模3”留下的 `yanren-idle-front-variant-a.png`，变体 B 为同方向可用立绘。使用白色圆脸、小号竖向红眼、弧形笑嘴及自然向下的无描边红色三角牙。

**行走时头部朝行走方向。** 原件朝右，向左将整个动画水平镜像。四眼在转向后仍位于白脸内部，不再用正面脸直接套在横向行走身体上。

v1 的向上牙齿、正面朝屏幕方案已被否决，不接入。

## 步态与交付

八帧构成缓慢跛行循环，一条腿小步承重，另一条腿贴近地面拖行；重心轻微下沉和恢复，手臂僵硬地小幅摆动。拖步与承重阶段稍作停顿，区别于普通玩家步态。

- `yanren-walk-limp-right-v2-source.png`：内置 imagegen 原始 4×2 帧表。
- `yanren-walk-limp-right-v2.png`：同像素运行时帧表，背景透明。
- 原件只包含独立角色的动画姿势，无游戏场景合成。
- 待机与行走使用一致的游戏高度和脚下基准。

## 内置 imagegen 最终提示词

```text
Use case: identity-preserve.
Asset type: clean transparent sprite sheet for Bounty Hunter, an ordinary mature hand-drawn 2D game.
Primary request: animate the exact monster identity in the provided reference as an EIGHT-frame slow, asymmetric limping walk to the RIGHT. The reference is the APPROVED identity with natural DOWNWARD red teeth; an earlier upward-teeth/front-facing walking draft was rejected. Use THIS image as the only identity reference.
Identity invariants: bald white rounded head; FOUR SMALL red VERTICAL oval eyes within the face (two pairs), black curved smile, FOUR plain red triangular teeth hanging naturally DOWNWARD from the smile, two at each side, following its curved shape and pointing slightly differently rather than a stiff straight comb. Teeth have absolutely NO BLACK OUTLINE. Black stick-figure torso, two arms and two legs with consistent moderately thick line width, rounded bare limb endpoints. No hair, hands, gloves, feet blocks, shoes, clothes, nose, ears, decay, gore or props.
IMPORTANT DIRECTION: Head AND torso are turned toward the RIGHT, looking in the direction of walking in EVERY frame. Do NOT reuse a symmetric front-facing portrait! Show a clear rightward profile/turned face: facial features on the forward/right portion of the white head, smile compressed toward its right edge. Preserve the four-eye identity through a sensible turned arrangement: near pair clear, far pair narrower/foreshortened and close, all still inside the white head. The eyes themselves remain small vertical red ovals. No eyes on the left/back of the head. Readable directional silhouette and forward-facing features. A horizontal mirror of these frames must clearly become walking/look LEFT.
Mandatory layout: EXACTLY 4 columns x 2 rows, 8 equally sized cells, chronological left-to-right then top-to-bottom. Prefer 2048x1536 with 512x768 cells. No labels, numbers, grid lines, borders or text. TRUE transparent alpha outside character and in gaps between limbs, opaque WHITE inside head; no checkerboard or white/black background. Each cell contains exactly one entire figure, same scale, identical head size/face design and consistent local root center. Ground baseline at 95% of each cell; small safe margins all round.
Walk IN PLACE, no whole-character horizontal translation. Eight distinct modest poses, ONE seamless slow cycle: leading foot short forward contact; settle weight and dip; low trailing foot starts dragging; trailing knee bends and foot shuffles inward; momentary uneven hunch/hesitation with feet close; lead foot lifts minimally for next short step; lead leg reaches ahead; next contact blending into first pose. Short steps; one leg stiff and weak and dragged, other carries weight; subtle 2-4% vertical head/body dip; torso mildly hunched right; arms down, stiff, with minimal uneven swing. Looks hesitant and zombie-like, never a brisk ordinary player's walk or run. Keep each figure's face, stroke width and proportions stable.
Style exactly reference's simple mature hand-inked contours and flat black/white/red colors with very restrained marker variation. No child crayon, photorealism, 3D, shading gradients, clutter, backgrounds, shadow or extra objects. Output ONLY the final functional right-facing 4x2 limping walk sprite sheet.
```

