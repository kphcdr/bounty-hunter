# 战斗界面生成提示词

使用 Codex 内置 ImageGen。当前推荐 v3 连续血条与专用野区背景；独立 UI 请求真实透明背景，背景请求不透明。仅作机械裁切与尺寸适配，保留原始 alpha。人物不经重新生成，使用游戏已有精灵复制排列。v2 十格版与 v1 分体版是历史方案。

## 连续血条与武器槽（当前推荐 v3）

Use case: ui-mockup
Asset type: ONE compact connected health-and-weapon status sprite for the 2D hand-drawn game Bounty Hunter.
Primary request: An empty continuous unsegmented horizontal health track on the left CONNECTED to one empty square weapon frame on the right, in one uninterrupted wooden casing, on actual transparent background.
Geometry: strictly front-facing, wide horizontal module approx 6.5:1 overall, outer edges share precisely the same top and bottom, centered with minimal alpha padding. Left bank about84% of width, right socket about16%. Left interior is ONE SINGLE dark brown-gray rounded rectangle spanning the whole left bank, no sections, no grid, no ticks, no dividers inside health track; right interior ONE dark empty square socket. One shared wood divider ONLY BETWEEN the continuous health track and the weapon socket. Both interior apertures approximately same height. Frame simple flat honey brown wood, navy-black ballpoint outline, very sparse woodgrain. The frame height is uniform across both components. Health filling and weapon image will be overlaid by game later.
Style: ordinary mature game hand drawing, acrylic marker large flat restrained colors and slightly human blue-black ink outline. Avoid child crayon, ornate fantasy, realistic bark, gradients, glossy highlights, 3D depth.
Constraints: only a single connected status module; truly continuous health recess, ZERO health dividers; absolutely blank equipment well with no icon or weapon silhouette. No labels HP names numbers, hearts, colored fills, bolts, screws, scenery, characters, shadows, perspective, checkerboard or watermark. Transparent outside the casing. Clear scaled down to390x60.

## 专用野区战斗背景（当前使用）

Use case: stylized-concept
Asset type: dedicated full-bleed 16:9 BATTLE ARENA background for Bounty Hunter 2D side-view game, opaque, intended1280x720.
Primary request: Quiet pale-soil red-grass wilderness combat clearing with several DISTANT blood-eye mushrooms and subtle decorative scenery along far sides, ample uncluttered open center for animated combatants to attack and recoil.
Composition: top35% low-contrast dusty mauve gray sky, reserved for HUD overlay. Far horizon around50% image height. Three gently layered pale gray beige and muted rose low hills with faint horizontal mist bands. Distant mushroom pairs clustered at left and right midground between45% and65% image height, at small scale, never big foreground obstacles. Each mushroom pair has two separated individual plants, upright half-round creamy white caps, simple thin red vertical pupil motifs on caps, pale gray beige stems curling gently toward one another without touching, sparse small red hairs. Caps point UP. Add a few much smaller mushrooms farther back and sparse red grass tufts and small smooth gray stones at scene edges.
Bottom combat ground: wide level pale gray-beige earth side-view floor with clear almost horizontal red grass top edge at approximately82% height. Below edge shallow side-visible soil with restrained few pebbles; no top-down perspective floor or vanishing point. Center from x25% to75%, y43% to81% remains visually quiet and unobstructed, leaving spacious room for fighter motion and hit effects. Keep some ground beyond both ends, no UI frames or blank rectangular boxes baked in.
Style: ordinary mature hand-drawn GAME art, acrylic marker BROAD FLAT COLORS with restrained unevenness, navy-gray ballpoint contours, one or two flat shadow tones. Modest detail, simplified clear silhouette; low-contrast background lighter than foreground characters and HUD. Not masterpiece painting, not child crayon, not photorealistic, no 3D rendering.
Color: low saturation pale gray soil, dusty mauve sky, sparse muted red grass, creamy mushroom caps with tiny red motifs. Decorative interest from plant silhouettes and subtle hills, not noisy texture.
Constraints: background scenery only; no people, creatures/fighters, weapons, health bars, text, logos, sun/moon, buildings, ruins, gothic spikes, blood gore, magical glowing panels or dramatic lighting. Mushrooms far behind fighting stage. Full opaque landscape with no border or transparent holes.

## 一体式十格血量与空武器槽（历史 v2）

