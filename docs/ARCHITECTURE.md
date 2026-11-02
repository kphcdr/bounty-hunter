# 架构与数据流

## 运行时组成

项目由城市与野区两个探索场景、独立 UI 页面和共享状态组成。入口为 `scenes/main.tscn`；场景地形仍主要通过代码绘制和创建碰撞：

```text
Main (Node2D, main.gd)
├── Music (AudioStreamPlayer)
├── Player (CharacterBody2D, player.gd)
│   ├── Sprite2D
│   ├── CollisionShape2D
│   └── Camera2D
├── Interface (CanvasLayer)
│   └── GameUI (Control, game_ui.gd)
└── DepartmentStoreShop (运行时创建，商店控制与页面)

Wilderness (Node2D, wilderness.gd)
├── Player / Camera2D
├── Interface / GameUI
├── WildernessCombat (CanvasLayer, wilderness_combat.gd)
│   └── BattlePage / TurnBanner (运行时创建)
├── 怪物与掉落 (运行时创建)
└── BountyLootPickup (运行时创建)

GameState (autoload, game_state.gd)
DeathFlow (autoload, death_flow.gd)
```

世界地形、酒店、百货大楼、国际赏金大楼和交互物不是独立场景，而是在 `main.gd` 中动态创建碰撞并通过 `_draw()` 绘制。这让原型迭代较快，但也意味着视觉坐标、点击区域和碰撞区域必须同步维护。

## 脚本职责

### `scripts/main.gd`

- 构建连续地面、酒店与百货大楼的楼板、石阶、外墙和电梯碰撞。
- 绘制固定背景、平整地面、酒店和百货大楼。
- 分片绘制百货白色贴纸货架以避开原图白底，并按唯一商品列规则绘制一、二层商品；一层右侧绘制缩小后的售货员柜台。
- 管理酒店正门、大堂门、10 间客房门及窗户状态。
- 管理三栋建筑的电梯楼层、移动和出入口限制。赏金电梯停靠时使用 `move_and_collide()` 横移，升降时限制在轿厢内。
- 处理大堂到房间、房间到大堂的传送。
- 接收 UI 的购房信号并调用 `GameState.buy_room()`。
- 绘制赏金公示栏、处理掉落兑换，并承接城市与野区的传送。

### `scripts/player.gd`

- 处理地面移动、跳跃、单向斜坡下落、藤蔓攀爬与双击方向键跳离。
- 对百货大楼实体石阶执行 22 像素自动踏步，使玩家只按横向移动也能上下台阶。
- 暴露 `show_external_horizontal_movement()`，让主场景控制乘梯横移时仍复用普通行走帧、朝向与脚步声。
- 控制玩家精灵的待机、行走和攀爬帧。
- 播放移动脚步声。
- 限制世界左右边界。

### `scripts/game_state.gd`

作为 `GameState` 自动加载，是当前唯一权威游戏状态：

- 血量、饥饿、货币及生存计时器。
- `6 × 4` 背包内容、占格、移动和旋转。
- 房卡权限标签和购房限制。
- 面包与两阶段汉堡消耗、独立弹药计数及伤害处理。
- 商店目录、购买事务、怪物掉落拾取与赏金兑换。
- 720 秒昼夜循环、夜间刷怪计时、初始怪物、怪物位置和伤后血量。
- 传送锁与冷却、死亡状态和酒店重生。以上状态跨探索场景保留，但没有写入磁盘存档。

它发出以下信号：

- `changed`：状态或背包内容改变，UI 据此重绘。
- `notice_requested(text)`：请求 UI 显示短提示。
- `purchase_succeeded(item_name)`：播放购买成功音效。
- `wilderness_monster_spawned(record)`：通知当前野区场景实例化新怪物。
- `death_requested(cause)`：由 `DeathFlow` 接管死亡演出。

### `scripts/game_ui.gd`

- 绘制 HUD、背包、通知和酒店前台界面。
- 处理背包选择、拖放、旋转和双击食用。
- 发出 `room_purchase_requested(room_number, price)`，不直接修改货币或权限。
- 根据玩家屏幕位置在顶部/底部切换 HUD。

### 野区、战斗、商店与死亡

| 脚本 | 职责 |
| --- | --- |
| `wilderness.gd` | 野区地形、单向平台和斜坡、藤蔓、石屋、传送及共享怪物/掉落的场景实例 |
| `yanren.gd` / `slime.gd` | 怪物游荡、追逐、地形移动及动画；史莱姆复用赝人移动逻辑并替换外观 |
| `combat_weapon_rules.gd` | 武器命中、伤害、连射序列和弹药成本 |
| `combat_session.gd` | 回合行动方、每把武器次数、目标校验、血量结算及胜负 |
| `wilderness_combat.gd` | 遭遇分组、暂停探索、回合落币提示、攻击演出、真实状态写回、掉落与死亡交接 |
| `battle_page.gd` / `battle_roster_panel.gd` / `battle_status_row.gd` | 战斗画面、站位、可滚动队列和血条显示，不重复修改真实生命值 |
| `battle_turn_banner.gd` | 显示真实回合编号与当前行动方；结束后控制器才开放攻击 |
| `department_store_shop.gd` | 把商店页面购买按钮连接到 `GameState.buy_item()` |
| `death_flow.gd` / `death_page.gd` | 暂停、倒地与死亡页面、按钮锁定、返回酒店并保留物品 |
| `bounty_loot_pickup.gd` | 检测掉落拾取距离，入包成功后移除世界图标 |

战斗、地震施法和死亡演出中的节点按需要使用暂停期间仍可运行的处理模式；关闭战斗或死亡页面时必须正确交还暂停状态。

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
- 国际赏金大楼占地 X=`2260–3580`，楼层地板 Y=`630, 410, -30, -250`，顶部 Y=`-1570`；最右侧 X=`3580–3680` 为外置电梯。
- 赏金电梯底层左墙为 `Rect2(3546, 410, 34, 220)`，独立绘制不透明底色和石砖，并以同一范围创建碰撞。右侧整面墙和轿厢右竖框已删除，不能重新封住通行方向；楼上仍可向左进入大厅。
- 城市传送门位于第二层 Rect=`(2400, -30, 431, 440)`，上下边分别与天花板和地板重合。
- 百货石阶最高点 Y=`520`，与大楼最低楼板 Y=`410` 相隔 110 像素；中央敞开电梯由 Y=`520` 通到 `-250`。
- 城市远景按当前可视原点绘制，因此视觉上固定在屏幕；平地和建筑使用世界坐标。
- 城市相机限制为：左 `0`、右 `3840`、上 `-1600`、下 `720`；赏金大楼第四层自动缩小并向上取景。野区相机上界为 `0`，地面为 Y=`598`。

## 修改时的高风险耦合

修改以下内容时，应同时检查绘制、点击区域和碰撞：

- 酒店门的 `Rect2`、门纹理目标矩形和 `CollisionShape2D`。
- `FLOOR_LEVELS`、楼板、隔墙、房门和电梯停靠点。
- 背包格尺寸、`inventory_origin()`、物品纹理尺寸和真实 `cells`。
- 玩家动画帧数、源纹理排布与碰撞体位置。
