# 保留墙体的左侧通道 v5

用户要求：开口要有玩家那么高，在保留隧道墙壁的基础上生成通道，不能直接裁掉左侧结构。列车仍为正面剖面，左侧车门开启。

工具：内置 imagegen。先参照 v4、完整墙体 v2 和玩家比例补回左侧墙壁，再逐步修正通道衔接及列车左侧门板。最终选用打开车门的版本，原样保存为 PNG 及 -source.png；未进行像素编辑或拼图。未接入游戏或验证实际碰撞尺寸。

## 墙体通道提示词

```text
Use case: precise-object-edit.
Asset type: standalone transparent hand-drawn game illustration of a frontal tunnel/train transverse cutaway.
Image 1 is the EDIT TARGET. The user rejected its LEFT access area because it looks like a large piece was simply erased/cropped away. REPAINT that empty area as actual wall architecture surrounding a human-height PASSAGE. Preserve the rest of the cutaway train and tunnel.
Image 2 shows the intact tunnel wall construction and thickness to restore.
Image 3 is PLAYER PROPORTION REFERENCE ONLY. Do not draw the player or any people; use the reference to make both passage openings comfortably tall enough for one standing player, with a little headroom.

Important geometry:
- Keep the camera facing straight into the train's transverse cross-section. Passenger cabin stays exposed and visible, cream interior, blue bench and handrail on the RIGHT. Keep the round tunnel arch and train front outline, track and undercarriage.
- REBUILD THE LEFT TUNNEL WALL, including a substantial blue-gray masonry upright, the front arch rim, wall panels, a thick lintel above the opening and solid masonry below the floor. The tunnel must still clearly have its left WALL. The curved arch cannot terminate in a bare dangling cut and the huge transparent wedge in Image 1 must be filled with painted architecture.
- WITHIN this rebuilt wall, create ONE proper rectangular walk-through portal that leads HORIZONTALLY TOWARD THE LEFT. It has a visible thick masonry lintel, side jamb/reveal surfaces, an opaque shaded back wall inside the short passage, and a flat floor. Show the tunnel wall thickness around the aperture so it reads as a passage BUILT THROUGH a wall, not the wall removed. Use modest shading on the reveals, not an oversized black/transparent missing chunk. The open exit continues off to the left of the local structure.
- The portal clear height should be about 85-90% of the cabin's clear standing height: full standing player height plus about 10% headroom. Clear passage height is measured from the actual walking floor up to its lintel. Keep the surrounding wall visible above, below and beside this portal.
- REBUILD THE LEFT TRAIN SIDE WALL as well, with its light-gray structural pillar, blue band, roof and lower body. Form ONE ordinary OPEN SIDE DOOR in that wall facing LEFT, tall enough for the same standing player. Keep a clear narrow door frame and the wall surrounding it; the sliding door panel is retracted into the wall. Do not just delete the whole left flank or roof corner.
- The tunnel passage and train's open left door align at the same horizontal floor height and visibly connect. The player could walk from the LEFT through the wall passage and then the train side doorway into the cabin. Preserve a short plain floor within the tunnel; do not attach an external corridor building, gangway, bridge, extra arch, booth or projecting door house.
- All access is on the LEFT. The RIGHT tunnel support and train wall remain intact.

Match the supplied art: mature ordinary 2D game hand-drawing, blue-black controlled outlines, broad flat acrylic/marker fills, gray-blue masonry, white/blue train, warm cream cabin lighting, sparse texture. Opaque colored architecture and passage interior; genuine transparent alpha only outside the asset silhouette and where an actual clear opening warrants it. Do not use alpha to remove the entire left structure. No photorealism, 3D/PBR, sharp dramatic perspective, new scenery, labels, arrows, characters, ticket booth, text, UI, multiple panels or montage. Complete compact asset with safe margins, no clipped structure.
```

## 通道连接修正提示词

```text
Use case: precise-object-edit.
EDIT the supplied image with ONE very localized correction to the left passage, preserving everything else.
The previous edit restored the wall successfully. Now make this short wall-enclosed passage genuinely connect from the LEFT outside to the train through an OPEN left train doorway.

1. The solid leftmost masonry upright currently runs vertically across the route. Replace ONLY the middle person-height stretch of that upright, BETWEEN the existing passage ceiling and passage floor, with the continuation of the passage. The masonry ABOVE its ceiling and BELOW its floor stays intact. Keep the rounded arch and the lower foundation. Crucially, PAINT a slate-colored corridor BACK WALL, ceiling underside, side-wall thickness/reveals and floor all the way to the leftward exit: this route remains a constructed enclosed passage through thick walls, NOT a big transparent eraser bite. The opening exits left, with visible built wall thickness above and below.
2. The train's LEFT side doorway must actually be OPEN. Remove the closed cream panel and window currently sitting inside that doorway. Keep the white/blue door jambs, lintel and remaining train wall. Show the open doorway leading directly between the left passage and the train interior; retracted sliding leaf hidden in wall. NO door slab or vertical solid pillar across the walking route.
3. Same flat floor level throughout. Door and passage clear height equals a full standing game player plus headroom, approximately 85% of the cabin's interior clear height. Keep the corridor modest and within the original left arch footprint, no external building, bridge, extension, extra arch or additional tunnel.
Preserve the right seat/handrail, cabin, cutaway front view, entire right half, train roof, round arch, rails, gray-blue masonry, mature hand-inked flat colors and genuine transparent outside background. No added people or labels. Do not remove entire left wall; keep substantial masonry above and below the opening, and visibly PAINT the enclosing corridor surfaces. This is a connected LEFTWARD wall passage, not a recess or closed alcove.
```

## 最终开门修正提示词

```text
Use case: precise-object-edit.
Make ONE localized change to the supplied image: OPEN THE TRAIN'S LEFT SIDE DOOR.

The current train door is the narrow upright beige panel with a tall dark window, just inside the LEFT EDGE of the warm cream passenger cabin. It is CLOSED. Remove that entire beige door leaf and its window, from the floor threshold to the top of its frame. Replace them with a clearly OPEN dark blue-gray doorway through which the adjacent left tunnel passage is visible. The door is slid into a pocket in the train wall; no visible door slab remains in the opening. Make this opening full standing-person height, with headroom. Preserve the narrow white/blue train structural frame surrounding it.

Keep ALL masonry walls and the built passage: left outer pier, lintel, passage back wall, floor, wall thickness. Do not erase those walls or make a transparent chunk. Keep the left route as a short wall-enclosed passage and align its floor with the open train side door. Keep the entire rest of the image exactly as it is: frontal train cutaway, cabin, right blue bench, handrail, arch, rails, colors, drawing style and transparent outside background. No new objects, no extra architecture, no arrows/text/characters. The only changed feature is the currently CLOSED BEIGE LEFT TRAIN DOOR becoming a CLEARLY OPEN DOORWAY.
```
