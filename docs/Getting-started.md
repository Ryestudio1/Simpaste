[简体中文](新手教程.md) · **English** · [Simpaste home](https://github.com/Ryestudio1/Simpaste/blob/main/README.en.md)

# Getting started with Simpaste

Simpaste runs in the menu bar. To switch to English, click the menu bar cat → **设置 → 通用 → 界面语言 → English**. In English, the same controls are under **Settings → General → Language**. Switch at any time without restarting. This changes the interface only. The translation feature still converts English to Simplified Chinese and Chinese to English.

## Install Simpaste

1. Choose **Apple menu → About This Mac**. Check for an Apple silicon chip and macOS 26 or later.
2. On the [latest release](https://github.com/Ryestudio1/Simpaste/releases/latest), expand **Assets** and download the file ending in **.dmg**. The source archives are for building the app yourself.
3. Open the DMG, drag Simpaste into **Applications**, and eject the disk image.
4. Open Simpaste from Applications. Look for the cat in the menu bar. There’s no Dock icon.

The community build uses an ad hoc signature and has not been notarized by Apple. Check the download source and compare its SHA-256 checksum with the release notes. For version 0.7.1, if the DMG is in Downloads, run this in Terminal.

```sh
shasum -a 256 ~/Downloads/Simpaste-0.7.1-arm64.dmg
```

If macOS can’t verify the developer and you trust the download, review [Apple’s guidance](https://support.apple.com/en-us/102445) and look for **Open Anyway** in **System Settings → Privacy & Security**. Stop if the checksum differs or macOS reports damage or malware. You can also [build from source](https://github.com/Ryestudio1/Simpaste/blob/main/README.en.md#build-from-source).

## Try your first paste

1. In TextEdit, copy “first line” and then “second line” separately. If macOS asks for clipboard access, allow it and copy again. Simpaste only captures new copies while running.
2. Click where you want the text to go. Press **Shift–Command–V** or click the menu bar cat and choose **打开 Simpaste** (Open Simpaste).
3. Search for “first” and check the preview on the right.
4. Press **Return**. If the panel says **仅复制** (Copy only), press **Command–V** in TextEdit to finish.

### Enable automatic paste

Click the cat → **设置** (Settings) → **通用** (General). Turn on **按回车或双击时自动粘贴** (Automatically paste on Return or double-click). Check **隐私** (Privacy) for the current Accessibility permission status.

Accessibility access lets Simpaste control other apps. It’s used to send the paste shortcut and locate selected text for the copy animation. You can leave it off and paste manually with Command–V.

## Translate a clip

Copy English or Chinese text. Open history and select it. The original appears above the translation. Press **Return** for the original or **Option–Return** for the translation. You can also click **粘贴译文** (Paste translation).

In **设置 → 中英互译** (Chinese–English translation), use **下载语言包** (Download language pack) if prompted. Once installed, translation runs locally. Mixed-language text can be misidentified. Translations stay in memory and can be generated again when you reopen a saved clip.

## Copy text from a screenshot

Press **Control–Shift–Command–4**, then drag over an area to copy it directly to the clipboard. A screenshot saved only to the desktop won’t appear in history.

After recognition finishes, search for a word in the image. Choose **查看文字** (View text) to check the result. Press **Option–Return** to paste just the text or **Return** for the original image. Check numbers, URLs, and complex layouts carefully.

Recognition works with clipboard images and individual supported local image files. Turning off **自动识别图中文字** under **历史记录** clears recognized text from memory.

## Keyboard shortcuts

| Shortcut | Action |
| --- | --- |
| Shift–Command–V | Show or hide history |
| ↑ / ↓ | Move through results |
| Space | Expand or collapse the preview when the search field is empty |
| Return or double-click | Paste the selected item, or copy it in copy-only mode |
| Command–Return | Switch between plain text and original formatting for this paste |
| Option–Return | Use translated text or extract text from an image |
| Command–D | Add or remove a favorite |
| Command–Comma | Open settings from the panel |
| Esc | Collapse the preview or close the panel |

## Customize the panel

![Settings showing the shortcut, visible row count, appearance, and paste options](images/settings-en.jpg)

| Settings page | What you can change |
| --- | --- |
| 通用 · General | Choose **呼出快捷键** to record a new shortcut. Press Esc to cancel. Set **面板显示行数** to 6–16 rows. The default is 9, with fewer rows on smaller screens. |
| 灵动岛 · Copy animation | Preview the animation, adjust speed and display time, or turn it off. It starts near the pointer when the selection can’t be located. Reduce Motion disables the flight animation. |
| 历史记录 · History | Set retention limits, choose content types, and manage image recognition. |
| 隐私 · Privacy | Check Accessibility access and exclude apps from recording. |
| 中英互译 · Translation | Manage language packs or turn off automatic translation. |

## Keep or clear history

Press **Command–D** to favorite a clip. Click the star next to the search field to show favorites only. Favorites don’t count toward history limits. File clips store paths, so moving or deleting a file may break the reference.

Other clips disappear when you quit by default. To keep them, open **设置 → 历史记录** and turn on **退出后保留未收藏记录** (Keep non-favorites after quitting). This saves current and future clips.

- The defaults are 100 clips and 100 MB. Enter 1–4096 MB and press Return, or choose a preset. Lower limits can immediately remove older clips.
- A clip can be up to 40 MB. Plain text input is limited to 2 MB. The size estimate measures content, not total memory use.
- Turning retention off deletes the saved non-favorite copies but leaves the current list in memory until you quit.
- Choose **清空未收藏记录** (Clear non-favorites) from the cat menu to clear those clips from memory and disk.

## Privacy and storage

| Data | Location |
| --- | --- |
| Favorites | `~/Library/Application Support/Simpaste/Stars.json` |
| Optional recent history | `~/Library/Application Support/Simpaste/Recents/` |
| Recognized text and translations | Memory only |

Saved data can contain original images, text, and file paths. Simpaste adds no encryption to these files. Removing the app does not automatically remove them.

Simpaste skips some clipboard items marked confidential. It can’t recognize every password, and app exclusions rely on which app is active when a copy is detected. Choose **暂停记录** (Pause recording) before copying sensitive information. Keep personal clips and storage files out of public bug reports.

## Update Simpaste

Click **检查更新** (Check for updates) at the bottom of Settings to query GitHub Releases. No clipboard content is sent. Download the new DMG, quit Simpaste using **退出 Simpaste**, and replace the app in Applications.

**Upgrading from 0.4.3?** Favorite important clips before quitting. That version keeps other clips only in memory. On versions with optional history storage, enable it before quitting if you want to keep recent items. If automatic paste stops working after an update, check Accessibility access again.

## Frame skins and updates

Open Settings → Frame Skins. Choose Lunar New Year, Christmas, Lulu, a seasonal theme or a custom image. Auto switches for Lunar New Year’s Eve through the seventh day of the first lunar month and for December 20–26. Update checks fall back to the official GitHub release page if the API is rate-limited.
