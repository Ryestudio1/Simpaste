**简体中文** · [English](README.en.md)

![Simpaste · 复制过的，随时找回。搜索面板展示中英文对照和本地历史](docs/images/simpaste.jpg)

<h1 align="center">Simpaste</h1>
<p align="center">一只住在 Mac 菜单栏里的小猫，帮你找回文字、截图和文件。</p>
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

**界面语言**　点击菜单栏小猫 → 设置 → 通用 → 界面语言，即可切换 English、简体中文或繁體中文。选择立即生效，重启后保留。

**0.7.1 新增**　设置 → 边框皮肤，选择春节、圣诞节、四季、噜噜或自定义图片。旧版检查更新失败时，请从发布页手动下载一次。

## 按一次 ⇧ ⌘ V，找回刚才复制的内容

打开面板，输入关键词或用方向键选中记录。**回车**取回原内容，**⌥ 回车**取回译文或图片里的文字。

| 你复制了 | 回车 | ⌥ 回车 |
| --- | --- | --- |
| 一句中文或英文 | 粘贴原文 | 粘贴另一种语言的译文 |
| 一张截图 | 粘贴图片 | 粘贴图片中的文字 |

没有开启自动粘贴时，选中的内容会写入系统剪贴板，再按 **⌘ V** 即可。首次翻译可能需要到「设置 → 中英互译」下载系统语言包。

### 截图也能按文字搜索

按 **⌃ ⇧ ⌘ 4** 框选屏幕区域。等本机 Vision 识别完成，就能用截图中的关键词找回它。数字和网址建议先点「查看文字」核对。

### 把常用的留下

用 **⌘ D** 收藏地址、模板或配色。未收藏记录默认退出即清空。想跨重启保留，就打开「设置 → 历史记录 → 退出后保留未收藏记录」。条数和容量都能调整，收藏单独保存。

### 调成顺手的样子

点击菜单栏小猫进入设置。呼出快捷键、面板行数、深浅外观、吸入动画和排除的应用都能修改。

<details>
<summary>查看设置界面</summary>

![通用设置与分类侧栏](docs/images/settings.jpg)

</details>

## 安装与升级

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
