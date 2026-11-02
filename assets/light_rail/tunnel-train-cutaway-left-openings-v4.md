# 隧道与列车左侧简单开口 v4

用户最新要求：隧道开一个口，列车开一个口，均通向画面左侧。删除 v3 多余门框与外接走道，不新增入口建筑。

工具：内置 imagegen。编辑目标为 v3，v2 仅参考紧凑拱形和右侧轮廓。保留列车正面横剖面与独立售票区交付方式，新版不覆盖历史文件。

## 最终提示词

```text
Use case: precise-object-edit.
Asset type: standalone transparent 2D game asset, frontal transverse cutaway of a tunnel with a train inside.
Image 1 is the EDIT TARGET. The user wants a MUCH SIMPLER structural change: JUST A GAP IN THE LEFT TUNNEL WALL AND A GAP IN THE LEFT TRAIN WALL. Both openings lead towards the LEFT EDGE OF THE IMAGE.
Image 2 is a reference for the original COMPACT ROUND ARCH and intact RIGHT SIDE only. Restore that simple compact right arch/pier shape, without its opaque train nose.
Keep the train facing straight at the viewer and keep the open front cross-section so its cream cabin, blue seating, handrail, roof, horizontal floor and undercarriage are visible. Keep the current mature hand-drawn linework, colors, detail level and genuine transparent outer background.

Make exactly these edits:
- DELETE the entire projecting right-hand door structure, right-side corridor, bridge, gangway and extended walkway of Image 1. Restore a simple solid RIGHT train wall and solid RIGHT tunnel pier. Nothing projects outside the right arch.
- On the LEFT side of the train's exposed cross-section, simply OMIT a person-height stretch of the lateral wall above its floor, leaving a clear plain open gap facing LEFT. No door leaf, sliding mechanism, new door frame, box, black rectangle or external cabin. Move the blue bench and pole to the RIGHT of the interior so they do not block the left opening.
- At the SAME HEIGHT on the LEFT tunnel pier, simply OMIT a matching person-height stretch of masonry, leaving a plain clear horizontal opening to the LEFT outside edge. Keep the arch overhead and masonry below the floor intact. This is an interruption in the existing wall, NOT a newly attached room, entry hut or portal facade.
- The train's left opening and tunnel's left opening line up along a simple horizontal floor level. A player could walk rightward from the LEFT outside edge straight through these two gaps into the cabin. Only the minimal existing flat floor/threshold within the original arch is needed, NO long bridge, access corridor, raised platform, ramp, steps or architectural extension.
The leftward route must be visibly unobstructed, no remaining wall panel or arch pier across it. All access openings face LEFT; there is NO access opening on the right.

Preserve ONE compact arch-shaped silhouette, center-facing train transverse cutaway, white/light gray train shell with blue stripe on remaining panels, slate-gray tunnel with restrained small warm lights, simple cream/blue passenger interior. Sparse pen outlines, controlled acrylic-marker flat fills. No dramatic perspective, photorealism, 3D/PBR, extra scenery, characters, ticket booth, text, arrows, diagrams, multiple panels or compositing presentation. Show the entire asset with modest margins. True transparent alpha outside the structure and through the left access gap; colored opaque cabin/tunnel interior.
```
