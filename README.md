# 星梦 StarDream Theme

> 让梦想像星星一样闪亮。

**星梦科技（StarDreamTech）** 官方 [Antigravity](https://antigravity.google) 主题插件，提供深色「深空星夜」与浅色「星笺晨纸」双模式配色、全套代码高亮与原生动态星辰 SVG 壁纸。

## 特色

- **双模式同预设**：深色 / 浅色共用 `星梦 StarDream` 预设名称，跟随系统或手动一键切换。
- **星梦品牌配色**：
  - **深色（深空星夜）**：深靛蓝夜空底色 `#0c101b` + 暖米白文字 `#ece7dc` + 琥珀星金主色 `#e0a94c`。
  - **浅色（星笺晨纸）**：温润暖白纸感 `#f8f4eb` + 深曜蓝文字 `#1c2233` + 锻金主色 `#9c6512`。
- **对比度校验**：正文与主按钮满足 WCAG AA `>= 4.5:1`，强调色、链接、状态色与代码注释满足 `>= 3:1`。
- **轻量动态 SVG 壁纸**：首页与对话区均配备纯 CSS `@keyframes` 星辰轨道壁纸（无脚本、无外链，遵循 `prefers-reduced-motion: reduce`）；对话区采用低透明度边缘构图，不干扰正文阅读。

## 配色速览

| Token | 深色（Dark） | 浅色（Light） |
| --- | --- | --- |
| `background` | `#0c101b` | `#f8f4eb` |
| `sidebar` | `#090d16` | `#f1ebde` |
| `card` | `#141b2d` | `#fffdf8` |
| `foreground` | `#ece7dc` | `#1c2233` |
| `primary` | `#e0a94c` | `#9c6512` |
| `primaryForeground` | `#0c101b` | `#fffdf8` |
| `codeForeground` | `#f2c97d` | `#8c5210` |
| `link` | `#7cb7ff` | `#1f5bb8` |
| `success` | `#56d39a` | `#16794f` |
| `warning` | `#f0b85c` | `#9e5d09` |
| `error` | `#f27474` | `#c4333b` |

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
3. 打开 **New chat** / 首页或任意对话窗口即可看到动态星辰壁纸效果。
4. 随时可在 **Settings > Appearance > Preset** 切换回 `Default`。

## 目录结构

```text
stardream-theme/
├── plugin.json
├── themes/
│   ├── stardream-dark.json
│   └── stardream-light.json
├── assets/
│   ├── logo.svg
│   ├── stardream-home-dark.svg
│   ├── stardream-chat-dark.svg
│   ├── stardream-home-light.svg
│   └── stardream-chat-light.svg
├── LICENSE
└── README.md
```

## License

[MIT](./LICENSE) © 2026 [StarDreamTech](https://github.com/StarDreamTech)
