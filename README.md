# 星梦 StarDream Theme

> 让梦想像星星一样闪亮。

星梦科技（StarDreamTech）为 [Antigravity](https://antigravity.google) 设计的明暗主题。选择一次 `星梦 StarDream`，就能跟随系统切换同一座山谷的昼夜风景。

- **深空星夜**。青紫极光掠过观星台，星光在暖白圆月旁明灭，月面隐约可见月海。深紫侧栏搭配靛蓝消息卡片，冰蓝标出链接，琥珀色标出行内代码。
- **星笺晨纸**。薄云和飞鸟掠过晨光中的雪峰。雾蓝侧栏衬托暖白纸面，杏色消息卡片搭配陶红按钮。

## 对话与首页

对话页把日月和观星台放在两侧。阅读栏有独立的渐变底色，打开侧面板时跟随正文移动。首页展示山谷全景，湖面的倒影随水波起伏。夜空中的极光缓慢流动，流星依次划过，观星台的窗灯忽明忽暗。金色和冰蓝色的亮星轮流闪烁，首页约每秒一颗，对话页约每一两秒一颗。远处的小星星一半常亮，一半缓慢明灭。晨光里，云层以不同的速度飘移，两群飞鸟交替振翅和滑翔。对话页放慢了节奏，动态集中在两侧。

![深空星夜里轮流亮起的星芒和缓慢闪烁的星点](previews/starlight.gif)

[观看星芽互动与明暗切换演示（16 秒）](previews/stardream-xingya.mp4) · [观看明暗主题动态预览（20 秒）](previews/stardream-motion.mp4)

互动演示使用模拟界面和星芽的实际动画代码。星芽和右上角开关仅支持 macOS。启动星芽并允许辅助功能后，即可在对话页切换明暗。

[星芽夜景图](previews/xingya-night.png) · [星芽晨景图](previews/xingya-day.png)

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

把下面这段话复制给 Antigravity 或能操作本机的 Agent 即可开始安装。

```text
请按 https://github.com/StarDreamTech/stardream-antigravity-theme 的 README 帮我安装或更新 Antigravity 的星梦主题，保留已有修改，并引导我点击 Apply。如果是 Mac，请帮我编译并启动星芽，指导我开启辅助功能权限，再验证右上角的明暗切换。
```

也可以手动将仓库克隆到 Antigravity 全局插件目录。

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

## 星伴「星芽」· macOS

![星芽在输入框上方休息、开心跳跃和被拎起来的样子](previews/xingya.png)

星芽会沿着 Antigravity 输入框上沿散步。鼠标靠近时它会停下来看你，单击会眯眼跳起并冒出爱心。按住可以把它拎起来，松手后会落回输入框上沿。右键可暂停或继续散步、重置位置或退出星芽。

添加图片或输入多行文字时，星芽会蹦到升高的输入框上沿。移除图片或收起多行文字时，它会顺势落下，轻轻弹一下再站稳。下面的动图用模拟输入框演示，星芽的动作由浮窗代码绘制。

![添加图片时星芽蹦上去，移除图片时星芽落下并轻轻回弹](previews/xingya-landing.gif)

星芽开启「跟随输入框」后，对话页右上角会出现明暗开关。点太阳切到浅色，点月亮切到深色。标题栏空间不足时，右键点击星芽也能切换。按钮调用 Antigravity 的外观设置，设置窗口可能会短暂出现并自动关闭。侧栏收起时使用 Antigravity 默认的 ⌘, 快捷键打开设置。切换只影响 Antigravity。要恢复跟随系统，请在 Settings → Appearance 中选择 System。

主题壁纸以图片加载，无法直接接收鼠标事件。星芽由可选的 macOS 浮窗提供，单独运行，切到其他应用时隐藏。它适用于 Antigravity 的明暗主题，切换预设不会关闭星芽。

1. 安装 Xcode 命令行工具后，在 Finder 中双击 [Start.command](companion/Start.command)，或在仓库根目录执行 `./companion/Start.command`。首次运行会在本地编译。再次运行同一份不会多开。
2. 切到 Antigravity 的对话页，右键点击星芽。菜单显示「跟随输入框」时，星芽会通过辅助功能获取输入框的位置和尺寸。显示「按窗口估算位置」时，星芽按空输入框估算落点，无法自动感知附件和换行。选择「开启辅助功能以跟随输入框…」，按 macOS 的提示授权。也可以在「系统设置 → 隐私与安全性 → 辅助功能」添加本地构建的 `companion/.build/StarDreamXingya.app`。如需从已授权的终端直接运行，先退出已有的星芽，再执行 `./companion/Start.command --foreground`，终端会显示定位方式。
3. 按住 Option 拖动能校准落脚高度，右键选择「重置位置」可恢复默认值。退出星芽后可随时双击启动。星芽不设置开机启动，不读取输入文字，不发送网络请求。系统启用「减少动态效果」时，星芽直接跟随输入框，保留点击表情和手动拖放。

角色轮廓与嫩芽参考 [Starclip 星芽](https://github.com/StarDreamTech/starclip/blob/main/docs/starpet-design.md) 重绘，见 [MIT 授权](companion/LICENSE-Starclip)。

## 主题文件

`themes/` 保存配色、语法高亮和各层壁纸的透明度。`assets/` 里的 `home`、`chat` 和 `column` 分别对应首页全景、对话风景和阅读栏底色。`previews/` 中的预览图仅用于说明。

## License

[MIT](./LICENSE) © 2026 [StarDreamTech](https://github.com/StarDreamTech)
