# 百货售货页面素材提示词

使用 Codex 内置 ImageGen；保留生成源图，运行时 PNG 仅机械裁切透明边距并适配尺寸。售货台复用现有 `assets/department_store/department-store-sales-counter-stick-v1.png`，由游戏既有分层方法显示。`purchase-page-shell-v2.png` 为 Godot 直接导出的组合底板，半透明黑底、空对白和售货台单独组装，不含商品及其文案。v2 在原生界面中将售货台移到右下角，黄白色空对白放在左边，只有一个指向售货处的三角凸起；边框原图不重新生成。

## 主边框

Use case: ui-mockup
Asset type: reusable EMPTY OUTER FRAME PNG for a rectangular department-store purchase panel in Bounty Hunter, a 2D hand-drawn game.
Primary request: exactly ONE empty rectangular wooden border, landscape aspect ratio roughly 26:15 (1.73:1). There must be genuine TRANSPARENCY both OUTSIDE and INSIDE the frame. This is only a border overlay: the game will draw a semi-transparent black background and all content separately.
Style: ordinary mature hand-drawn game art, acrylic-marker flat muted warm honey-brown wooden strips with sparse broad darker grain, clear deep navy-black ballpoint-like outlines with slight human irregularity. Match a simple warm wooden sales counter and existing game HUD. Structure clear and modest, no elaborate fantasy ornaments, no glossy rendering, no childish crayon.
Geometry: four thin continuous wooden strips forming a complete rectangle, small lightly rounded corners, straight nearly parallel edges. Border thickness only about2% of total width. Even thickness, slightly darker inner contour, same restrained hand-drawn style throughout. Large rectangular inner opening is COMPLETELY EMPTY TRANSPARENT. Center the frame and retain a small transparent safety margin. No divisions, no horizontal separator, no icon slots inside, no header plaque.
Constraints: one empty outer border only; no text, labels, logos, prices, numbers, items, staff, countertop, dialogue balloons, paper, shadows, glow, perspective, screws, rivets, decorative leaves or extra ornaments. Do not fill the central opening with any color, white, gray, black, parchment or a checkerboard. Actual alpha transparency in the interior as well as the exterior.

## 通用空商品框

Use case: ui-mockup
Asset type: ONE reusable EMPTY PRODUCT DISPLAY ROW sprite for a department-store purchase interface in the hand-drawn 2D game Bounty Hunter.
Primary request: a single horizontally oriented rectangular empty item card with one SQUARE empty icon socket on the LEFT, and one much wider completely empty description area on the RIGHT. All product icons, names and descriptions will be supplied by game code later. Generate the empty reusable frame only.
Geometry: wide compact rectangular card, overall about 4.3:1 aspect ratio. Strict frontal flat view. Thin outer honey-brown wooden frame with subtle navy-black pen outline and lightly rounded corners. Left square socket takes around20% of overall width, has equal inner width and height; place one slim wooden vertical divider immediately after it. Right description region occupies remaining75%, one uninterrupted blank space, not ruled or subdivided. Left and right are inside same connected rectangular casing. Both recesses have NO FILL and are genuinely TRANSPARENT; game draws dark semi-transparent interiors. Slightly generous breathing room around icon square. Clear aligned geometry to repeat in a scrollable product list.
Style: ordinary mature game illustration, acrylic-marker broad flat warm ochre wood and sparse darker brown grain, controlled navy-black ballpoint outlines, slight natural handmade edge variation. Simple modest detail, matching a wooden sales counter. Not photorealistic, not 3D, not ornate, not child crayon.
Constraints: one card only, complete object with small transparent margins. No actual item, no item silhouette, no text, letters, numbers, placeholder dashes, mock writing, title bars, name labels, description lines, prices, currency icons, buy buttons, hearts, stars, arrows, rivets or ornament. Square icon well on left MUST BE EMPTY. Wide right region MUST BE EMPTY. True alpha outside and inside the two empty recesses, no solid paper, black panels or checkerboard baked in.
