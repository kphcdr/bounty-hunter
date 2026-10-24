# 红色史莱姆 v3：当前交付

## 用户确认的造型与动作

使用用户认可的更高、更饱满的顶部和宽软底部，保留红色手绘平涂，嘴是一个小黑圆点。上部通过内置 imagegen 重画加高，未对整图做纵向拉伸。移动采用压扁、前伸、收拢后半身和回弹，面部朝右，向左可整套镜像。

## 文件

- `red-slime-idle-v3.png`：独立透明立绘，1536×1024。
- `red-slime-move-v3.png`：八帧移动帧表，1774×887，大体为 4×2 排列。
- `*-source.png`：各自的原始生成图，运行时 PNG 与源图同像素。
- `red-slime-sprite-frames-v3.tres`：素材用 SpriteFrames 动画资源，`idle` 为第一帧，`move` 为八帧、6 FPS、约 1.33 秒循环。由于生成图的网格并非像素级等分，使用完整角色轮廓计算 AtlasTexture 区域并补齐透明边距，保证没有邻帧残片，保持相同画布与落地基准；没有重画角色。
- `red-slime-move-v3-preview.gif`：直接播放的移动动画预览，仅编码和缩放上述帧，不合成场景。
- `red-slime-64px-preview.png`：正常姿态约 64 像素高的原尺寸示意。

## 接入条件与当前状态

用户要求：游戏已有史莱姆程序才接入，否则只保留素材。本次查遍 scripts、scenes、tests、docs 及项目交接，未找到史莱姆程序；`GameState.spawn_wilderness_monster()` 目前仅生成 `yanren`，野区实体创建也只处理赝人。因此本次**没有接入游戏场景、生成、移动或战斗逻辑**，未新增怪物程序。

64 像素为今后接入时拟采用的正常姿态高度，接近玩家约 62 像素；它不是目前游戏中已存在的史莱姆显示高度。动画资源记录了参考体高与目标高度，接入时统一按 `64 / reference_body_height` 缩放所有帧，保留压扁和伸展的真实变化，不能逐帧拉成同样高度。

已用 Godot 验证素材资源可加载、八帧画布尺寸一致并导出预览；PNG 均有透明通道。此项验证不涉及生成怪物，也不使用重置卡。

## 内置 imagegen 最终提示词

### 立绘编辑

```text
Use case: precise-object-edit.
Edit this exact red slime into a noticeably TALLER natural upper-body design. User wants it taller again, while retaining the same red hand-painted style, base design and SMALL BLACK ROUND DOT mouth.
Local redraw, NOT a global vertical resize: keep the broad low lobed BASE width and contour, preserve the two eye ovals and small circular dot mouth as undistorted shapes, maintain ink stroke width. Add more jelly mass ABOVE the eyes. Lift and reshape the upper crown about another 25-30%, with higher rounded shoulders and a fuller tall dome, NOT a stretched copy, pointed cone, teardrop spike or narrow tower. Body should now have an approximate silhouette height-to-width ratio around 0.70-0.78. Keep its asymmetric soft side-view form and right-facing expression.
Expand the transparent canvas upward if needed instead of squashing the drawing to fit. Prefer 1536x1280 canvas with safe margins, full subject visible, same broad contact base. Repaint the light red patch naturally on the new crown, do not elongate existing marks.
Mouth must remain ONE SMALL SOLID near-black CIRCULAR DOT below/between the eyes. No smile or other expression change. Preserve muted crimson body, dark-red lower patch, restrained lighter-red patch, simple acrylic-marker flat tones and hand-inked outline. No decorative new anatomy, facial marks, realistic glassy shine, 3D gradients, noisy texture, horns or props.
True transparent alpha outside silhouette; no checkerboard, background color, ground, shadow, scenery, words, frame or watermark. Output only the single corrected tall slime sprite.
```

### 移动帧表

```text
Use case: identity-preserve.
Asset type: 8-frame transparent movement animation sprite sheet for the EXACT red slime in the reference image.
Use the reference as locked identity: taller FULLER UPPER DOME above the eyes, broad irregular soft contact base, dark-red lower patch, small lighter-red matte patch on upper left, two simple dark oval eyes toward RIGHT, and EXACTLY ONE SMALL BLACK ROUND DOT for mouth. The dot mouth is essential: absolutely NO smile, curved mouth, teeth, tongue, cheek marks, shiny eye sparkles or cute-pet expression. Neutral slightly strange monster.
Motion: slow red slime OOZING to RIGHT. Soft upper mass deforms organically, base reaches forward, rear gathers and catches up, subtle settling. Do not merely stretch/scale the whole source rectangle. Eye shapes and circular dot mouth remain basically undistorted and follow the forward mass naturally. Keep the identity's taller upper dome as default/resting shape; compressed phases alone lower it. No arms, legs or high jump.
Exactly FOUR columns by TWO rows = eight equal cells, chronological left-to-right/top-to-bottom; prefer 2048x1024 with 512x512 cells. Each contains ONE entire slime and generous 8% safe margins even in widest pose. Real transparent alpha outside silhouette, opaque red body. No grid, numbers, words, borders, ground, shadows, paper, black/white background or checkerboard.
All cells use identical local root x center and ground-contact baseline at 88% cell height, including bottom row. Animate IN PLACE; width and height vary naturally to preserve approximate body volume, no whole-body translation across cells.
Frame poses: 1 taller rounded resting shape like reference; 2 slight squat with widened lower mass; 3 low compressed shape with leading/right lobe reaching; 4 organic forward stretch at low height, rear thinning gently; 5 rear catches up into a taller/narrower gathered mound; 6 upper mass rolls forward, returns toward full dome; 7 gentle settling and side wobble; 8 near-original taller dome, blends into first pose. Clear successive deformation with coherent face and patches, smooth loop, no duplicate frozen frames.
Preserve same mature ordinary hand-drawn game look: dark slightly irregular pen outline, flat crimson red with discrete dark-red and lighter-red areas, restrained marker variation, no glossy 3D gel, glass, reflection gradients, realism, child crayon, excessive noise or new details. Flat side elevation with face consistently oriented RIGHT, so horizontal mirroring produces LEFT. Output ONLY the functional 4x2 slime movement sheet.
Latest version rule: use ONLY the provided latest taller slime identity (v3), no earlier smiling or lower-domed version. In frames 1 and 8 the tall resting silhouette MUST match this reference, rather than automatically replacing it with a generic low half-circle. Body patches remain restrained flat reds. Eyes and mouth DOT do not elongate during deformation. Design will display at 64 game pixels tall in its normal/rest pose, so make deformation and round dot mouth clear at this scale.
```

