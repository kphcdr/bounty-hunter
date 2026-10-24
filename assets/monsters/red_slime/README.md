# 红色史莱姆资源

当前交付为 [v3：加高顶部、小圆点嘴立绘与八帧移动动画](red-slime-v3.md)。因游戏目前没有史莱姆程序，按用户要求仅保存素材，未接入场景。下方是旧版生成记录。

> 旧版记录：用户认可红色和手绘方向，但要求上部重新画得更高，嘴改成小黑圆点。v1 的微笑宠物感造型及其移动草稿不作为正式版本；后续以 v2 为准。

## 画风与造型

依据 `docs/ART_STYLE_HANDOFF.md`，采用深色手绘描边与克制的马克笔感平涂。红色软胶团身体、两个深色椭圆眼睛与小弧形嘴，面部朝右；向左移动可将整套动画水平镜像。深红色阴影块、浅红色亮色块随身体变形，不加入真实玻璃材质或复杂反光。

## 交付

- `red-slime-idle-v1.png`：独立透明立绘。
- 微笑版移动帧表为已放弃的生成草稿，未接入游戏；最终移动动画须采用新的圆点嘴立绘。
- 对应 `*-source.png` 保留内置 imagegen 原始生成图。
- 动作：压扁蓄力、向右伸展、后半身跟上、回弹恢复；贴地蠕动，保持同一身份与色彩。
- 正式图像只包含独立怪物，不烘焙场景或地面。

## 生成工具与提示词

工具：内置 imagegen。立绘先参考现有背包面包的手绘轮廓和平涂，以及赝人的简洁面部语言；移动帧表仅参考这次的红色史莱姆立绘，以锁定身份。

### 立绘

```text
Use case: stylized-concept.
Asset type: one isolated monster sprite for Bounty Hunter, a 2D side-scrolling game.
Draw ONE original RED SLIME, a simple low rounded dome of living jelly, slightly asymmetrical organic silhouette, gently flattened ground-contact base with two or three small soft lobes, no arms or legs. Body is opaque muted crimson RED, with one dark-red flat shadow patch and one small lighter-red matte patch to suggest softness. Two small near-black vertical oval eyes and a tiny simple curved mouth, located slightly toward the forward/right part of the body so it looks to the RIGHT. No teeth, horns, costume, accessories, core gem or props. Clear readable modest design, not a mascot with oversized sparkling eyes.
Style references ONLY: image 1 bread is the key guide for thick but hand-drawn dark outlines, sparse inner lines, flat acrylic-marker fill and restrained color differences; image 2 monster is a guide to simple faces and the shared game's clear outlines only. Do not copy their shapes, four eyes, fangs or stick limbs.
Ordinary mature hand-drawn game art: near-black blue-black ink outline with tiny natural irregularity, controlled acrylic-marker flat fills, just 2-3 discrete red tones, readable at roughly 48-64 pixels in game. NO realistic wet shine, glass transparency, 3D shading, smooth digital gradients, noisy texture, crayon doodle or vector-perfect silhouette.
Strict flat SIDE ELEVATION, ground line horizontal, no top-down or three-quarter perspective. Entire slime visible and centered in a landscape canvas, filling about 85% of width and 80% of height, small safe margins. True transparent alpha outside its silhouette. No baked checkerboard, ground, cast shadow, scenery, text, logos, border, watermarks or UI. Output only the single finished red slime sprite.
```

### 移动动画

```text
Use case: identity-preserve.
Asset type: an 8-frame MOVEMENT animation sprite sheet for the red slime in the reference, for a 2D side-scrolling hand-drawn game.
Reference is the EXACT locked identity, not mere inspiration. Preserve its red jelly dome, near-black ink outline, two simple dark vertical oval eyes and small curved smile toward the RIGHT, dark-red lower-side patch and single light-red matte upper patch. No new eyes, teeth, limbs, antenna, props or background.
Motion: the slime CRAWLS/OOZES to the RIGHT by compressing, stretching forward, then pulling its back half forward. It stays touching the ground; this is organic soft-body locomotion, NOT a human walk, not a stiff sliding unchanged blob, and NOT a high bouncing jump. Every pose's expression/patch placement is tied coherently to the body deformation. Face always looks RIGHT, so mirrored frames look LEFT.
Mandatory output: exactly 4 COLUMNS x 2 ROWS = 8 equal cells, chronological left-to-right top row then left-to-right bottom row. Prefer 2048x1024, each cell 512x512. No grid lines, borders, numbers, captions or UI. Genuine transparent alpha around each slime, no white fill, black background, paper or baked checkerboard. One entire slime in each cell with at least 8% margins; the widest squash must not touch neighbor cells. Same identity, overall body volume, pen width and color palette in all cells.
Eight distinct sequential poses: 1 resting dome; 2 lower and a little wider compression; 3 flattest/widest crouch, front lobe reaching right; 4 low elongated forward stretch; 5 back half gathers under body, slightly taller and narrower; 6 rounded dome rolls weight onto front lobe; 7 gentle settling/wobble with base widening; 8 near-rest dome that loops smoothly into pose 1.
Animate IN PLACE with root x held at each cell's center: limbs do not exist, lobes stretch relative to this root but the entire monster must not march across the sheet. Every frame's LOWEST body contact is at exactly 90% of its cell's height; identical ground baseline in both rows. Preserve the width/height changes needed for squash and stretch instead of individually scaling frames to equal bounding sizes.
Keep flat SIDE ELEVATION. Same modest mature acrylic-marker flat colors and slightly irregular dark pen outline as the reference, sparse details, just red/dark-red/light-red patches. No realistic wet specular reflection, glass, 3D, child crayons, added noise, gradients, motion lines, splashes, scenery or cast shadow. Output only the functional 4x2 transparent moving slime sprite sheet.
```

