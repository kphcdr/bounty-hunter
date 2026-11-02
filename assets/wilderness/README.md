# 野区地面资产

野区现已接入独立的成熟手绘远景背景，素材、画风依据与生成提示词见 [背景说明](background/README.md)。

- `pale-soil-red-grass-floor.png`：第一版二维侧视野区连续地板，上沿红草较稀疏。
- `pale-soil-red-grass-floor-v2.png`：第二版。红草铺满整条上沿并向下垂，但草叶细节过强。
- `pale-soil-red-grass-floor-v3.png`：当前推荐版。使用较成熟的手绘泥土与石粒，上沿为连续的平涂红草层，下方仅保留短而参差的草尖。
- `pale-soil-red-grass-floor-v4-child-doodle.png`：已否决的儿童涂鸦试验版，仅为非破坏式回溯保留。
- `pale-soil-red-grass-floor-source.png`：ImageGen 原始生成文件，保留绿色抠图底以便回溯。
- `pale-soil-red-grass-floor-v2-source.png`：第二版 ImageGen 原始生成文件，保留绿色抠图底以便回溯。
- `pale-soil-red-grass-floor-v3-source.png`：当前推荐版的原始生成文件，保留绿色抠图底以便回溯。
- `pale-soil-red-grass-floor-v4-child-doodle-source.png`：儿童涂鸦版原始生成文件，保留绿色抠图底以便回溯。
- `old-wood-ramp-v1.png`：野区旧木板斜坡第一版的透明素材。原件保持水平，进入地图后可按地形向任意方向倾斜；木板有磨损、裂纹、缺角与钉子，但行走面保持连续。尺寸为 2225 × 153。
- `old-wood-ramp-v1-source.png`：调整为水平后的绿色抠图源文件。
- `old-wood-ramp-v1-diagonal-source.png`：ImageGen 最初生成的斜向源文件，保留用于回溯。
- `old-wood-ramp-v2-side-view.png`：当前推荐的野区旧木板平台。改为严格二维平视，仅露出极薄的顶部行走沿，主体为木板正侧面；原件保持水平，进入地图后再按坡度旋转。透明尺寸为 2147 × 119。
- `old-wood-ramp-v3-overlapped.png`：根据反馈制作的搭接结构版。保留第二版顶部的平视踩踏沿，移除下方整排墙板，换成少量长短不一、相互覆盖的短木板；不再表现为钉成一体。透明尺寸为 2172 × 95。
- `old-wood-ramp-v3-overlapped-source.png`：搭接结构版的完整透明画布源文件。
- `vines/thin-pale-red-leafy-vine-v1-transparent.png`：细藤蔓透明版，只允许从二、三级平台向下垂。
- `vines/thick-white-thorn-vine-v2-transparent.png`：粗藤蔓透明版，可从二、三级平台向下垂或向上攀爬。

当前地图使用 `old-wood-ramp-v3-overlapped.png`。野区会把地面视为零级、Y=`505` 视为一级、Y=`425` 视为二级；二级附近且更高的 Y=`345` 平台视为三级。地图只选择少量无遮挡的最近邻搭设斜坡；斜坡拥有与画面一致的倾斜行走碰撞，不会为每个平台强制生成。

藤蔓根部接在平台底面的左右外缘，并按“平台 → 藤蔓 → 斜坡”的层级绘制。下垂藤蔓经过更低的平台时保持完整长度并显示在平台前方，不会被下方平台截断。
