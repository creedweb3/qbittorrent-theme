<div align="center">

# Rice Mono

**A pitch-black, sharp-cornered theme for qBittorrent on Windows.**
Black and white everywhere, color only where something is happening.

[![qBittorrent](https://img.shields.io/badge/qBittorrent-5.3-0b0b0b?style=flat-square&labelColor=000000&color=7FCB8A)](https://www.qbittorrent.org)
[![Windows](https://img.shields.io/badge/Windows-10%20%7C%2011-0b0b0b?style=flat-square&labelColor=000000&color=F1EEE8)](#install)
[![Icons](https://img.shields.io/badge/icons-Lucide-0b0b0b?style=flat-square&labelColor=000000&color=B5B5B5)](https://lucide.dev)
[![License](https://img.shields.io/badge/license-MIT-0b0b0b?style=flat-square&labelColor=000000&color=8E8E96)](LICENSE)

<br>

![Rice Mono main window](screenshots/main.webp)

</div>

---

## Install

Open **PowerShell** and paste:

```powershell
irm https://raw.githubusercontent.com/creedweb3/qbittorrent-theme/v1.1.0/install.ps1 | iex
```

That's it. The installer:

1. downloads the theme into `%APPDATA%\qBittorrent\themes\rice`
2. backs up your `qBittorrent.ini`, then switches the custom theme on
3. asks you to exit qBittorrent first if it's running (tray icon → **Exit**), because qBittorrent rewrites its settings when it closes
4. asks whether to also apply the [fast-download settings](#fast-download-settings-optional) (off unless you answer **y**)

Start qBittorrent and you're done.

> **Font:** the theme is built around **JetBrainsMono Nerd Font**. Without it, text falls back to Cascadia Mono.
> ```powershell
> winget install --id DEVCOM.JetBrainsMonoNerdFont -e
> ```

<details>
<summary><b>Prefer to read the script first?</b></summary>

```powershell
irm https://raw.githubusercontent.com/creedweb3/qbittorrent-theme/v1.1.0/install.ps1 -OutFile install.ps1
notepad install.ps1
powershell -ExecutionPolicy Bypass -File .\install.ps1
```
</details>

<details>
<summary><b>Manual install</b></summary>

1. Download this repo (**Code → Download ZIP**) and copy the `theme` folder to `%APPDATA%\qBittorrent\themes\rice`.
2. In qBittorrent open **Tools → Options → Behavior**, tick **Use custom UI theme** and pick `themes\rice\config.json`.
3. Restart qBittorrent.
</details>

---

## What it looks like

<table>
<tr>
<td width="50%"><img src="screenshots/options.png" alt="Options dialog"><br><sub><b>Options</b> · square cards, outlined checkboxes, solid white OK</sub></td>
<td width="50%"><img src="screenshots/add-torrent.png" alt="Add torrent dialog"><br><sub><b>Add torrent</b> · file tree with partial checks and colored priorities</sub></td>
</tr>
<tr>
<td colspan="2"><img src="screenshots/search-rss.webp" alt="Search and RSS tabs"><br><sub><b>Search and RSS</b> · results with green seeders, unread feeds in bold</sub></td>
</tr>
<tr>
<td colspan="2"><img src="screenshots/peers-trackers.webp" alt="Peers and Trackers tabs"><br><sub><b>Peers and Trackers</b> · active speeds in green, tracker status dots</sub></td>
</tr>
<tr>
<td colspan="2"><img src="screenshots/content-speed.webp" alt="Content and Speed tabs"><br><sub><b>Content and Speed</b> · file progress lines and the download graph</sub></td>
</tr>
</table>

## Highlights

| | |
|---|---|
| ⬛ **Pitch black** | `#000000` window, near-black cards with hairline borders, no rounded corners anywhere |
| 🟩 **Color means activity** | green while downloading, quiet gray when seeding or done, amber when waiting, red only for errors |
| ✏️ **88 recolored Lucide icons** | toolbar, sidebar filters, torrent states, Options pages and the bottom tabs, all crisp SVG at any size |
| 📊 **Clean pieces bars** | green pieces on a faint green track, no stray borders |
| 🧾 **Tidy info panel** | muted labels, bright values, columns that line up across Transfer and Information |
| 🐌 **Speed state at a glance** | red snail when speed limits are on, green gauge at full speed |
| 🔤 **Monospace UI** | JetBrainsMono Nerd Font throughout, right-aligned column titles with short dividers |

## Palette

| Role | Color |
|---|---|
| Window | ![#000000](https://placehold.co/14x14/000000/000000.png) `#000000` |
| Cards | ![#050506](https://placehold.co/14x14/050506/050506.png) `#050506` |
| Fields | ![#0C0C0E](https://placehold.co/14x14/0C0C0E/0C0C0E.png) `#0C0C0E` |
| Selected row | ![#1F1F23](https://placehold.co/14x14/1F1F23/1F1F23.png) `#1F1F23` |
| Borders | ![#45454B](https://placehold.co/14x14/45454B/45454B.png) `#45454B` |
| Text | ![#EDEDED](https://placehold.co/14x14/EDEDED/EDEDED.png) `#EDEDED` |
| Accent | ![#F1EEE8](https://placehold.co/14x14/F1EEE8/F1EEE8.png) `#F1EEE8` |
| Downloading | ![#7FCB8A](https://placehold.co/14x14/7FCB8A/7FCB8A.png) `#7FCB8A` |
| Waiting | ![#E5C04B](https://placehold.co/14x14/E5C04B/E5C04B.png) `#E5C04B` |
| Error | ![#E5534B](https://placehold.co/14x14/E5534B/E5534B.png) `#E5534B` |

## Fast-download settings (optional)

The installer offers these at the end. They are for getting downloads done as fast as possible
when you **don't seed**. Leave them off if you use private trackers, which expect you to keep seeding.

| Setting | Value | Why |
|---|---|---|
| Share ratio limit | **0**, then **Stop torrent** | a torrent stops the moment it finishes downloading |
| Download / upload speed | unlimited | uploading while you download makes peers send to you faster |
| Connections, upload slots | unlimited | |
| Torrent queue | off | every torrent runs at once |
| Extra trackers | [trackers_best](https://github.com/ngosang/trackerslist) list, added to every torrent | magnets full of dead trackers still find peers; qBittorrent downloads the list itself, so it stays current |
| New connections per second | 100 (default 30) | reaches full speed sooner |
| Announce to all trackers and tiers | on | more peers |
| UPnP / NAT-PMP | on | qBittorrent opens its port on your router, so peers can connect to you |

Change any of them later in **Tools → Options** (the ratio limit is under **BitTorrent → Seeding Limits**).
Your previous settings are in the `qBittorrent.ini.backup-<date>` file next to `qBittorrent.ini`.

## Tips

- **Columns cramped?** Double-click a column's right edge to fit it, or right-click any title → **Resize columns**.
- **Customize:** colors live in `theme/config.json`, everything else in `theme/stylesheet.qss`. Edit, then restart qBittorrent.

## Uninstall

**Tools → Options → Behavior**, untick **Use custom UI theme**, restart qBittorrent. Delete `%APPDATA%\qBittorrent\themes\rice` if you want the files gone. Your previous settings are in `qBittorrent.ini.backup-<date>` next to `qBittorrent.ini`.

## Limits

A qBittorrent theme is a Qt stylesheet, so a few things are out of reach:

- **The Windows title bar** (logo, title, – ▢ ✕). Windows draws it and follows its own dark mode.
- Animations, blur or transparency.
- Portable or `--profile` installs: the installer only knows the default `%APPDATA%\qBittorrent` location. Use the manual install instead.
- Where widgets sit.

Everything else is fair game.

## Credits

- Icons: [Lucide](https://lucide.dev) v0.460.0, ISC License, recolored for this theme
- Layout ideas: [Noorjahan](https://github.com/chiefhamim/noorjahan-qbittorrent)
- Font: [JetBrains Mono](https://www.jetbrains.com/lp/mono/) via [Nerd Fonts](https://www.nerdfonts.com)

## License

[MIT](LICENSE) for the theme. Lucide icons keep their [ISC license](theme/CREDITS.txt).
