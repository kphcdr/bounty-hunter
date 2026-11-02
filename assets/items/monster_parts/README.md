# 怪物典型部位：赏金兑换素材

用途：国际赏金大楼用怪物典型部位兑换游戏货币时显示的背包/收购物品图标。按用户要求分别制作两件独立素材，采用 `docs/ART_STYLE_HANDOFF.md` 的成熟手绘平涂与深色描边。

- `yanren-claw-v1.png`：赝人的爪子，黑灰色细长爪部，三根弯钩尖爪，剪影清楚。
- `slime-crystal-orb-v2-soft.png`：按用户最新要求制作的史莱姆晶球新版；红色柔软团块，底部软塌摊开、边缘不规则，上方鼓起饱满半圆，无脸部。当前展示版本，待用户确认。
- `slime-crystal-orb-v1.png`：历史硬质切面圆球版；用户已要求改为柔软、不规则形状，勿再作为造型依据。
- 对应 `*-source.png` 保存内置 imagegen 原始生成图；v1 保留版本名，后续修改另存新版本。
- 图标默认透明 PNG，不烘焙数量、价格、兑换文字或界面框。
- 本目录负责美术交付，不设定怪物掉落概率、背包占格或货币兑换价格；这些由游戏相应程序决定。

## 工具与最终提示词

使用内置 imagegen；引用项目已有素材作为画风和角色配色参考。

### 赝人的爪子

```text
Use case: stylized-concept.
Asset type: ONE isolated collectible monster-part inventory icon for the 2D hand-drawn game Bounty Hunter; the bounty exchange item is called "赝人的爪子" (Yanren's claw).
Create a simple stylized near-black and ash-gray MONSTER CLAW with THREE distinct long slightly curved hooked prongs emerging from a short narrow shared dark base. A slender skeletal stick-creature claw, not a bulky furry animal paw, human flesh hand, ornate weapon or metal gauntlet. Smooth clean collectible base, no severed wound, blood, bone marrow or tissue. The three hooks spread just enough to be counted clearly at 48-64 pixel icon scale. Overall diagonal composition, narrow base lower left and hooked points upper/right, complete silhouette with safe margins.
Input 1 dagger is STYLE ONLY: copy the ordinary mature hand-inked outline weight, sparse internal lines and two-tone flat fill approach, not its shape or wooden handle. Input 2 Yanren is creature identity/color-language ONLY: its simple black stick-limb anatomy informs this dark narrow claw; do not draw its white face, eyes, teeth or body.
Style: mature modest original hand-drawn game illustration, near-black blue-black pen outlines with tiny natural irregularity, controlled acrylic-marker flat fills, muted charcoal body and one ash-gray flat lighter plane to make the curved keratin claws readable. Minimal restrained wear lines, no realistic texture, furry detail or dense hatching. Not polished chrome, jewelry, 3D, shiny gradient, child crayon, vector-perfect icon or gothic spikes.
Single compact square icon, isolated on genuine transparent alpha, around 85% canvas occupancy, no paper, checkerboard, background, ground, shadow, glow, text, labels, currency symbol, border, UI frame or extra objects. Output ONLY the finished independent claw sprite.
```

### 史莱姆晶球

```text
Use case: stylized-concept.
Asset type: ONE isolated collectible monster-part inventory icon for Bounty Hunter; the bounty exchange item is called "史莱姆晶球" (Slime crystal orb).
Create a compact ROUND RED CRYSTAL ORB, recognizable as a hardened/crystallized core from the game's red slime. Keep an almost circular clearly bounded silhouette, with only a FEW broad angular red facets inside it: deep crimson main fill, dark burgundy lower/right facets, a restrained lighter-red upper-left facet. It is a solid collectible crystal ball, not a cute slime creature or liquid puddle. NO eyes, mouth, smile, face, limbs, pedestal, spikes, floating particles, aura, decorative setting or large white sparkle.
Input 1 red slime is COLOR/IDENTITY REFERENCE ONLY: borrow its crimson/dark-red/light-red palette and simple fill language. Do not copy its dome silhouette or face. Input 2 dagger is STYLE REFERENCE ONLY: hand-drawn dark outlines, sparse inner structure, flat fill and game-icon readability.
Mature ordinary hand-drawn game illustration: slightly irregular near-black/blue-black pen contours, restrained acrylic-marker flat fills and controlled small color variation, 2-3 discrete red tones, sparse facet edges, readable at 48-64 pixels. Crystal quality expressed by a few flat color planes, not photorealistic glass, transparent lens effects, polished 3D gem render, mirror glare, smooth gradients, neon glow, noisy texture or child crayon.
ONE sphere centered with small safe margins in a square canvas; genuine transparent alpha outside its circular silhouette, solid red color inside. No checkerboard, white/black backdrop, scenery, cast shadow, words, logo, caption, watermark, border or UI frame. Output only the finished independent red crystal orb sprite.
```
