# 白色侧剖自动门提示词

使用内置 ImageGen 制作。红色版经位置修正后，再以同一张图进行绿色版定点修改；生成源保留，运行时图仅做相同裁切与缩放，保留原始 alpha。最终要求为顶部两侧探测仪，早期门身中段方案不使用。

## 初始侧剖结构

Use case: stylized-concept
Asset type: production transparent PNG sprite of an automatic door seen ONLY EDGE-ON, for the hand-drawn 2D side scrolling game Bounty Hunter.
Primary request: ONE extremely narrow upright WHITE automatic door slab seen in strict orthographic SIDE SECTION. To the player it reads as one tall vertical white line with visible thickness, NOT a front view of a doorway. Two tiny semicircular infrared detector housings project from its left and right edges at the same height, with a small RED GLOW just outside each detector. This is the CLOSED / red indicator version.
Geometry: tall slender vertical white rectangular slab, height about10 times the slab thickness, straight parallel vertical edges, complete flat top and bottom, no broad face or visible door opening. Its visible face is only the narrow white THICKNESS of the door, with one simple pale gray inner stripe for thickness, flat light gray edge shading, navy-black hand ink contours. At about35% down from top, mount TWO SMALL SEMICIRCLES, one on each side, matching each other. Each semicircle has its flat side attached directly to the door edge and curved side facing outward. Detector radius only around one-half the slab thickness: genuinely small, not large balls or radar dishes. Off-white detector body, tiny dark sensing lens; soft compact translucent red light follows the OUTSIDE curved rim of each detector, readable when small. No beam crossing the screen and no halo around the whole door.
Style: ordinary mature HAND-DRAWN 2D game illustration, broad acrylic marker flat white and light gray colors, restrained slight marker variation, clear dark blue-black ballpoint-like contour with a little human irregularity. Simple functional design, no elaborate mechanical detail, no photorealistic render. Red light is the only glow and is local and restrained, because explicitly required as a state indicator.
Composition: only one centered tall slim sprite, full object visible with enough transparent safety margin for red light; true alpha outside, no floor or wall. The two sensors are fixed to the slab at equal height. No front-facing double doors, wide doorway, doorframe arch, crossbar, handle, hinge, windows, buttons, locks, lettering, numbers, arrows, cables, base plate, setting, people, shadow or watermark. Absolutely no perspective, 3/4 view or 3D. Not a UI card or square icon background.

## 最终红色版：探测仪移到门顶

Use case: precise-object-edit
Edit target: the provided thin white automatic door seen edge-on.
Required correction: RELOCATE BOTH small semicircular infrared detectors from the upper-middle of the door to the VERY TOP of the door. The top edges of the two detector housings must align with the top edge of the white slab, like sensors installed at an automatic door's top header. Their centers are just one detector radius below the slab's top edge. One detector faces outward to the left and the other faces outward to the right. Keep them small. There must be NO sensors or colored marks anywhere halfway down the door.
Keep the same white narrow vertical door slab, navy ink contours, straight side profile and total top-to-bottom door geometry. Repair the vacated attachment areas to a plain continuous white vertical edge. Keep compact RED glow on the OUTSIDE curved rim of both top detectors, with only a tiny local soft halo. Closed/red state only.
Remove all of the long BLUE-GRAY light/shadow/haze outside the full-height door: it is not part of this design. Only the two small red sensor halos may extend beyond the hardware. Everything else outside the physical outline must be genuinely transparent alpha.
Mature ordinary hand-drawn game sprite: flat marker white/light gray fills and restrained navy outlines, no photorealistic metal. Preserve strict edge-on view, no visible door front, no doorway, floor, handles, labels, extra ornaments, gray backdrop, black backdrop or checkerboard. Output a single full-height transparent sprite with enough room around the detectors so their light is not clipped.

## 绿色开门指示版

Use case: precise-object-edit
Edit target: supplied top-sensor edge-on white automatic door, CLOSED red version.
Primary request: create the OPEN green-indicator version by changing ONLY the red infrared indicator light to GREEN. Recolor both top detector outer luminous red arcs, tiny red lens highlights and their red local aura to a clear medium GREEN (#35CE70). No red light should remain.
ABSOLUTE INVARIANTS: preserve the exact canvas dimensions, exact white slab top and bottom, exact slab width, same x center axis, all white gray and navy door hardware pixels, top-mounted small semicircular detector housings on BOTH SIDES, their sizes and positions. Both detector housings MUST REMAIN AT THE VERY TOP edge, not at the middle or upper third. Do not move them. Do not open a gap in the door, remove any part, change its silhouette, add a doorway or redraw geometry. State change is just red light -> green light.
Preserve genuine transparency and the original hand-drawn marker-and-ink visual language. No text labels, floor, wall, scene, icons, extra sensors, new colors on the white slab or extra props. Output a single tall thin transparent sprite, precisely aligned to the input.
