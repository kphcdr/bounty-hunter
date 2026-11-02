# 蛮荒田野手绘背景

## 画风依据

依据聊天“美丽的建模3”交接的 `docs/ART_STYLE_HANDOFF.md`；百货售货处为首要画风参考，野区 v3 地面为配色参考，城市背景仅参考远景层次。用户已认可本次生成图并要求接入。

## 素材与接入

- `barren-field-backdrop-v1-source.png`：内置 imagegen 生成的原始背景。
- `barren-field-backdrop-v1.png`：游戏运行时背景，与源图保持相同像素和分辨率，未做拼接或合成修改。
- 成熟手绘平涂、低对比荒丘，屏幕上部留给已有动态太阳和月亮。
- `scripts/wilderness.gd` 在屏幕坐标下绘制完整背景，随后绘制现有天体、场景物件与角色。
- 不承担碰撞或交互，不包含烘焙角色、太阳、月亮或 UI。
- 保留旧代码背景的版本记录；后续素材使用不同文件名。
- 实机预览通过 Godot 直接截图，不制作合成展示图。

## 实机验收记录

Godot 4.6.2：导入和脚本检查正常；1280×720 白天、夜晚及地图右端已直接运行截图检查。背景覆盖完整，左右端显示同一张固定背景，角色和平台清楚，昼夜染色继续生效。运行时文件与源图 SHA-256 相同。

截图：`tmp/wilderness-art-noon.png`、`tmp/wilderness-art-night.png`、`tmp/wilderness-art-right.png`，均为游戏直接输出。右端截图退出时的资源释放警告，经 verbose 日志定位到 `Audio/Mixes/Dangerous_Wilds_Loop_v1.ogg` 的播放资源；本次美术接入未改音频，日志保留在 `tmp/wilderness-art-right-validation.log`。

## 生成方式与最终提示词

使用内置 imagegen，非 CLI；三张项目图片只作画风和配色参考。

```text
Use case: stylized-concept. Asset type: a production background plate for Bounty Hunter, a 2D side scrolling game, 16:9 landscape, preferably 2560x1440 or larger.
Create an original quiet barren field backdrop, matching the project's ordinary mature hand drawn game illustration style. Acrylic-marker large flat color fills, restrained slight overlapping strokes and dry edges, blue-black ballpoint contours with small natural irregularities, just one or two shadow tones. Image 1 (sales counter) is the primary STYLE reference only: borrow its clear shapes, moderate linework and restrained flat colors; do NOT copy the staff, counter or lettering. Image 2 (pale soil/red grass) is the color and world reference only. Image 3 (city) shows depth through faded distant layers only; do not copy any buildings or that level of dense detail.
Composition: full bleed opaque rectangular landscape. Top 60% is a spacious muted dusty mauve gray sky, painted in broad flat restrained marker patches, no smooth digital gradient. All hill silhouettes stay BELOW 60% of image height so the game's moving sun and moon have unobstructed sky. Bottom 40% has three overlapping LOW barren hill ranges, gently irregular undulating shapes seen in a flat side elevation. Far layer pale gray taupe; middle desaturated rose gray; closest hill muted warm gray with a few sparse dark red grass patches. Pale low contrast horizontal mist bands separate the hill layers; sparse understated pen contour accents on the nearest layer only. Fill right to all image edges and bottom edge, no border. Detail remains subdued: background must be lower contrast than red grass platforms and stick-figure players placed by the game.
No foreground walkable ground, platforms, paths, perspective floor plane, buildings, doors, characters, mushrooms, trees, vines, props, sun, moon, stars, signage, words, logos, watermarks or UI. No crayon child doodle, no photorealism, oil paint, PBR, cinematic volumetric lights, glossy gradient, heavy noise, gothic mountains or black fog. Strictly mature and modest flat hand drawing, not a lavish concept painting. Output the finished background plate only.
```
