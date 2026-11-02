# 隧道列车剖面与双门开启 v3

用户要求：隧道保留现有剖面状态，列车也要剖面；列车一边的门与隧道的门均开启，供玩家进入。

使用内置 imagegen 编辑 `tunnel-with-train-front-v2.png`。本版选择右侧打开两个门，水平通道与车内地板同高。售票区不包含在此图片内。保留 v2 原图，新版本与源图分别另存。

## 最终编辑提示词

```text
Use case: precise-object-edit.
Asset type: edited standalone transparent game environment sprite, tunnel with a train, for the hand-drawn 2D game Bounty Hunter.
Input image: EDIT TARGET. Preserve the recognizable round blue-gray masonry tunnel arch, centered front-facing train silhouette, white/light gray and blue train palette, dark ink outlines, modest flat hand-drawn style and transparent outer background.

Required structural edits:
1. Keep the viewing direction HEAD-ON, directly along the train's length, facing its front. Make the TRAIN A TRANSVERSE CUTAWAY: remove the opaque front nose panel, windshield, wiper and headlights that hide the passenger cabin. Instead the viewer clearly sees the cabin in cross-section inside a thick cut-edge frame, with the roof shell, left wall, horizontal floor and undercarriage intact. Show a modest warm cream interior, one simple blue bench towards the left, an unobstructed central standing space and a small handrail/overhead handle. This must read immediately as the interior of a rail carriage exposed by a section cut, NOT an intact locomotive face, not looking through glass and not a long side-on train.
2. OPEN the train's RIGHT-HAND SIDE PASSENGER DOOR. In this transverse cross-section the opening is a clear tall GAP in the right lateral wall: the sliding leaf is fully retracted above/beside the opening, no door slab obstructs the route. A person must be able to walk HORIZONTALLY from the right into the standing area. This opening extends down to the carriage floor. Keep this gap visually distinct from the removed front cross-section face.
3. OPEN a separate access doorway in the tunnel's RIGHT masonry wall, aligned at the same height as that train door. The structural arch overhead stays intact. Show a substantial doorway frame, its door fully open or slid aside, and a short flat level walkway/threshold connecting the outside right edge through the tunnel wall directly to the open train door. Make the entire path physically clear: outside -> open tunnel doorway -> short level threshold -> open train side door -> carriage floor. NO solid pier, wall, closed door, bench, handrail or rail-track drop blocking this path. The two open doorways are separate readable structures. Preserve the left tunnel pier and most of the arch. If needed modestly extend the right side of the canvas to show the access opening fully, with comfortable safe margins.
The train floor, open side door threshold and tunnel access walkway form ONE HORIZONTAL WALKABLE LEVEL. Rails and undercarriage remain below that level.

Rendering: straightforward 2D frontal cross-section game illustration, minimal shallow interior depth, clear large flat shapes and sparse details, blue-black pen contours, muted slate masonry, light gray and blue train, restrained cream lighting. No engineering diagram arrows or labels; no text, people, ticket booth, screen or unrelated props. No giant nose windshield in front of the exposed interior, no half-hidden cabin, no long side elevation, no three-quarter train view, no strong vanishing point. No realistic 3D/PBR, chrome reflections, dense gritty texture or cinematic lighting.
ONE complete coherent tunnel-and-cutaway-train asset, genuine transparent alpha outside its silhouette and through the right access opening where appropriate; cabin and tunnel interiors remain colored opaque. No white backdrop, checkerboard, fake transparency, montage or comparison panels.
```
