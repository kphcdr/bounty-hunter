# 轻轨站素材

## 当前接入：保留墙体的左侧通道 v5

- `tunnel-train-walled-left-passage-v5.png`：补回左侧隧道墙壁，通道保留顶、侧壁、墙厚与地面；按站立玩家通行预留开口高度，列车左侧门开启。保留正面列车剖面及右侧座椅。
- 用户纠正了 v4 的整片裁空方式：必须生成墙内通道，不能把左侧墙体直接擦掉。v5 已放入酒店顶部轻轨层右侧。
- 内置 imagegen 输出及透明通道原样保存，源图另存 `tunnel-train-walled-left-passage-v5-source.png`；提示词见 `tunnel-train-walled-left-passage-v5.md`。
- `ticket-office-standalone-v2.png` 已放入同层左侧；酒店电梯增加轻轨层停靠点。当前仅完成场景陈列与到站通行，列车出行交互仍未实现。

## 历史 v4：用户否决整片裁空的处理

- `tunnel-train-cutaway-left-openings-v4.png`：列车保持正面横剖面，隧道左侧与列车左侧各留一个简单开口，两个开口朝左贯通；座椅与扶手移到右侧，左侧通行处无阻挡。
- 去除 v3 右侧附加门框与外接走道，恢复紧凑拱形轮廓。用户要求的是原有结构开口，不是新增入口建筑。
- 原始输出另存 `tunnel-train-cutaway-left-openings-v4-source.png`，真实透明 PNG。内置 imagegen 提示词见 `tunnel-train-cutaway-left-openings-v4.md`。
- 售票区依旧单独保留 `ticket-office-standalone-v2.png`。本次交付图片，尚未接入游戏交互。

## 历史 v3：开口方向与附加结构被用户纠正

- `tunnel-train-cutaway-open-doors-v3.png`：保留正对屏幕的方向，列车改成能看见座椅、扶手和地板的正面横剖面；右侧车门与隧道门开启，通过同高的水平通道连接车内地板。
- `tunnel-train-cutaway-open-doors-v3-source.png`：内置 imagegen 原始输出，保留透明通道，未后期合成。
- 售票区仍单独使用 `ticket-office-standalone-v2.png`，与隧道列车图片分别交付。
- 完整编辑提示词见 `tunnel-train-cutaway-open-doors-v3.md`。当前为图片交付，尚未实现碰撞、进出车或车门交互。

## 历史 v2：分开交付，列车尚未剖开

用户明确拆分方式：**售票区一张、隧道内停着正面列车的画面一张**。列车头正对屏幕，保留原图左侧售票区设计；不再采用横向站台与车厢侧剖面构图。

- `ticket-office-standalone-v2.png`：独立售票区，站点线路屏幕在上方，售票员帽子带纸质票图标。
- `tunnel-with-train-front-v2.png`：独立隧道及正面列车，车头正对观众。
- 两张均为透明 PNG，保留各自 `-source.png` 原始生成图，未合成、未改动像素；尚未接入游戏功能。
- 使用内置 imagegen；完整提示词见 `light-rail-separated-v2.md`。

## 历史 v1：构图被用户纠正

用户要求：显示轻轨站点的屏幕、隧道中央的轻轨车厢剖面，以及设有售票员的柜台；售票员帽子上有纸质票标志。

- `light-rail-station-cutaway-v1.png`：完整横版场景图，站点线路屏幕在左上，左侧售票柜台，隧道与车厢纵向剖面在中右部。
- `light-rail-station-cutaway-v1-source.png`：内置 imagegen 原始图，原样保存。
- 按项目成熟手绘画风制作，以百货售货处作为描线、色块与火柴人售票员参考。帽徽改为票形，不采用 S 币徽记。
- 本次交付静态场景图片，尚未接入游戏功能。

## 工具与最终提示词

使用内置 imagegen，非 CLI。

```text
Use case: stylized-concept.
Asset type: one complete wide landscape scene illustration for the existing 2D side-view game Bounty Hunter, showing a LIGHT RAIL STATION. This is an environment scene, not a monitor mockup, collage, sprite sheet or infographic.
Primary request: include a station route-display screen, a tunnel with a light rail carriage cutaway in its middle, and a ticket counter containing ONE ticket seller whose cap bears a PAPER TICKET SYMBOL.

Composition: wide approximately 16:9 game-screen composition, strictly orthographic side elevation with a clear horizontal platform. On the LEFT is a compact ticket counter and one white-round-headed black stick-person ticket clerk behind it. Above/near this area is ONE clearly visible rectangular electronic route screen: a simple horizontal rail route line with several connected circular station dots, one current-stop dot highlighted; restrained cream/cyan against charcoal screen, no invented station names or legible text. Center and RIGHT are a large horizontal tunnel chamber seen in longitudinal side cutaway. In the middle of that tunnel is ONE full light-rail carriage, long side-on view, with its near side wall cut away to reveal the interior: simple blue bench seats, a few vertical handrails and hanging handles, door openings, floor, roof and two visible wheel bogies on horizontal rails. Show its complete recognizable carriage structure, not merely an intact exterior with windows, and not the circular front cross-section of a train. The tunnel surrounds the train with clear structural separation from the platform and ticket area. Keep the tunnel lit enough for all features to read, flat dark desaturated blue-gray back wall. Ground/platform drawn as a flat side-view top edge with a shallow structural thickness, not a large tilted floor plane.

Ticket seller: exactly ONE clerk, same anatomy and style as the supplied counter reference: white circular face, two small black dot eyes, thin simple black stick torso and arms, no bulky human body, realistic fingers, gloves or shoe blocks. A dark railway-style peaked cap with a prominent small ivory PAPER TICKET icon at its front: a horizontal rectangular ticket with semicircular notches at both short ends and a short dashed perforation line, outlined dark. Make the ticket pictogram clean and clearly recognizable. NO S letter or coin emblem on this cap. Clerk stays behind counter. Plain warm muted brown ticket counter with a simple small ticket slot; no text panels needed.
Input image is STYLE AND CLERK ANATOMY REFERENCE ONLY: copy the mature modest hand-drawn game language, controlled dark ink outlines, broad marker/acrylic flat fills, slightly handmade edges, spare detail, simple stick-person face/body. Do NOT copy its pair of clerks, S cap badges, existing shop lettering, exact shop counter or checkerboard background.

Palette and medium: ordinary mature hand-drawn game art, near-black blue-black pen contours with mild natural line variation; slate-blue/gray station masonry and tunnel, light gray train shell with muted blue band/seats, limited warm cream station lights and brown ticket counter. Sparse wear marks, 1-2 flat shadow tones, broad clean color shapes, readable at 1280x720. No photorealism, 3D render, isometric view, strong perspective/vanishing point, elaborate texture, dense hatching, childish crayons, shiny PBR metal, dramatic glow or cinematic bloom.
One cohesive finished station scene fills canvas edge-to-edge, opaque background. No screen bezel around the whole scene, computer hardware, UI/HUD overlays, title, captions, logos, watermarks, random lettering, extra people, monsters or unrelated props.
```
