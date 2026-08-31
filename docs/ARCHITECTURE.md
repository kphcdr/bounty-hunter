# 架构与数据流

## 运行时组成

项目当前是单场景、少节点、以代码绘制为主的原型。入口为 `scenes/main.tscn`：

```text
Main (Node2D, main.gd)
├── Music (AudioStreamPlayer)
├── Player (CharacterBody2D, player.gd)
│   ├── Sprite2D
│   ├── CollisionShape2D
│   └── Camera2D
└── Interface (CanvasLayer)
    └── GameUI (Control, game_ui.gd)

GameState (autoload, game_state.gd)
```

世界地形、酒店、百货大楼和交互物不是独立场景，而是在 `main.gd` 中动态创建碰撞并通过 `_draw()` 绘制。这让原型迭代较快，但也意味着视觉坐标、点击区域和碰撞区域必须同步维护。

## 脚本职责

### `scripts/main.gd`

- 构建连续地面、酒店与百货大楼的楼板、石阶、外墙和电梯碰撞。
- 绘制固定背景、平整地面、酒店和百货大楼。
- 分片绘制百货白色贴纸货架以避开原图白底，并按唯一商品列规则绘制一、二层商品；一层右侧绘制缩小后的售货员柜台。
- 管理酒店正门、大堂门、10 间客房门及窗户状态。
- 管理电梯楼层、移动和出入口限制。
- 处理大堂到房间、房间到大堂的传送。
- 接收 UI 的购房信号并调用 `GameState.buy_room()`。

### `scripts/player.gd`

- 处理地面移动、跳跃和动画；保留的攀爬状态当前没有激活梯子。
- 对百货大楼实体石阶执行 22 像素自动踏步，使玩家只按横向移动也能上下台阶。
- 暴露 `show_external_horizontal_movement()`，让主场景直接移动电梯内玩家时仍复用普通行走帧、朝向与脚步声。
- 控制玩家精灵的待机、行走和攀爬帧。
- 播放移动脚步声。
- 限制世界左右边界。

### `scripts/game_state.gd`

作为 `GameState` 自动加载，是当前唯一权威游戏状态：

- 血量、饥饿、货币及生存计时器。
- `6 × 4` 背包内容、占格、移动和旋转。
- 房卡权限标签和购房限制。
- 面包与两阶段汉堡消耗、独立弹药计数及伤害处理。

它发出两个信号：

- `changed`：状态或背包内容改变，UI 据此重绘。
- `notice_requested(text)`：请求 UI 显示短提示。

### `scripts/game_ui.gd`

- 绘制 HUD、背包、通知和酒店前台界面。
- 处理背包选择、拖放、旋转和双击食用。
- 发出 `room_purchase_requested(room_number, price)`，不直接修改货币或权限。
- 根据玩家屏幕位置在顶部/底部切换 HUD。

### 当前未接入的模型

- `scripts/access_system.gd`
- `scripts/inventory_model.gd`

两者未被 `project.godot`、主场景或运行脚本引用，而且背包尺寸等定义与当前实现不同。除非先完成迁移设计，否则不要在新逻辑中同时写入这些类和 `GameState`。

## 关键数据流

### 购买房卡

```text
右键经理 → GameUI.open_trade()
单击房卡 → room_purchase_requested
Main 接收信号 → GameState.buy_room()
扣除 S币 + 添加 card 物品 + 写入 access_tag
GameState.changed / notice_requested → UI 重绘与提示
```

### 门禁与房间往返

```text
房卡物品.access_tag
        ↓
GameState.access_tags / can_open(tag)
        ↓
右键切换对应房门状态
        ↓
大堂门碰撞 → 按 owned_room_number() 传送至房间
房内对应门已打开且发生碰撞 → 返回大堂
```

## 坐标和渲染约定

- 基础视口：`1280 × 720`。
- 世界宽度：`3840`；地面 Y 坐标：`630`。
- 酒店楼层底部 Y 坐标：`630, 520, 410, 300, 190, 80, -30`。
- 百货大楼占地 X=`1100–1860`，七层楼板 Y=`410, 300, 190, 80, -30, -140, -250`，层高仍为 110。
- 百货石阶最高点 Y=`520`，与大楼最低楼板 Y=`410` 相隔 110 像素；中央敞开电梯由 Y=`520` 通到 `-250`。
- 城市远景按当前可视原点绘制，因此视觉上固定在屏幕；平地和建筑使用世界坐标。
- 相机限制为：左 `0`、右 `3840`、上 `-160`、下 `720`。

## 修改时的高风险耦合

修改以下内容时，应同时检查绘制、点击区域和碰撞：

- 酒店门的 `Rect2`、门纹理目标矩形和 `CollisionShape2D`。
- `FLOOR_LEVELS`、楼板、隔墙、房门和电梯停靠点。
- 背包格尺寸、`inventory_origin()`、物品纹理尺寸和真实 `cells`。
- 玩家动画帧数、源纹理排布与碰撞体位置。
