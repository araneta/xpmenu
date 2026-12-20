# XP Start Menu for KDE Plasma 6

A StyleXP-inspired start menu: glossy "start" button, user header, pinned and
frequently used apps on the left, places on the right, Log Off / Turn Off in
the footer, and a cascading **All Programs** menu.

Requires Plasma 6 (Kubuntu 25.04 or newer).

## Install

```bash
chmod +x install.sh
./install.sh
```

Then right-click the panel → **Add or Manage Widgets** → drag **XP Start Menu**
onto the panel (put it at the far left) and remove the default Application
Launcher. To make the **Meta** key open it: right-click it → Configure →
Keyboard Shortcuts → set `Meta`.

Or install the `xpmenu.plasmoid` file: Add Widgets → **Get New** →
**Install Widget From Local File…**

Preview without installing: `plasmoidviewer -a ./package`

Uninstall: `kpackagetool6 -t Plasma/Applet -r org.petr.xpmenu`

## Using it

- **Left column:** pinned apps (right-click → Remove from This List), then
  your most used apps (right-click → Pin to Start Menu).
- **All Programs:** hover or click it to open the category menus; hover a
  category to open its submenu. Right-click any app → Pin to Start Menu.
- **Avatar:** click it to change your picture (opens Users settings).
- **Bottom bar:** Lock, Log Off, Restart and Shut Down. Log Off, Restart and
  Shut Down ask for confirmation first, then go through Plasma's session
  manager so your session is saved. Lock works immediately.
- **Esc** closes the confirmation box or submenus first, then the menu.

## Customizing

Right-click the button → **Configure XP Start Menu…**

- Accent and background colors, plus presets (Green, Luna Blue, Olive, Silver, Red)
- Start button text and icon
- Header logo: any PNG/SVG, such as your own green logo
- Number of frequent apps, submenu hover delay

The places on the right are defined in `package/contents/ui/MenuPopup.qml`
(`places` array). Each entry is `{ label, icon, cmd, bold }` or `{ sep: true }`;
`cmd` is a shell command. After editing, run `./install.sh` again.

## Files

| File | What it is |
|---|---|
| `main.qml` | Shared state: colors, app models, cascade logic, helpers |
| `StartButton.qml` | The panel button |
| `MenuPopup.qml` | The popup layout (header, columns, footer) |
| `CascadeDialog.qml` | One All Programs submenu (its own small window) |
| `MenuItem.qml` | A row (icon, label, hover gloss, right-click menu) |
| `Orb.qml`, `Gloss.qml` | Glass orb and gloss highlight artwork |
| `FooterButton.qml` | Bottom bar buttons with coloured icon tiles |
| `ConfirmDialog.qml` | The Log Off / Restart / Shut Down confirmation box |
| `FrequentModel.qml` | Most used apps (loaded separately, see below) |
| `ConfigGeneral.qml` | Settings page |

## For the full XP look

The menu popup sits inside Plasma's own popup frame, and the taskbar comes from
your Plasma Style. To match them, use a dark Plasma Style (System Settings →
Colors & Themes → Plasma Style, or Get New… and search "XP" or "green"), a
matching window decoration, and a green wallpaper.

## Notes

The app list, favorites and frequent apps use `org.kde.plasma.private.kicker`,
the same backend as Plasma's own Application Menu. It is a private API, so a
future Plasma release may rename something. If the frequent apps list stops
working, only `FrequentModel.qml` is affected; the rest keeps working. If
anything breaks, run `journalctl --user -f -t plasmashell` while opening the
menu to see the QML error.
