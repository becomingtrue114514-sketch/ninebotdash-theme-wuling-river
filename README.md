# 武陵听雷 · 江山

[NinebotDash](https://github.com/zyfzsi/NinebotDash) 的独立热加载主题，适配极核 ZEEHO 6.2 英寸横屏。基于 NinebotDash 1.7.2 开发，主题 ID 为 `wuling_river`。

![武陵听雷 · 江山，车速、功率、纵向 G 值、净电耗和中文罗盘](preview.png)

[全景仪表动态预览 · 12 秒](https://github.com/becomingtrue114514-sketch/ninebotdash-theme-wuling-river/releases/download/v1.4.1/Wuling-river-panorama.mp4) · [ZIP 下载](https://github.com/becomingtrue114514-sketch/ninebotdash-theme-wuling-river/releases/download/v1.4.1/wuling_river.zip) · [NDTheme 下载](https://github.com/becomingtrue114514-sketch/ninebotdash-theme-wuling-river/releases/download/v1.4.1/wuling_river.ndtheme) · [版本记录](https://github.com/becomingtrue114514-sketch/ninebotdash-theme-wuling-river/releases)

演示视频隐藏了立绘，便于观察全幅山水和仪表动态。安装包包含上图中的立绘及另外两套服装。

## 在 iPhone 上安装或更新

1. 打开 NinebotDash 的「主题」→「主题市场 / 导入」→「Git 导入」。
2. 粘贴下面的仓库地址，分支使用 `main`，子目录留空。
3. 点「拉取并安装主题」，完成后在主题库中选用「武陵听雷 · 江山」。

```text
https://github.com/becomingtrue114514-sketch/ninebotdash-theme-wuling-river
```

也可以在同一输入框粘贴下面的 ZIP 直链，安装指定的 **v1.4.1**。这种方式无需打开 iOS 文件选择器。

```text
https://github.com/becomingtrue114514-sketch/ninebotdash-theme-wuling-river/releases/download/v1.4.1/wuling_river.zip
```

**从旧版更新**　江山沿用 [v1.3.0 流光](https://github.com/becomingtrue114514-sketch/ninebotdash-theme-wuling-river/releases/tag/v1.3.0) 的主题 ID。若装过使用 `wuling_panorama` 的审阅版，正式版和审阅版会分别显示，请选用 `wuling_river`。

## 仪表与动效

- **左弧车速**每 20 km/h 标一个数值，100–120 km/h 为红区。中央大字显示车速。
- **右弧功率**标出 −2、0、3、6、9、12、15 kW。−2 至 0 kW 的回收区为绿色，12 至 15 kW 为红色。中央实时功率以 W 显示。
- **纵向 G 值**单独显示在功率下方。整条光带以中心为零点，向右表示加速，向左表示减速，光条两端对应 ±0.6 G。缺少实时功率时仍保留 kW 刻度和 G 值，功率读数显示「—」。
- **中文罗盘**以顶部金色三角表示前进方向。东南西北随航向转动，文字保持正立。无定位时显示「待定位」。
- **全景山水**从两侧延伸至车速与功率后方。驱动时金色光点向外流动，回收时绿色光点向内汇聚。极核投屏适配 App 提供的有效画面，取消额外的顶部黑边。
- **信息条**优先显示导航提示，其次为胎压和胎温。平时显示峰值功率、累计净电耗和时间。
- **立绘**左侧为庄方宜，右侧为祀。三组服装随工况交叉渐变，短暂的功率波动不会触发反复切换。

| 工况 | 立绘 | 切换条件 |
| --- | --- | --- |
| 停车 | [长外套](assets/coats.png) | 车速低于 0.8 km/h 持续约 1.6 秒 |
| 巡航 | [水墨](assets/ink.png) | 恢复巡航后约 0.7 秒切回。导航中或车电不高于 15% 时优先使用 |
| 加速与回收 | [墨染与银灰宽袖](assets/jade.png) | 行驶中功率达到 3.2 kW 或降至 −160 W，持续约 0.25 秒。无功率时参考纵向加速度 |

## 数据和适配范围

**电耗（Wh）为估算值。** 从本次主题开始运行后，用相邻有效功率样本的平均值乘以间隔秒数，再除以 3600。驱动时累计，动能回收时扣减。导航或胎压占用信息条时仍继续计算。没有有效功率的区间及超过 2 秒的采样间隔会跳过，无法补算此前的电耗。重新加载主题或检测到行程重置时清零。

主题读取 NinebotDash 提供的实时数据，设备连接与数据源选择由 App 负责。原版接口下，此版本不显示母线电流、相线电流、单体压差或电池温度。无车辆电量数据时，仪表会将手机电量明确标为「手机电量」。

**容量估算按 113 Ah 计算。** 仅在有车辆电量百分比且缺少续航里程时显示「估余容量」。其他容量的车辆可修改 [WulingRiverTheme.swift](WulingRiverTheme.swift) 中的 `113.0*f`。模拟画面的读数仅供预览，已完成离线渲染和主题包校验，尚未验证实际车辆的投屏边界。

## 开发与署名

主题清单为 [theme.json](theme.json)，Swift 入口为 `drawWulingRiverTheme`，30 张贴图位于 [assets](assets/)。在 [NinebotDash](https://github.com/zyfzsi/NinebotDash) 源码目录中可用以下命令校验本仓库。

```sh
python3 Tools/theme_pkg.py validate /path/to/ninebotdash-theme-wuling-river
```

本项目为非官方同人主题。立绘、服装及动效参考见[设计素材与致谢](设计素材.md)。本版清单的许可字段为 `UNLICENSED`，未另授予开源许可。角色和参考作品的权利归各自权利人所有。
