[简体中文](README.md) · **English**

# Simpaste

**Find an earlier clip, search inside a screenshot, or paste a translation without leaving the app you’re working in.**

Simpaste is a free clipboard manager for Apple silicon Macs running macOS 26 or later. Press **Shift–Command–V** where you want to paste.

- **Find what you copied earlier.** Already copied a link over an address? Type part of the street name to bring the address back. You can also search file names and paths.
- **Search screenshots by their contents.** Type a word from an event flyer, then paste the image into a chat or just the text into your calendar.
- **Choose the original or the translation.** Preview English and Chinese side by side. Press **Return** for the original or **Option–Return** for the translation.
- **Keep your clipboard on your Mac.** No account required. Text recognition runs on your Mac. Translation works offline after you download the language packs. Choose what survives a restart and which apps to exclude.

**[Download for macOS](https://github.com/Ryestudio1/Simpaste/releases/latest)** · [Getting started](docs/Getting-started.md) · [What’s new](CHANGELOG.en.md) · [Report an issue](https://github.com/Ryestudio1/Simpaste/issues)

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

![Simpaste shows a Chinese clipboard entry and its English translation side by side with recent clips](docs/images/simpaste-en.jpg)

[Quick paste](#one-shortcut-two-ways-to-paste) · [Screenshot search](#find-a-screenshot-by-a-single-word) · [Local history](#keep-what-youll-need-tomorrow) · [Preferences](#make-the-panel-yours) · [Frame skins](#a-frame-for-every-season) · [Install](#install-or-update)

## One shortcut, two ways to paste

Copy a sentence like “明天下午三点，我们在咖啡馆见。” Open Simpaste and search for `咖啡馆`. The preview shows the Chinese sentence and its English translation together.

| Selected item | Return | Option–Return |
| --- | --- | --- |
| Chinese or English text | Original text | English or Simplified Chinese translation |
| Screenshot or image | Original image | Text recognized in the image |

If automatic paste is off or Accessibility access is unavailable, Simpaste puts your selection on the clipboard. Press **Command–V** in the destination app.

### Find a screenshot by a single word

Press **Control–Shift–Command–4** and drag over an event flyer to copy it. Once Apple Vision reads the image on your Mac, search for `Workshop` to find the time and room number.

![Searching for Workshop finds a Design Workshop card that says Saturday, 14:30, Room 302](docs/images/ocr-en.jpg)

Press **Return** to share the original image or **Option–Return** to put the text into a calendar entry. Choose **Show Text** to check numbers and URLs first.

## Keep what you’ll need tomorrow

Press **Command–D** to favorite a clip. Favorites survive restarts and don’t count toward history limits. Other clips disappear when you quit by default. Turn on **Settings → History → Keep non-favorites after quitting** to keep them between sessions.

<details>
<summary>See local storage limits and offline text recognition</summary>

![History settings showing local storage, the default limits of 100 clips and 100 MB, and offline OCR](docs/images/history-en.jpg)

The default limits are **100 clips and 100 MB**. Lowering them can remove older clips immediately. Turning storage off deletes saved non-favorites from disk but keeps them in memory until you quit.

</details>

Saved clips have no additional app-level encryption. Pause recording before copying sensitive data. Simpaste processes clipboard content on your Mac. Downloading translation languages and checking GitHub for updates require internet access.

## Make the panel yours

**Interface languages · 0.7.0** · Switch between English, Simplified Chinese and Traditional Chinese without restarting. From the default interface, click the menu bar cat → **设置 → 通用 → 界面语言 → English**. Simpaste remembers the choice without changing your clips or translation direction.

**Panel and paste options · 0.6.2** · Choose 6–16 visible rows (9 by default), change the shortcut or paste as plain text. Under **Dynamic Island**, preview the animation that carries a clip from the selection to the top of your display. Notifications leave room for the camera cutout.

<details>
<summary>Compare the three interface languages</summary>

| English | 简体中文 | 繁體中文 |
| --- | --- | --- |
| ![General settings in English](docs/images/settings-en.jpg) | ![General settings in Simplified Chinese](docs/images/settings.jpg) | ![General settings in Traditional Chinese](docs/images/settings-hant.jpg) |

</details>

## A frame for every season

**New in 0.7.1** · Click the menu bar cat and open **Settings → Frame Skins**. Choose **Auto** to follow the seasons, or pick a favorite to keep year-round. Lulu the capybara brings an acorn to the search bar.

![Spring blossoms, summer waves, autumn leaves, winter snow, Lunar New Year, Christmas, Lulu and a custom gradient frame](docs/images/gallery-en.jpg)

| To get this look | What to choose |
| --- | --- |
| Lanterns and Christmas lights | Auto shows lanterns from Lunar New Year’s Eve through the seventh day of the lunar year and Christmas lights on December 20–26. Manual choices stay in place. |
| A border made from your photo | Drop a PNG, JPEG or HEIC image onto the preview. Choose **Fill and crop**, then adjust edge width and opacity. Images stay on your Mac. |
| Your own illustration | Export a **1472 × 888 px** PNG template. Draw around the edges, leave the center transparent, then import it and choose **Fit template**. |
| The original glass panel | Choose **Plain** to hide the decorations. |

<details>
<summary>See the skin picker and template controls</summary>

![Frame Skins showing the Christmas preview, opacity slider, image import and template export](docs/images/frames-en.jpg)

</details>

## Install or update

**More reliable update checks in 0.7.1** · Click **Check for Updates** in Settings. If the GitHub API is unavailable or rate-limited, Simpaste checks the official release page. If an older version can’t check for updates, download the latest DMG manually once.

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
