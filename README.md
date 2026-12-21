# 星梦 StarDream Theme

> 让梦想像星星一样闪亮。

星梦科技（StarDreamTech）为 [Antigravity](https://antigravity.google) 设计的明暗主题。选择一次 `星梦 StarDream`，就能跟随系统切换同一座山谷的昼夜风景。

- **深空星夜**。青紫极光掠过观星台，星座在弦月旁闪烁。深紫侧栏搭配靛蓝消息卡片，冰蓝标出链接，琥珀色标出行内代码。
- **星笺晨纸**。薄云和飞鸟掠过晨光中的雪峰。雾蓝侧栏衬托暖白纸面，杏色消息卡片搭配陶红按钮。

## 对话与首页

对话页把日月和观星台放在两侧。阅读栏有独立的渐变底色，打开侧面板时跟随正文移动。首页展示山谷全景，湖面的倒影随水波起伏。夜空中的极光缓慢流动，流星依次划过，观星台的窗灯忽明忽暗。晨光里，云层以不同的速度飘移，两群飞鸟交替振翅和滑翔。对话页放慢了节奏，动态集中在两侧。

[观看 20 秒明暗主题动态预览](previews/stardream-motion.mp4)

四张壁纸都使用 SVG 内嵌 CSS，无需脚本或外部素材。支持 `prefers-reduced-motion` 的宿主将「减少动态效果」传给 SVG 时，壁纸会保持静止。

下图用插件的 SVG 和配色模拟界面，左侧为深色，右侧为浅色。实际布局随窗口大小和客户端版本而变化。

![深浅两种模式下的对话、代码和输入框](previews/chat.png)

![深浅两种模式下的首页山谷全景](previews/home.png)

## 配色速览

正文在基础背景、普通和强对比度卡片上的最低对比度为 11.89∶1，主按钮文字最低为 5.77∶1。两套配色各提供 18 类代码高亮。

| Token | 深色（Dark） | 浅色（Light） |
| --- | --- | --- |
| `background` | `#10152e` | `#fffaf1` |
| `sidebar` | `#15112b` | `#e7edfc` |
| `card` | `#242e53` | `#fff0df` |
| `foreground` | `#f2f2ff` | `#212844` |
| `primary` | `#ffca78` | `#a34a19` |
| `primaryForeground` | `#231930` | `#fffcf4` |
| `codeForeground` | `#ffce8a` | `#98430e` |
| `link` | `#7de4ff` | `#006380` |
| `success` | `#67e6b2` | `#00684e` |
| `warning` | `#ffb46b` | `#934805` |
| `error` | `#ff91a6` | `#b32249` |

## 安装

将仓库克隆到 Antigravity 全局插件目录：

```bash
git clone https://github.com/StarDreamTech/stardream-antigravity-theme.git ~/.gemini/config/plugins/stardream-theme
```

Windows PowerShell：

```powershell
git clone https://github.com/StarDreamTech/stardream-antigravity-theme.git "$env:USERPROFILE\.gemini\config\plugins\stardream-theme"
```

## 启用

1. 打开 Antigravity 的 **Customizations / Plugins** 页面，找到 **星梦 StarDream Theme** 并确保已启用。
2. 在 **Themes** 卡片上点击 **Apply**（或前往 **Settings > Appearance > Preset** 选择 `星梦 StarDream`）。
3. 打开 **New chat** / 首页或任意对话窗口即可看到山谷的昼夜景色。
4. 随时可在 **Settings > Appearance > Preset** 切换回 `Default`。

## 主题文件

`themes/` 保存配色、语法高亮和各层壁纸的透明度。`assets/` 里的 `home`、`chat` 和 `column` 分别对应首页全景、对话风景和阅读栏底色。`previews/` 中的预览图仅用于说明。

## License

[MIT](./LICENSE) © 2026 [StarDreamTech](https://github.com/StarDreamTech)
