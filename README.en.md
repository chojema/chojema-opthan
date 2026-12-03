<p align="center"><img src="Resources/icon.png" width="128" alt="Chojema OptHan"></p>

# Chojema OptHan

[한국어](README.md)

A menu bar app that turns the right Option key on a Mac into a Korean/English switch key.

| Input | Action |
|---|---|
| Press and release right Option | Switch Korean/English |
| Right Option + H | Convert to Hanja |

The left Option key keeps working as usual. Use the left Option key to type special characters.

## Requirements

- macOS 13 or later (Apple silicon, Intel)
- An English input source (such as ABC) and a Korean input source (such as 2-Set Korean)

## Installation

1. Download `ChojemaOptHan-<version>.zip` from [Releases](../../releases/latest), unzip it, and move `Chojema OptHan.app` to the Applications folder.
2. Open the app. If macOS warns about an unidentified developer, click "Open Anyway" in System Settings > Privacy & Security.
3. In System Settings > Privacy & Security, turn on Chojema OptHan under the item below. If it is not listed, click (+) and add the app from the Applications folder. It starts working immediately.
   - macOS 27 or later: System & App Protection Override
   - Earlier versions: Accessibility
4. Optionally, turn on "Launch at Login" from the ⌥ icon in the menu bar.

## Updating

If the app stops working after an update, remove Chojema OptHan from the permission list in step 3 of Installation (−), then add it and turn it on again.

## Notes

- Switching uses the "Select the previous input source" shortcut in System Settings > Keyboard > Keyboard Shortcuts > Input Sources. If that shortcut is off, the app switches between the Korean and English input sources directly.
- Hanja conversion works while the Korean input source is active.
- Right Option combined with keys other than H works as a normal Option combination.
- The app does not work in secure input fields such as password fields.

## Uninstallation

Choose "Quit Chojema OptHan" from the menu and move the app to the Trash.

## Building from source

```sh
./build.sh
```

## License

[MIT](LICENSE)
