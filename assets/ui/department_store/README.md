# 百货大楼售货页面框架

## 当前素材（v2 右下角售货台）

- `purchase-page-shell-v2.png`：1040 × 600 完整空白底板，含长方形外框、半透明黑底、底部缩小售货台、旁边空对白框。没有商品、商品文字、页面标题或关闭按钮。可直接作为游戏背景层使用。
- `purchase-panel-frame-v1.png`：1040 × 600 独立木质外框，内外均透明；可用 NinePatchRect 组合黑色背景。
- `product-card-frame-v1.png`：976 × 256 通用空商品框。左侧正方形图标区域，右侧名称与简介区域，内外透明，无固定图标或文字。
- `layout-v2.json`：各区域坐标、字体大小及数据字段。
- `PROMPTS.md`：内置 ImageGen 的完整提示词；原图以 `-source.png` 保留。

画风遵循 `docs/ART_STYLE_HANDOFF.md`。主边框与商品框由内置 ImageGen 生成；售货台复用已确认的 `assets/department_store/department-store-sales-counter-stick-v1.png`，等比缩小显示。售货员手臂间的白底沿用游戏现有分层绘制方法处理，不改动原图。完整底板由 Godot 直接导出。

v1 底板及预览保留为历史版本；当前使用 v2。主边框和商品框继续复用 v1 素材。

## 布局

主框为 1040 × 600，在 1280 × 720 窗口居中显示。

本版将“2/5”落实为底部售货展示区的高度：底部区域高 240，上部商品区高 360。售货台位于底部右下角宽 416 的区域，黄白色对白框位于其左侧；对白框仅有一个朝右、指向售货处的三角凸起。PNG 底板中的对白仍保持空白；运行时文字由页面动态显示。

其余页面底色为黑色、alpha 0.72，实际透明叠加在世界画面之上。边框 PNG 的中央完全透明，不以不透明黑色冒充半透明效果。

商品使用两个纵列的可滚动列表。每个商品只重复同一张空框，新增商品不需要重新画图框。

## 可直接复用的 Godot 场景

- `scenes/department_store_page.tscn`：独立页面预览，默认显示四个空商品框。
- `scenes/department_store_product_card.tscn`：单个空商品框预制场景。
- `scripts/department_store_page.gd`：居中缩放、目录数据、滚动列表与关闭入口。
- `scripts/department_store_product_card.gd`：正方形图标位、动态名称、动态简介。
- `scripts/department_store_panel_art.gd`：半透明黑底、售货台与空对白框。

运行：

```bash
godot --path . res://scenes/department_store_page.tscn
```

正式作为游戏覆盖层使用时，将 `preview_mode` 设为 false，以免加入城市预览背景和四个空示例框。然后调用 `set_catalogue(products)`，每件商品提供 `id`、`name`、`description`、`icon`（Texture2D 或 null）即可。

名称字号 22，简介字号 14。较长名称使用省略号；简介自动换行，最多两行。图标按原比例居中缩放，不拉伸，空数据时保持空框。

对白文本位于 `PurchasePanel/DialogueContent/SalespersonDialogue`。打开页面调用 `open_page()`，显示“欢迎光临”；真实购买成功后调用 `notify_purchase_succeeded(item_name)`，例如面包显示“谢谢你购买了我们的面包商品”。商品名来自购买数据，不显示 XXX 占位符。关闭按钮及 Esc 调用 `close_page()`，先显示“谢谢惠顾”0.9 秒，再隐藏页面并发出 `close_requested`。重新打开会取消旧的延迟关闭。

现有 `scripts/department_store_shop.gd` 已接入该对白节点：打开店铺时问候，`GameState.buy_item()` 返回成功后使用商品数据中的名称感谢，失败则保留失败提示。告别期间不再受理购买，页面关闭完成后商店才释放打开状态。页面不自行判断购买成功，也不重复扣款或发货。

## 售货员对白预览与验证

- `purchase-page-welcome-v3-preview.png`：欢迎光临。
- `purchase-page-thanks-v3-preview.png`：使用真实商品名的购买感谢。
- `purchase-page-farewell-v3-preview.png`：谢谢惠顾。
- `purchase-page-sample-v3-preview.png`：带商品数据和欢迎语。

下列 v2 预览继续作为空白框架的历史展示保留：

- `purchase-page-empty-v2-preview.png`：默认空框实机截图。
- `purchase-page-sample-v2-preview.png`：用现有匕首、面包、子弹、汉堡演示数据填入；这些名称、简介和图标都不是框子图片的一部分。

```bash
godot --path . --script res://tests/capture_department_store_page.gd
godot --headless --path . --script res://tests/test_department_store_dialogue.gd
```

已验证底部高 2/5、对白全空、图标容器为正方形、名称字号大于简介、同一空框填入不同商品，以及 100 件商品的滚动显示。所有预览均由 Godot 1280 × 720 直接截图；底板也保留真实 alpha。对白检查覆盖真实购买名称、购买失败、不重复创建对白文字、告别可见后关闭，以及重开时取消过期关闭。
