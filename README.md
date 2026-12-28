# 武陵听雷 · 江山 多屏版

适用于 [NinebotDash](https://github.com/zyfzsi/NinebotDash) 1.7.2 及以上版本的横屏仪表主题。v1.5.0 支持九号 4.3、5、7 英寸，极核 AE3 5 英寸、极核 6.2 英寸和手机横屏。安装同一个包即可自动适配。

[ZIP 安装包](https://github.com/becomingtrue114514-sketch/ninebotdash-theme-wuling-river/releases/download/v1.5.0/wuling_flex.zip) · [NDTheme 安装包](https://github.com/becomingtrue114514-sketch/ninebotdash-theme-wuling-river/releases/download/v1.5.0/wuling_flex.ndtheme) · [多车配置工具](https://github.com/becomingtrue114514-sketch/ninebotdash-theme-wuling-river/releases/download/v1.5.0/Wuling-configurator.html) · [版本记录](https://github.com/becomingtrue114514-sketch/ninebotdash-theme-wuling-river/releases)

![武陵听雷 · 江山 多屏版默认界面](preview.png)

## 在 iPhone 上安装

1. 打开 NinebotDash，进入「主题」→「主题市场 / 导入」→「Git 导入」。
2. 粘贴下面的 v1.5.0 ZIP 直链，子目录留空。点「拉取并安装主题」。
3. 在主题库中选用「武陵听雷 · 江山 多屏版」。此方式无需打开 iOS 文件选择器。

```text
https://github.com/becomingtrue114514-sketch/ninebotdash-theme-wuling-river/releases/download/v1.5.0/wuling_flex.zip
```

也可粘贴仓库地址 `https://github.com/becomingtrue114514-sketch/ninebotdash-theme-wuling-river`，分支选 `main`，子目录留空。多屏版使用独立 ID `wuling_flex`，可以和 [v1.4.1 江山](https://github.com/becomingtrue114514-sketch/ninebotdash-theme-wuling-river/releases/tag/v1.4.1) 的 `wuling_river` 并存。已经安装旧版的用户需要手动选用多屏版。

## 为每辆车设置量程与容量

[下载多车配置工具](https://github.com/becomingtrue114514-sketch/ninebotdash-theme-wuling-river/releases/download/v1.5.0/Wuling-configurator.html)，保存 HTML 文件后用浏览器打开。工具内置全部主题素材，打开后可离线预览和导出。车辆配置保存在当前浏览器本地，建议保留导出的文件。

1. 点击「新增车辆」，输入车名，或直接调整当前车辆。选择仪表尺寸只影响预览，导出的包包含全部制式。
2. 调整量程、红区和电池容量。切换行驶、加速、回收、停车，或拖动读数滑块观察指针。
3. 点击「保存配置」，选择 ZIP 或 NDTheme，点击「导出主题包」。在 NinebotDash 里从文件导入，找到「江山 · 车名」。修改后需重新导出并导入，默认版直链只提供默认参数。

| 参数 | 默认值 | 可调范围 |
| --- | --- | --- |
| 速度表 | 120 km/h，100 起红区 | 上限 1–399 km/h，可改红区或跟随 App |
| 驱动功率 | 15 kW，12 起红区 | 上限 0.5–200 kW，可改红区 |
| 回收功率 | −2 kW | 下限 −100 至 0 kW，填 0 隐藏回收刻度 |
| 纵向 G 值 | −0.60 至 +0.60 G | 减速端 −5 至 −0.05 G，加速端 +0.05 至 +5 G |
| 电池额定容量 | 113 Ah | 0.1–999.9 Ah，可选「优先显示 Ah」 |

速度跟随 App 时，红区从满量程的 5/6 开始，配置工具按 120 km/h 模拟。App 的 25 km/h 档会限制收到的速度读数。手动量程只影响显示，超出量程时指针停在端点，数字仍显示收到的读数。

![多车配置工具，含读数预览、车辆管理和导出](https://github.com/becomingtrue114514-sketch/ninebotdash-theme-wuling-river/releases/download/v1.5.0/Wuling-configurator.png)

## 屏幕布局

九号三种仪表给原车顶部状态栏和右上角悬浮窗留出位置，罗盘和时间放在悬浮窗下方，底栏分为六格。极核和手机横屏按可用区域布局。下图斜纹仅用于标出原车占用区。

![五款仪表与手机横屏的模拟画面](https://github.com/becomingtrue114514-sketch/ninebotdash-theme-wuling-river/releases/download/v1.5.0/Wuling-screens.png)

## 默认仪表与动效

- **左弧车速**每 20 km/h 标一个数值，100–120 km/h 为红区。中央大字显示车速。
- **右弧功率**标出 −2、0、3、6、9、12、15 kW。−2 至 0 kW 的回收区为绿色，12 至 15 kW 为红色。中央实时功率以 W 显示。
- **纵向 G 值**单独显示在功率下方。整条光带以中心为零点，向右表示加速，向左表示减速，光条两端对应 ±0.6 G。缺少实时功率时仍保留 kW 刻度和 G 值，功率读数显示「—」。
- **中文罗盘**以顶部金色三角表示前进方向。东南西北随航向转动，文字保持正立。无定位时显示「待定位」。
- **全景山水**从两侧延伸至车速与功率后方。驱动时金色光点向外流动，回收时绿色光点向内汇聚。极核投屏适配 App 提供的有效画面，取消额外的顶部黑边。
- **信息条**优先显示导航提示，其次为胎压和胎温。平时显示峰值功率和累计净电耗，时间根据屏幕布局单独排列。
- **立绘**左侧为庄方宜，右侧为祀。三组服装随工况交叉渐变，短暂的功率波动不会触发反复切换。

| 工况 | 立绘 | 切换条件 |
| --- | --- | --- |
| 停车 | [长外套](assets/coats.png) | 车速低于 0.8 km/h 持续约 1.6 秒 |
| 巡航 | [水墨](assets/ink.png) | 恢复巡航后约 0.7 秒切回。导航中或车电不高于 15% 时优先使用 |
| 加速与回收 | [墨染与银灰宽袖](assets/jade.png) | 行驶中功率达到 3.2 kW 或降至 −160 W，持续约 0.25 秒。无功率时参考纵向加速度 |

## 数据和适配范围

**电耗（Wh）为估算值。** 从本次主题开始运行后，用相邻有效功率样本的平均值乘以间隔秒数，再除以 3600。驱动时累计，动能回收时扣减。导航或胎压占用信息条时仍继续计算。没有有效功率的区间及超过 2 秒的采样间隔会跳过，无法补算此前的电耗。重新加载主题或检测到行程重置时清零。

主题读取 NinebotDash 提供的实时数据，设备连接与数据源选择由 App 负责。原版接口下，此版本不显示母线电流、相线电流、单体压差或电池温度。无车辆电量数据时，仪表会将手机电量明确标为「手机电量」。

**估余容量（Ah）= 额定容量 × 车辆电量百分比。** 例如 62.5 Ah 电池在 78% 时约剩 48.8 Ah。默认优先显示车辆续航里程，缺少续航时显示估余容量。勾选「优先显示 Ah」可将估余容量放在首位。缺少车辆电量时不会使用手机电量推算容量。

截图使用模拟数据，已完成主题引擎离线渲染、配置工具导出与主题包校验。各车型实车投屏边界尚待验证。

## 开发与署名

主题清单为 [theme.json](theme.json)，Swift 入口为 `drawWulingRiverTheme`，30 张贴图位于 [assets](assets/)。[多车配置工具](tools/Wuling-configurator.html) 为独立 HTML 文件。使用时从上方下载链接获取。在 [NinebotDash](https://github.com/zyfzsi/NinebotDash) 源码目录中可用以下命令校验本仓库。

```sh
python3 Tools/theme_pkg.py validate /path/to/ninebotdash-theme-wuling-river
```

本项目为非官方同人主题。立绘、服装及动效参考见[设计素材与致谢](设计素材.md)。本版清单的许可字段为 `UNLICENSED`，未另授予开源许可。角色和参考作品的权利归各自权利人所有。
