# Reverse Scroll

Minimal macOS menubar app that reverses the scroll direction of a mouse wheel only. The trackpad keeps its natural scrolling.

No accounts, no cloud, no ads, no analytics, no network. Free and open source.

## How it works

- A `CGEventTap` sees each scroll event
- Trackpad and Magic Mouse scrolls are continuous and carry a gesture phase; those pass through untouched
- Classic wheel events (not continuous, or with no phase) get their vertical delta inverted
- Horizontal reverse is optional
- Windows-style wheel steps (on by default): every notch scrolls at least 3 lines, so a slow notch no longer moves just a pixel. Fast spins keep macOS acceleration

## Privacy

- Only scroll events are read; keys and clicks are not
- Nothing is stored except a few small settings in `UserDefaults`
- Needs macOS Accessibility, used only to change scroll direction

## Requirements

macOS 14+ and Swift 6 (Xcode or Command Line Tools).

## Install

```sh
./scripts/build.sh --install
open "/Applications/Reverse Scroll.app"
```

Or download the `.zip` from [Releases](https://github.com/bilalgoksui/ReverseScroll/releases), unzip, move the app to `/Applications`, then right-click → Open (unsigned ad-hoc build).

On first launch allow it in **System Settings → Privacy & Security → Accessibility**. The tap starts by itself once allowed. After a rebuild, remove the old entry and allow it again (ad-hoc signature changes).

Login-at-startup works after the app is in `/Applications`. Turn it on from the menubar menu.

## Usage

Menubar mouse icon:

- Reverse scrolling (mouse) on/off
- Reverse horizontal too
- Windows-style wheel steps
- Launch at Login
- Quit

The menu follows the macOS language (Turkish or English).

## Build a zip

```sh
./scripts/build.sh --package
```

Output: `dist/ReverseScroll-macos.zip`

## License

MIT
