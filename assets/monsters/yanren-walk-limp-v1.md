# 赝人：缓慢跛行动画 v1

> 此方案已被用户否决：采用了错误的向上牙齿版本，且行走时头仍正对屏幕。未接入游戏，不可用作正式资产依据。后续以变体 A 的向下无描边红牙及朝行走方向的头部为准。

## 造型依据

使用“美丽的建模3”留下、且当前游戏正在使用的 `yanren-idle-front-v2.png`：白色圆脸、四只竖向红眼、固定弧形笑嘴及两侧无描边红色三角牙，黑色火柴人身体。赝人为用户确认的中文名称。

## 动作要求

走路朝右的原件，游戏向左移动时水平镜像。一条腿小步迈出并承重，另一条腿贴近地面拖着跟上；身体轻微下沉、恢复，手臂僵硬且摆动很小。采用偏慢、不均匀的播放节奏，在拖腿与承重处略作停顿。

## 交付与接入

- `yanren-walk-limp-v1-source.png`：内置 imagegen 原始 4×2、8 帧动画帧表。
- `yanren-walk-limp-v1.png`：同像素运行时帧表，真实透明背景。
- 运行时使用 `scenes/yanren.tscn` 的 `walk` 动画，移动时播放，停下回到原来的待机图。
- 动画使用共用画布、脚下基准和一致头部比例。
- 未将角色合成进背景图片，正式帧表只包含动画必需的角色姿势。

## 工具与最终提示词

工具：内置 imagegen；原始待机图为身份参考。

```text
Use case: identity-preserve.
Asset type: a production transparent walking sprite sheet for the 2D game Bounty Hunter.
Create an 8-frame looping SLOW LIMPING ZOMBIE-LIKE WALK animation of EXACTLY the monster in the reference image. The input is the locked monster identity, not merely style inspiration. Preserve the same simple black stick body and limbs with medium consistent stroke width, big white circular head, FOUR red vertical oval eyes inside the face, and fixed black curved smile with FOUR unoutlined red triangular teeth near the mouth's two sides. No hair, hands, shoes, clothing, flesh, zombie decay or added props. Do NOT turn the vertical eyes into horizontal ovals or alter their count.
Layout mandatory: ONE transparent sprite sheet, exactly FOUR columns by TWO rows, EIGHT equally sized cells in strict regular rectangular grid, read left-to-right top row then left-to-right bottom row. Prefer 2048 x 1536 canvas, each cell 512 x 768. No borders, grid lines, labels or frame numbers. Real transparent alpha around each character and between limbs; white must remain opaque inside each face. Never bake a checkerboard or paper background.
All eight cells show exactly ONE complete full-body character of identical scale. Every character shares the same local center, ground line at 95% of cell height, head diameter and body proportions; ample small side/top margins. Keep the recognizable FACE nearly front-facing and fully readable like the original/player sprites while legs walk laterally to the RIGHT; no head rotations, perspective view, alternate viewpoints or face redesign. It walks IN PLACE: fixed horizontal root, no sliding the entire character across cells.
Movement must visibly be a labored asymmetric shuffle, NOT a normal brisk walk or run. Leading/rightward leg steps only a short distance, supports body; trailing leg stays low with bent knee, drags then slowly catches up. One clear heavy weight shift and small 2-4% body/head dip, then reluctant recovery. Torso slightly leaning right, arms hanging stiffly with very little swing; never broad raised zombie arms.
Eight sequential poses for one complete cycle:
1. short leading foot contact ahead, trailing leg behind and low;
2. weight settles onto leading foot, body dips slightly;
3. trailing knee bends while its low foot begins dragging inward;
4. trailing foot nearly catches up, almost no lift;
5. momentary hunched hesitation, feet close, torso near lowest point;
6. leading foot slowly lifts a very small amount and inches ahead, trailing supports;
7. leading leg reaches the next short contact, torso recovers slightly;
8. return toward pose 1 with minimal change for a seamless loop.
Keep differences modest but clearly distinguishable at game scale, slow hesitant movement and asymmetry. Head/smile/eyes stay the SAME drawing and scale in all cells, allowing only tiny positional dip with the upper body, no face morphing.
Style exactly the original's modest mature hand-drawn game sprite: clear near-black slightly hand-inked contours, white/red flat fills, sparse internal lines, no realism, metal/gloss, digital gradients, crayon texture, noise, scenic backdrop or cast shadow. Deliver only this clean functional 4x2 walking animation sheet.
```
