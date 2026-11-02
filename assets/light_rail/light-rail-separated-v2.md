# 轻轨站独立素材 v2：生成记录

用户确认：售票区一张、隧道内停着正面列车的画面一张。售票区沿用旧图左侧设计，列车改为正对屏幕；两次内置 imagegen 独立生成，没有后期拼图。

输入参考：light-rail-station-cutaway-v1.png。输出保留真实透明通道，原始图另存 -source.png。

## 售票区最终提示词

```text
Use case: precise-object-edit.
Asset type: ONE independent ticket-office game sprite on genuine transparent background.
Input 1: edit target. The USER APPROVED ONLY THE LEFT-HAND ticket-office area of this picture. Recreate that accepted area faithfully as a complete separate standalone asset. Remove everything to its right: no train, tracks, tunnel, station platform or surrounding scene.
Preserve the design of that left-hand area: one rectangular dark route-display screen above the booth, showing a straight pale cyan line connecting five cream circular station dots, with the middle stop ring highlighted; gray metal frame and short supports. Below it a small ticket window in a warm muted wooden surround; one white round-headed black stick-person ticket clerk behind the chest-height wooden counter. Two small black dot eyes, simple black thin-line torso and arms, no flesh human body. Dark peaked cap with a clearly legible PAPER TICKET pictogram on its front: ivory rectangular paper ticket, semicircular notches at both short ends, short dashed perforation line; NO letter S and no coin badge. A restrained warm interior ceiling light. Counter front has a small cream-bordered horizontal ticket slot. Keep the same booth proportions and original simple geometry, straightforward front elevation. Include only a narrow gray masonry border around the unit and a small horizontal sill/base under it, not a wide wall or floor.
Mature ordinary hand-drawn game illustration: blue-black hand-inked outlines with mild natural variations, broad acrylic-marker flat color blocks, muted gray/slate, warm brown and ivory. Controlled small color variation, sparse detail, no dense noise, photorealism, shiny 3D/PBR material, child crayons, excessive gradients or vector-perfect lines.
ONE centered compact complete asset with modest safe margins, front-facing orthographic elevation. Opaque booth interior but TRUE transparent alpha everywhere outside the unit. No white backdrop, checkerboard baked into the image, cast shadow, UI labels, readable text, border around canvas, extra people or extra objects. This is a separate image from the train/tunnel asset.
```

## 隧道内正面列车最终提示词

```text
Use case: stylized-concept.
Asset type: ONE independent FRONT-FACING tunnel-and-light-rail illustration for the 2D game Bounty Hunter, on genuine transparent background.
User correction: the previous side-on station/platform composition was rejected. Now the VIEWER LOOKS STRAIGHT INTO A TUNNEL ENTRANCE and a LIGHT RAIL TRAIN is parked INSIDE the tunnel, with its NOSE POINTING DIRECTLY OUT AT THE VIEWER. Draw tunnel and train together as this single asset, separate from the ticket-office asset.
Input 1 is style/color reference ONLY: preserve its controlled dark blue-black hand-drawn outline and slate-gray architecture, light-gray railcar shell with a restrained blue stripe, warm small lights. Do NOT copy its side-on carriage cutaway, long platform, ticket office or route screen.
Composition: centered frontal elevation of a broad rounded arch tunnel mouth in blue-gray masonry with a thick clear rim. Inside the opening, ONE light rail train FRONT FACE centered and upright, complete and unobscured, occupying about two thirds of the inner tunnel's width and most of its height while leaving clear dark clearance above and at the sides. The train is a modest urban light rail vehicle: gently rounded rectangular front, large dark blue-gray front windshield with a small simple wiper, two restrained pale-cream lower front lamps, muted blue horizontal band and light-gray front shell, small dark undercarriage/coupler at bottom. Plain front display area without words. Bilaterally balanced face, both lamps equally visible. Camera on the exact centerline at train head height, both left and right edges symmetrical: absolutely no long side of the carriage, no three-quarter view, no side cutaway and no visible cabin interior. A short pair of steel rails runs beneath it to the tunnel threshold. Interior background is opaque dark slate, not pure black, with at most one recessed arch and two little warm wall lights. The darkness must be limited to the tunnel opening. Outside the masonry outline is genuine transparent alpha. Minimal short horizontal footing, no sweeping station floor, platform or countryside.
Style: ordinary mature original hand-drawn game art matching the supplied image, sparse slightly uneven ink contours, broad marker/acrylic FLAT FILLS, 1-2 discrete shadow tones, restrained hand-made variation, clear readable forms. Flat 2D frontal drawing with only shallow depth inside the opening. No dramatic receding perspective, photography, 3D, PBR/chrome, complex reflections, dense texture, heavy grunge, glow, bloom, child crayons or excessive realistic shading.
One complete centered tunnel-and-train asset with small safe margins, approximately square composition, enough space that the outer arch and train bottom are not clipped. No ticket booth, clerk, route-map screen, people, text, station labels, currency emblems, logo, watermark, UI, montage or paired panels.
```
