[简体中文](README.md) · **English**

![Simpaste shows a Chinese clipboard entry and its English translation side by side with recent clips](docs/images/simpaste-en.jpg)

# Simpaste

<p align="center">
  <a href="https://github.com/Ryestudio1/Simpaste/releases/latest"><img src="https://img.shields.io/github/v/release/Ryestudio1/Simpaste?style=plastic&amp;logo=github&amp;label=release&amp;color=087FB8" alt="Latest release"></a>
  <a href="https://github.com/Ryestudio1/Simpaste/releases"><img src="https://img.shields.io/github/downloads/Ryestudio1/Simpaste/total?style=plastic&amp;filter=*.dmg&amp;label=DMG%20downloads&amp;color=087FB8" alt="DMG downloads"></a>
  <a href="https://github.com/Ryestudio1/Simpaste/stargazers"><img src="https://img.shields.io/github/stars/Ryestudio1/Simpaste?style=plastic&amp;logo=github&amp;label=stars&amp;color=DA950C" alt="GitHub stars"></a>
</p>
<p align="center">
  <a href="docs/Getting-started.md"><img src="https://img.shields.io/badge/macOS-26%2B-1386BC?style=plastic&amp;logo=apple&amp;logoColor=white" alt="macOS 26+"></a>
  <a href="docs/Getting-started.md"><img src="https://img.shields.io/badge/Apple%20Silicon-arm64-1386BC?style=plastic" alt="Apple silicon arm64"></a>
  <a href="https://github.com/Ryestudio1/Simpaste/tree/main/Sources"><img src="https://img.shields.io/badge/Swift-SwiftUI%20%2B%20AppKit-E85D35?style=plastic&amp;logo=swift&amp;logoColor=white" alt="SwiftUI and AppKit"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MITNC--1.0-B45309?style=plastic" alt="MITNC-1.0 license"></a>
</p>

A clipboard manager for Apple silicon Macs. Find a line you copied earlier, search the words in a screenshot, or paste a translation without leaving the app you’re working in.

**[Download for macOS](https://github.com/Ryestudio1/Simpaste/releases/latest)** · [Getting started](docs/Getting-started.md) · [What’s new](CHANGELOG.en.md) · [Report an issue](https://github.com/Ryestudio1/Simpaste/issues)

Requires macOS 26 or later. Free to use. No account required. The interface supports **English, Simplified Chinese and Traditional Chinese**. To switch from the default, click the menu bar cat → 设置 → 通用 → 界面语言 → English. Your choice takes effect immediately and persists across launches.

**New in 0.7.1** · Choose holiday, seasonal, Lulu or custom artwork in Settings → Frame Skins. If an older version can’t check for updates, download this release manually.

## One shortcut, two ways to paste

Press **Shift–Command–V** to open your history. Type a keyword or use the arrow keys to select an item. Check the preview, then choose what to paste.

| Selected item | Return | Option–Return |
| --- | --- | --- |
| Chinese or English text | Original text | English or Simplified Chinese translation |
| Screenshot or image | Original image | Text recognized in the image |

If automatic paste is off or Accessibility access is unavailable, Simpaste puts your selection on the clipboard. Press **Command–V** in the destination app.

## Find a screenshot by what it says

Press **Control–Shift–Command–4** and select a region to copy it. Once Apple Vision finishes reading the image on your Mac, search for a word from the screenshot. Preview the recognized text to double-check numbers and URLs.

## Decide what stays on your Mac

Press **Command–D** to favorite a clip. Favorites survive restarts. Other clips stay in memory by default and disappear when you quit. You can [keep recent clips between sessions](docs/Getting-started.md#keep-or-clear-history) and set limits by count and size.

Saved clips have no additional app-level encryption. Pause recording before copying sensitive data. Simpaste processes clipboard content on your Mac. Downloading translation languages and checking GitHub for updates require internet access.

## Install or update

1. Download the **.dmg** file under **Assets** on the [latest release](https://github.com/Ryestudio1/Simpaste/releases/latest).
2. Open the disk image and drag Simpaste into Applications. If upgrading, quit the old version first. **Coming from 0.4.3?** Favorite anything you want to keep before quitting.
3. Launch Simpaste from Applications and look for the cat in your menu bar.

The community build is ad hoc signed and has not been notarized by Apple. See the [installation and permissions guide](docs/Getting-started.md#install-simpaste) if macOS blocks the first launch.

## Build from source

On an Apple silicon Mac, install Xcode with the macOS 26 SDK or later. Open Xcode once to finish installing its components.

```sh
git clone https://github.com/Ryestudio1/Simpaste.git
cd Simpaste
bash build.sh
open build/Simpaste.app
```

Run `bash package.sh` to build and verify a DMG. Simpaste uses SwiftUI, AppKit, Vision, and Translation with no third-party runtime dependencies.

## Enjoying Simpaste?

Give the project a star or tell us what would make your next paste easier. Use sample text in bug reports to keep your clipboard private.

<p align="center">
  <a href="https://github.com/Ryestudio1/Simpaste"><img src="https://img.shields.io/badge/GitHub-Star%20Simpaste-DB438C?style=for-the-badge&amp;logo=github" alt="Star Simpaste"></a>
  <a href="https://github.com/Ryestudio1/Simpaste/issues/new"><img src="https://img.shields.io/badge/Feedback-Open%20an%20issue-008B84?style=for-the-badge&amp;logo=github" alt="Open an issue"></a>
</p>

## License

Starting with 0.7.0, Simpaste is source-available under [MITNC-1.0 (MIT + NO CLAUDE)](LICENSE). Section 2 excludes Anthropic and other specified parties. Eligible licensees may use the software commercially and redistribute it subject to the license, including its notice and flow-down requirements. Earlier releases retain their original terms.
Icons, illustrations, and promotional artwork are covered separately in the [visual asset notice](Assets/NOTICE.md#visual-assets).
