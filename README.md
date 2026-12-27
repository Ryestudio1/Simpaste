**简体中文** · [English](README.en.md)

# Simpaste

**不用离开当前应用，就能找回之前复制的内容、搜索截图里的字，或直接粘贴译文。**

Simpaste 是一款免费的 Mac 剪贴板管理器，适用于运行 macOS 26 或更高版本的 Apple 芯片 Mac。在需要粘贴的地方按 **⇧ ⌘ V**，就能直接查找和使用历史记录。

- **找回被覆盖的内容**　刚复制完地址，又复制了链接？输入街道名就能找回地址。文件名、路径和网址也能搜。
- **用关键词搜截图**　只记得活动海报上的一个词，也能找到那张图。发给朋友用原图，写进日历只取文字。
- **中英对照，按需粘贴**　原文和译文在同一个面板里，按 **回车** 用原文，按 **⌥ 回车** 用译文，省去切换翻译应用的步骤。
- **内容留在本机**　无需账号。截图识字在本机完成，下载语言包后也能离线翻译。哪些应用不记录、退出后留下什么，都由你决定。

<p align="center"><strong><a href="https://github.com/Ryestudio1/Simpaste/releases/latest">下载 macOS 安装包</a></strong>　·　<a href="docs/新手教程.md">新手教程</a>　·　<a href="CHANGELOG.md">更新日志</a>　·　<a href="https://github.com/Ryestudio1/Simpaste/issues">反馈问题</a></p>

<p align="center">
  <a href="https://github.com/Ryestudio1/Simpaste/releases/latest"><img src="https://img.shields.io/github/v/release/Ryestudio1/Simpaste?style=plastic&amp;logo=github&amp;label=release&amp;color=087FB8" alt="最新版本"></a>
  <a href="https://github.com/Ryestudio1/Simpaste/releases"><img src="https://img.shields.io/github/downloads/Ryestudio1/Simpaste/total?style=plastic&amp;filter=*.dmg&amp;label=DMG%20downloads&amp;color=087FB8" alt="DMG 累计下载量"></a>
  <a href="https://github.com/Ryestudio1/Simpaste/stargazers"><img src="https://img.shields.io/github/stars/Ryestudio1/Simpaste?style=plastic&amp;logo=github&amp;label=stars&amp;color=DA950C" alt="GitHub 星标数"></a>
</p>
<p align="center">
  <a href="docs/新手教程.md"><img src="https://img.shields.io/badge/macOS-26%2B-1386BC?style=plastic&amp;logo=apple&amp;logoColor=white" alt="macOS 26 及以上"></a>
  <a href="docs/新手教程.md"><img src="https://img.shields.io/badge/Apple%20Silicon-arm64-1386BC?style=plastic" alt="Apple 芯片 arm64"></a>
  <a href="https://github.com/Ryestudio1/Simpaste/tree/main/Sources"><img src="https://img.shields.io/badge/Swift-SwiftUI%20%2B%20AppKit-E85D35?style=plastic&amp;logo=swift&amp;logoColor=white" alt="SwiftUI 和 AppKit"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MITNC--1.0-B45309?style=plastic" alt="MITNC-1.0 许可证"></a>
</p>

![Simpaste · 复制过的，随时找回。搜索面板展示中英文对照和本地历史](docs/images/simpaste.jpg)

