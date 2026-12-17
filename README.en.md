[简体中文](README.md) · **English**

![Simpaste shows a Chinese clipboard entry and its English translation side by side with recent clips](docs/images/simpaste-en.jpg)

# Simpaste

A clipboard manager for Apple silicon Macs. Find a line you copied earlier, search the words in a screenshot, or paste a translation without leaving the app you’re working in.

**[Download for macOS](https://github.com/Ryestudio1/Simpaste/releases/latest)** · [Getting started](docs/Getting-started.md) · [What’s new](CHANGELOG.en.md) · [Report an issue](https://github.com/Ryestudio1/Simpaste/issues)

Requires macOS 26 or later. Free and open source. No account required. **The app interface is in Simplified Chinese.** The [English guide](docs/Getting-started.md) includes the onscreen labels so you can find each setting.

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

## License

The [MIT license](LICENSE) covers the source code. Icons, illustrations, and promotional artwork are covered separately in the [visual asset notice](Assets/NOTICE.md#visual-assets).
