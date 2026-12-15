<p align="center"><img src="Assets/AppIcon.png" width="136" alt="Simpaste 猫咪图标"></p>
<h1 align="center">Simpaste</h1>
<p align="center">用关键词找回复制过的文字、图片和文件。截图里的字也能搜。</p>
<p align="center"><a href="https://github.com/Ryestudio1/Simpaste/releases/latest">下载 macOS 版</a> · <a href="docs/新手教程.md">中文新手教程</a> · <a href="https://github.com/Ryestudio1/Simpaste/issues">反馈问题</a></p>

**Apple Silicon · macOS 26+ · SwiftUI / AppKit / Vision**

## 三步找回上一条复制内容

1. 复制几段文字，回到要粘贴的位置。
2. 按 **⌘ ⇧ V**，输入关键词或用方向键选择记录。
3. 按 **回车**粘贴。未授予辅助功能权限时，再按 **⌘ V** 完成粘贴。

想从截图取字？按 **⌃ ⇧ ⌘ 4** 截取一块屏幕到剪贴板。等待离线识别完成，再搜图中的文字。回车粘贴原图，**⌥ 回车**只粘贴文字。

## 功能

| 功能 | 用法 |
| --- | --- |
| 搜索与预览 | 搜索文字、链接、颜色、文件路径和截图中的文字。搜索框为空时按空格放大预览。 |
| 本地 OCR | 用 Apple Vision 识别中英文，支持查看识别内容和只粘贴文字。 |
| 收藏 | 按 ⌘ D 收藏常用内容，退出后仍可使用。 |
| 灵动岛 | 小卡片从选区或鼠标附近飞向屏幕顶部，动画可关闭。 |
| 个性化 | 点击菜单栏的小猫进入设置，修改快捷键、外观、记录类型、条数和容量。 |

## 安装与隐私

在 [Releases](https://github.com/Ryestudio1/Simpaste/releases) 下载 DMG，将 Simpaste 拖入「应用程序」。社区版使用本地临时签名，未经 Apple 公证，macOS 首次打开时可能拦截。请先核对来源，详见 [安装与权限说明](docs/新手教程.md)。

应用在本机处理剪贴板，不需要注册。未收藏内容退出即清空，收藏以未额外加密的 JSON 保存在本机。复制敏感信息前请暂停记录。自动粘贴及选区定位需要额外的系统权限。

## 从源码构建

在 Apple Silicon Mac 上安装含 macOS 26 或更新 SDK 的完整 Xcode，首次打开完成组件安装。然后在终端运行以下命令。

```sh
git clone https://github.com/Ryestudio1/Simpaste.git
cd Simpaste
bash build.sh
open build/Simpaste.app
```

无第三方依赖，默认采用本地临时签名。更新前先退出已运行的版本，避免全局快捷键冲突。

## 许可

程序源码按 [MIT 许可证](LICENSE) 发布。猫咪图标及其他视觉素材的使用说明见 [Assets](Assets/NOTICE.md)。