[快捷粘贴](#一条记录两种粘贴方式) · [截图取字](#只记得截图里的一句话) · [本地历史](#明天还要用的内容怎么留) · [个性设置](#让面板适合你的习惯) · [边框皮肤](#给剪贴板换个季节) · [安装与升级](#安装与升级)

## 一条记录，两种粘贴方式

复制一句「明天下午三点，我们在咖啡馆见。」打开面板搜 `咖啡馆`，右侧就会同时显示中文原文和英文译文。用方向键选中记录，再按需要选择粘贴方式。

| 你复制了 | 回车 | ⌥ 回车 |
| --- | --- | --- |
| 一句中文或英文 | 粘贴原文 | 粘贴另一种语言的译文 |
| 一张截图 | 粘贴图片 | 粘贴图片中的文字 |

没有开启自动粘贴时，选中的内容会写入系统剪贴板，再按 **⌘ V** 即可。首次翻译可能需要到「设置 → 中英互译」下载系统语言包。

### 只记得截图里的一句话？

用 **⌃ ⇧ ⌘ 4** 框选活动海报，直接复制到剪贴板。等本机 Vision 识别完成，搜索 `Workshop`，就能找到下图这张活动卡，看到时间和房间号。

![搜索 Workshop 找到写着 Design Workshop 的截图，右侧显示周六 14:30 和 Room 302](docs/images/ocr.jpg)

发给朋友时，按 **回车** 取原图。写进日历时，按 **⌥ 回车** 只取文字。数字和网址建议先点「查看文字」核对。

## 明天还要用的内容，怎么留？

按 **⌘ D** 收藏常用地址、模板或配色。收藏单独保存，不占历史额度。未收藏记录默认退出即清空。想跨重启保留，请打开「设置 → 历史记录 → 退出后保留未收藏记录」。

<details>
<summary>查看本地历史、容量上限和离线识字设置</summary>

![历史记录设置，展示保留开关、100 条和 100 MB 默认上限及本机 OCR](docs/images/history.jpg)

默认上限为 **100 条、100 MB**。降低上限可能立即移除旧记录。关闭保存会删除未收藏记录的磁盘副本，当前列表保留至退出。

</details>

## 让面板适合你的习惯

**界面语言 · 0.7.0**　打开「设置 → 通用 → 界面语言」，可在简体中文、繁體中文和 English 之间即时切换。重启后保留选择，原文和翻译方向不变。

**面板与粘贴 · 0.6.2**　面板默认显示 9 行，可选 6–16 行。还可以更换呼出快捷键，设置纯文本粘贴，或在「灵动岛」预览复制内容从选区飞向屏幕顶部的动画。提示会避开摄像头区域。

<details>
<summary>查看简体中文、繁體中文和 English 三套界面</summary>

| 简体中文 | 繁體中文 | English |
| --- | --- | --- |
| ![简体中文通用设置](docs/images/settings.jpg) | ![繁體中文一般設定](docs/images/settings-hant.jpg) | ![English General settings](docs/images/settings-en.jpg) |

</details>

## 给剪贴板换个季节

**0.7.1**　点击菜单栏小猫 → **设置 → 边框皮肤**。选「随季节」，让春樱、夏浪、秋枫和冬雪按月份轮换。也可以固定一款，让抱着橡果的水豚噜噜一直陪在搜索框旁。

![八种边框效果，依次为春樱、夏浪、秋枫、冬雪、春节、圣诞节、噜噜和自定义渐变图片](docs/images/gallery.jpg)

| 想要的效果 | 选择 |
| --- | --- |
| 除夕挂灯笼，圣诞点彩灯 | 「随季节」在除夕至正月初七显示春节皮肤，12 月 20–26 日显示圣诞皮肤。手动选定的皮肤不受影响。 |
| 用自己的照片做边框 | 把 PNG、JPEG 或 HEIC 拖进预览区，选「居中裁剪」，再调节边缘宽度和装饰强度。图片只保存在本机。 |
| 自己画一套皮肤 | 点「导出模板」，在 **1472 × 888 px** 的透明 PNG 四周作画，中心留空。导入后选「模板对齐」。 |
| 只保留原来的玻璃面板 | 选择「原版」，随时可以切回来。 |

<details>
<summary>查看皮肤选择器和模板导出入口</summary>

![边框皮肤设置，展示圣诞节预览、装饰强度、导入图片和导出模板](docs/images/frames.jpg)

</details>

## 安装与升级

**0.7.1 修复了检查更新时的限流问题。** 点击设置左下角「检查更新」。如果 GitHub API 限流或无法连接，应用会尝试从官方发布页读取最新版本号。旧版若仍提示检查失败，请先手动下载一次。

1. 前往 [最新发布页](https://github.com/Ryestudio1/Simpaste/releases/latest)，在 Assets 中下载以 **.dmg** 结尾的文件。
2. 打开磁盘映像，把 Simpaste 拖进「应用程序」。升级时先退出旧版，再选择「替换」。**从 0.4.3 升级请先收藏重要内容**，旧版的临时记录会在退出时清空。
3. 从「应用程序」启动。社区版使用临时签名，未经 Apple 公证。首次打开可能会有系统提示，详见[安装、权限与故障排查](docs/新手教程.md)。

## 隐私

剪贴板内容由本机处理，译文和 OCR 结果仅缓存在内存中。收藏和可选的历史文件没有额外加密。文件记录保存路径，原文件移动后可能无法粘贴。处理敏感信息时可暂停记录或排除指定应用。

自动粘贴和文字选区定位需要辅助功能权限。手动检查更新会访问 GitHub，下载语言包需要联网。详见[数据存放位置与清除方法](docs/新手教程.md#隐私和数据)。

## 从源码构建

在 Apple Silicon Mac 上安装含 macOS 26 或更新 SDK 的 Xcode，首次启动后完成组件安装。

```sh
git clone https://github.com/Ryestudio1/Simpaste.git
cd Simpaste
bash build.sh
open build/Simpaste.app
```

项目使用 SwiftUI、AppKit、Vision 和 Translation，无第三方运行依赖。执行 `bash package.sh` 可重新构建社区版、生成 DMG 并校验磁盘映像。

## 喜欢 Simpaste？

欢迎给项目点一颗星，或告诉我们你想改进的地方。反馈问题时请用示例文字，避免公开私人剪贴板内容。

<p align="center">
  <a href="https://github.com/Ryestudio1/Simpaste"><img src="https://img.shields.io/badge/GitHub-Star%20Simpaste-DB438C?style=for-the-badge&amp;logo=github" alt="给 Simpaste 加星"></a>
  <a href="https://github.com/Ryestudio1/Simpaste/issues/new"><img src="https://img.shields.io/badge/Feedback-Open%20an%20issue-008B84?style=for-the-badge&amp;logo=github" alt="反馈问题"></a>
</p>

## 许可

从 0.7.0 起，Simpaste 以 [MITNC-1.0（MIT + NO CLAUDE）](LICENSE) 公开源码。第 2 条排除 Anthropic 及其他指定主体。其他获授权者可按条款商用和分发，分发时须保留版权、许可声明及第 2 条限制。旧版本以随附的许可为准。

图标、插画和宣传图见[视觉素材说明](Assets/NOTICE.md)。