Use case: ui-mockup
Asset type: integrated reusable combatant STATUS ROW base sprite PNG for Bounty Hunter 2D game, genuine transparent background.
Primary request: Generate exactly ONE compact horizontally connected wooden UI module containing TEN EMPTY HEALTH CELLS on the LEFT and ONE EMPTY SQUARE WEAPON SOCKET on the RIGHT. Both belong to a single continuous casing, their TOP AND BOTTOM EDGES EXACTLY ALIGN. This uniform one-row sprite will be repeated for every ally and enemy so it must have clean repeatable geometry.
Composition: strict front orthographic elevation, approximately overall 6:1 width to height, occupies most canvas with modest transparent margin. One horizontal honey-ochre wood frame, lightly rounded outer corners, navy-black ballpoint-style outline. Left health bank occupies roughly 82% of width, right weapon socket about16%, small shared vertical wooden divider. Weapon aperture must be square, located inside the frame, identical top and bottom alignment to left health cell apertures.
Health bank: EXACTLY TEN individual narrow rectangular dark muted brown-gray EMPTY wells in a single straight horizontal row, equal widths, equal heights, equal spacing, all ten visibly separated by thin warm wooden ribs and dark contours. Count carefully: 1 2 3 4 5 6 7 8 9 10. There must not be 9 or11. Health wells span the same vertical extent as the weapon socket. Health filling will be inserted dynamically afterward, so all10 are EMPTY and contain no red, icons or labels.
Weapon socket: exactly ONE EMPTY dark muted brown-gray square recess at right, with matching simple outline, absolutely blank. No weapon silhouettes, no fists, no letters, no decorative symbol.
Style: ordinary mature hand-drawn game illustration, acrylic-marker broad flat warm wood colors with sparse horizontal grain, clear controlled navy-black ink outline and mild human irregularity. Simple two-tone wood, predominantly flat fills. Matching the game's wooden HUD, no elaborate fantasy ornaments, no photorealistic grain, no dramatic lighting.
Constraints: only a single connected status module, ten empty health compartments plus one larger empty square equipment compartment; left and right heights equal; entirely straight horizontal stance; no isolated separate pieces; no red fill; no text numbers HP labels names icons characters weapons shadows background paper grid checkerboard metal screws rivets protrusions or 3D perspective. Genuine alpha outside the module. Must remain readable scaled to approximately420x70 pixels.

## 血量填充

Use case: ui-mockup
Asset type: standalone RED HEALTH FILL sprite, one simple long narrow strip, for modular 2D hand-drawn game UI.
Primary request: exactly ONE horizontal muted brick-red health fill strip on true transparent background. This separate sprite will be clipped from right to left by game code inside an empty wooden health bar.
Geometry: a continuous solid rounded rectangle, approximately 18:1 width to height, perfectly horizontal and complete, slightly rounded ends with long straight top and bottom. No frame or surrounding casing. Red content occupies whole shape, not a partially filled health bar. Small transparent margins only.
Style: mature simple hand-drawn acrylic marker broad flat brick-red color, tiny restrained darker-red overlapping marker variation, simple and clear when shrunk to 240x18 pixels. Not glossy, no dramatic lighting, no gradient, not dirty. Keep edges close to straight, not a torn-paper shape.
Color: muted red #B4433D with sparse #A43834 marker variation. No navy or black outline around this fill.
Constraints: no text, numbers, HP label, hearts, icons, dividers, segments, tick marks, frame, wood, weapon, characters, scenery, shadow, glow, highlight streak, 3D, child crayon, checkerboard. Transparent background around a single red strip.

## 初始分体血条（历史源图）

Use case: ui-mockup
Asset type: standalone reusable EMPTY HEALTH BAR TRACK PNG sprite for the 2D side-scrolling game Bounty Hunter / 赏金猎人.
Primary request: Generate exactly ONE horizontal empty health bar track, reusable for every ally and enemy, no characters, no weapons, no numbers or letters. Actual transparent background.
Style: ordinary mature hand-drawn game illustration, controlled acrylic-marker flat warm ochre wooden outer casing, navy-black ballpoint-style contour with slight human unevenness. Simple broad flat colors with sparse grain, matching the existing hand-drawn wooden game HUD. Not childish crayon, not photorealistic, not 3D, not ornate fantasy.
Geometry: strict frontal orthographic flat UI. A long straight horizontal rounded rectangle, width to height 8:1, complete and centered with only a little transparent padding. Outer casing warm honey brown, thick clean dark ink outline. Inner aperture a simple continuous empty muted dark gray-brown flat track, not red, with a thin inner dark contour. Inner aperture follows approximately x=6% to94% and y=25% to75% of the sprite. Space for a separately overlaid red fill. Long horizontal edges nearly straight to permit pixel clipping. Corners only slightly rounded. No side ornaments, heart icons, rivets, bolts, screws, stripes, ticks, protrusions or floating objects.
Constraints: only the single EMPTY bar sprite; completely empty center, no red fill, no baked labels HP or team names. Genuine alpha outside the sprite, no background scene, no shadow, no glow, no perspective, no checkerboard. The asset must remain clearly readable downscaled to 250 by32 pixels.

## 初始分体武器槽（历史源图）

Use case: ui-mockup
Asset type: ONE reusable empty WEAPON SLOT PNG sprite for the 2D hand-drawn game Bounty Hunter / 赏金猎人.
Primary request: A single square empty equipment socket that can be placed next to any ally or enemy health bar. Genuine transparent background.
Style: ordinary mature hand-drawn acrylic-marker flat color game art; clear slightly uneven navy-black ballpoint-style outlines, warm honey ochre wooden frame with only sparse restrained horizontal wood grain. Two simple tones, not detailed photorealism. Match a warm honey wooden health bar with a muted dark gray-brown interior and navy outline.
Composition: exactly ONE front-facing square slot with lightly rounded corners, centered, occupies most of canvas with small transparent margin. All four frame borders approximately 10% of square width. Outer outline consistent dark navy, slim inner navy outline. Interior completely blank muted dark brown-gray flat inset. The center is reserved for an equipped weapon image supplied by game code, it must contain absolutely nothing.
Constraints: no weapon, dagger, gun, silhouette, question mark, heart, text, numbers, symbols, bolts, decorative metal, tabs, side objects, shadows, glow or scene. Not child crayon, not polished vector, not 3D, no perspective. Readable at64x64. Alpha outside only, dark blank interior. No checkerboard baked into image.
