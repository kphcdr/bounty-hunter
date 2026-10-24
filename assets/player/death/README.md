# 玩家死亡美术 v1

## 俯视页面与验证

用户确认最终页面是从上往下看的俯视图。新增 `player-dead-overhead-v1.png` / `*-source.png` 及裁切资源 `player-dead-overhead-v1.tres`。聚焦时由倒地末帧转为俯视人物，人物和小血泊继续共用镜像及缩放平移容器。

- `death-page-preview.png`：1280×720 游戏直接截图。
- `death-transition-preview.gif`：从实际演出采样导出的预览，包含倒地、少量血泊、放大居中及页面文字。
- 怪物位于左侧时向右倒，右侧时向左倒；死因取造成致命伤害的具体怪物。
- 页面文案：`你死了`；`死因：挑逗赝人` / `死因：挑逗史莱姆`；饿死时为 `死因：忘记背包里有吃的`。
- “重新玩过”按钮在演出完成后开放，回到酒店门口 (920, 630)，满血并保留背包、食物剩余次数、金币、弹药及房间权限。
- Godot 实际验证：三种死因、两侧方向、重复事件、原尺寸位置、按钮鼠标点击、满血重生与背包保留。既有战斗胜利及购物/食物回归检查通过。

### 俯视人物提示词（内置 imagegen）

```text
Use case: identity-preserve.
Asset type: the final TOP-DOWN corpse sprite for a mild cartoon game death screen, Bounty Hunter.
The user explicitly confirmed an OVERHEAD BIRD'S-EYE VIEW, camera looking STRAIGHT DOWN at the character LYING FACE UP ON THEIR BACK on a flat ground plane. NOT a side-view collapsed person, not low-angle looking up, not seated and not standing.
Use the reference as the EXACT player identity: round WHITE face, low jagged YELLOW fringe inside the head outline, near-black stick torso and limbs, no clothes, hands/gloves, shoes or extra anatomy. The character is fully visible, lying horizontally across the frame with HEAD AT LEFT and FEET AT RIGHT. From above BOTH ARMS are visible, loosely spread to the two sides of the torso, and BOTH LEGS have a modest relaxed gap; limbs do not all stack into one side-view line. Keep the reference's proportions, head roughly 28-32% of total head-to-foot body length, consistent moderate pen thickness.
Death face: TWO LARGE DARK X-shaped cross eyes, small open mouth and a little pink-red tongue sticking out. Hair and facial features rotate naturally with the head-left reclining pose. Simplified flat cartoon death, no realistic wound, injury anatomy, bruises or gore.
Do not draw blood, puddle, floor or cast shadow in this image: a separate small puddle will be placed under the head/shoulder by the game. Output only ONE independent corpse on REAL transparent alpha with opaque white face, small safe margins, wide landscape canvas. No checkerboard, black/white backdrop, text, grid or UI.
Style must match the original's ordinary mature hand-drawn game look: controlled slightly irregular dark pen outlines, flat white/yellow/pink-red color, very restrained marker variation, sparse details, no painterly realism, 3D, glossy gradients or childish crayon doodle.
```


以现有玩家 `assets/player/player-idle-front.png` 为身份参考，用内置 imagegen 制作。黄色低刘海、白色圆脸、黑色火柴人结构保持一致；死亡时眼睛变为两个大 X，伸出少量粉红舌头，无伤口或写实血腥。

- `player-death-fall-v1.png` / `*-source.png`：4×2、八帧向后倒地动画。
- `small-blood-pool-v1.png` / `*-source.png`：独立的小血泊，倒地后才显现；接入时压在头肩下方，面积克制。
- `player-death-frames-v1.tres`：按同一落地基准整理的帧资源，保留落地后的最终画面。
- 血泊与人物由同一个显示容器移动、放大，保证不会留在原地。
- 页面文字与“重新玩过”按钮使用 Godot 控件绘制，死因动态填写，不烘焙进图片。

## 倒地动画提示词

```text
Use case: identity-preserve.
Asset type: a production 8-frame player DEATH/FALL sprite sheet for Bounty Hunter, a simple mature hand-drawn 2D game.
Reference is the EXACT player identity: round white head, low jagged YELLOW fringe entirely inside head outline, two BLUE dot eyes at start, simple near-black medium-width stick-figure torso and limbs, no clothes, shoes, gloves or hand balls. Preserve same head/body proportions and sparse pen outline/flat marker fills. No realism or extra anatomy.
Create 8 chronological poses of this player FALLING BACKWARD toward the LEFT, as if initially facing/walking RIGHT. Frame 1 starts upright like the reference; frame 2 leans backward slightly; frame 3 loses balance at about 30 degrees with limp arms; frame 4 further backward at about 55 degrees; frame 5 almost down; frame 6 lands horizontally ON THEIR BACK, head to LEFT and feet toward RIGHT; frame 7 settles on the ground; frame 8 is the final held corpse pose. Final body and head are lying on the ground, not still standing and not curled into a seated pose.
Death-face progression: initial blue eyes become TWO LARGE simple dark X-shaped crosses during falling, and remain two clear X eyes in final poses. A small pink-red cartoon tongue hangs out of one corner of a small open mouth in final poses. These are CARTOON X EYES, not actual metal forks. Mild stylized cartoon death only: no wounds, severing, exposed anatomy, splatter, tears or gore.
DO NOT draw any blood or puddle in this sheet; the game will add a separate SMALL puddle only after the landing so it can grow independently.
Mandatory layout: exactly FOUR columns by TWO rows = 8 equal rectangular/square cells, chronological left-to-right then top-to-bottom. Prefer 2048x1024, each cell 512x512. Every frame contains the complete character, no clipping. Character scale, head diameter and stroke width fixed across cells. Ground-contact baseline same local y=90% in every cell; starting feet at x=65% of cell, with left space for falling head; final horizontal body contained between 8% and 92% of cell width. Preserve a coherent backward fall around the feet/hips instead of sliding a front-facing portrait across cells. Final two frames have identical lying orientation and head position.
Real transparent alpha outside body and between limbs, opaque white face. No checkerboard, white/black fill, ground, scenery, border, grid lines, labels, captions, text or UI. Mature modest hand-inked outlines with restrained flat colors, no 3D, gloss gradients or child crayon doodles. Output only the functional 4x2 fall/death sheet.
```

## 小血泊提示词

```text
Use case: stylized-concept.
Asset type: a SMALL stylized blood puddle sprite for a simple hand-drawn 2D game death screen.
Draw one shallow low organic oval puddle, understated dark muted red / maroon with a tiny flat lighter-red inner patch. Irregular but smooth hand-inked edge, sparse flat acrylic-marker color, mature modest game-art language. Width about 3 times height. This is a deliberately SMALL, restrained cartoon puddle placed under a fallen character's head/shoulder, not a large scene-filling pool. No splashes, blood trails, droplets, bubbles, wound, gore, character, reflection, shiny liquid effects or black fog. No scary decoration.
Strict flat sprite. Complete centered shape with small safe margins in a landscape canvas. True transparent alpha background. No scenery, floor, ground, shadows, words, border, watermark or checkerboard. Output only the single puddle.
```

