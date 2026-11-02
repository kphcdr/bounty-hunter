# 新武器素材：机关枪、加特林与地震法杖

生成工具：内置 imagegen，真实透明 PNG。已通过 `scripts/combat_weapon_art.gd` 接入背包、物品预览、战斗持械和状态栏图标。地震法杖双手下砸和岩峰推进已接入正式战斗流程，未改动商店价格及初始装备。

- `machine-gun-v1.png`：机关枪，现实单管机枪结构，枪口朝右。
- `gatling-m314-v1.png`：加特林，按用户指定的 M314 转管机枪方向设计，枪口朝右。
- `earthquake-staff-v2-black-cracks.png`：当前法杖版本。长木杖、开裂灰岩杖头，裂纹按用户修正改为黑色。接入时建议整体可见高度约 56 px，略低于约 62 px 的玩家。
- `earthquake-staff-v1-source.png`：旧版黄色裂纹，仅供回溯。

## 生成提示词

### machine-gun-v1

```text
Use case: stylized-concept. Create ONE production sprite for the Chinese 2D side-scrolling game Bounty Hunter. Input images are STYLE REFERENCES ONLY: image 1 existing gray pistol, image 2 existing dagger, image 3 existing red slime. Match the pistol and dagger's clear thick near-black slightly hand-inked contours, simple mature hand-drawn acrylic-marker flat fills, restrained two-tone shading and slight natural fill variation. No photorealism, no 3D, no shiny metal, no high frequency texture, no complex gradients. True transparent background, full isolated object with small safe margins, no cast shadow, text, watermark, ground, frame, hands or person. Original weapon asset; no logos.
Primary request: a realistic-structure conventional single-barrel general-purpose MACHINE GUN, visually distinct from a rotary minigun. Strict flat orthographic side profile, stock at left, long barrel pointing horizontally right. Recognizable shoulder stock, receiver, simple pistol grip with open transparent trigger guard, long gas tube and barrel, restrained perforated barrel shroud, compact olive-gray ammunition box mounted under receiver and a short visible brass belt. Folded bipod parallel to barrel, no tripod. Steel gray and charcoal with desaturated olive ammo box and few muted brass cartridges. Simplify small mechanics for legibility in a game icon. Wide landscape canvas, whole silhouette centered. Do not depict an assault rifle or rotary barrel weapon.
```

### gatling-m314-v1

```text
Use case: stylized-concept. Create ONE production sprite for the Chinese 2D side-scrolling game Bounty Hunter. Input images are STYLE REFERENCES ONLY: image 1 existing gray pistol, image 2 existing dagger, image 3 existing red slime. Match the pistol and dagger's clear thick near-black slightly hand-inked contours, simple mature hand-drawn acrylic-marker flat fills, restrained two-tone shading and slight natural fill variation. No photorealism, no 3D, no shiny metal, no high frequency texture, no complex gradients. True transparent background, full isolated object with small safe margins, no cast shadow, text, watermark, ground, frame, hands or person. Original weapon asset; no logos.
Primary request: a heavy M314-style handheld Gatling rotary minigun. Orthographic SIDE PROFILE, rear housing at left and six long parallel rotary barrels pointing horizontally right, cylindrical rear motor housing, two reinforcing barrel rings and round muzzle cluster end plate. Clearly show multiple separate parallel barrels and heavy recognizable minigun silhouette. Carry handle above rear body, rear firing grip below/behind body, short curved ammunition feed entering housing. No shoulder rifle stock, no tripod, no mount, no operator. Six-barrel cluster is the main shape, not a single fat cannon. Flat steel gray, dark charcoal, few lighter gray bands, muted brass on short feed. Wide landscape sprite. Avoid dramatic perspective or foreshortening; show only a thin end-face rim if needed.
```

### earthquake-staff-v1

```text
Use case: stylized-concept. Create ONE production sprite for the Chinese 2D side-scrolling game Bounty Hunter. Input images are STYLE REFERENCES ONLY: image 1 existing gray pistol, image 2 existing dagger, image 3 existing red slime. Match the pistol and dagger's clear thick near-black slightly hand-inked contours, simple mature hand-drawn acrylic-marker flat fills, restrained two-tone shading and slight natural fill variation. No photorealism, no 3D, no shiny metal, no high frequency texture, no complex gradients. True transparent background, full isolated object with small safe margins, no cast shadow, text, watermark, ground, frame, hands or person. Original weapon asset; no logos.
Primary request: an EARTHQUAKE MAGIC STAFF concept, one upright long slender staff in front elevation, designed to stand approximately 90 percent of player height when equipped (player is about 62 game pixels tall, intended staff about 56 pixels). This is a long staff, not a short wand or mace. On a tall portrait canvas show entire staff tip to foot. Long slightly organic dark warm brown wooden shaft with a few simple wraps at hand level. Crown is a modest irregular angular gray rock split into two interlocking tectonic rock pieces by ONE bold jagged fault-line fissure, containing a thin muted ochre seam; two staggered horizontal sediment strata carved into stone communicate displaced earth plates. The stone head must stay compact: about one fifth of overall staff height, about 3 shaft widths broad, not a giant hammer. A simple dark stone collar clasps rock to shaft. A small zigzag fault-line motif carved near upper shaft repeats earthquake theme. Palette warm brown, slate gray, restrained sandy ochre; strong clear silhouette, 1-2 shadow tones, grounded earth magic. NO crystal ball, skull, wings, leaves, lightning bolts, electric effects, floating debris, aura or giant horns. The fissure must read as cracked earth rather than electric lightning. No character or scale ruler in output.
```

## 黑色裂纹修订提示词

```text
Use case: precise-object-edit. Edit the provided earthquake staff sprite. Change ONLY the ochre/yellow/gold fissure accents to near-black: the main jagged split running through the rock crown, both horizontal rock strata/fault seams, and the zigzag fissure accent on the upper wooden shaft must all be solid dark charcoal/near-black, matching the existing outline. The fissure should look like an open black crack in stone/wood, not glowing gold, light or lightning. Remove all yellow/ochre glow from these fissure areas. Preserve EXACTLY the staff silhouette, long shaft shape, canvas size and positioning, gray stone facets, collar and foot cap, warm brown wooden shaft, cream grip wraps, existing thick ink outlines and flat shaded hand-drawn style. No new decoration or objects. Preserve true transparent background. Output only the revised staff.
```
