# Noir Material

Android's Material You for KDE Plasma 6, in soft noir greys with one mist blue accent. Solid rounded shapes, no pure black, no blur, gentle animations.

![Desktop](docs/desktop.png)

| Apps | Lock screen |
|---|---|
| ![Dolphin and kitty](docs/apps.png) | ![Lock screen](docs/lock.png) |

The round window buttons are an [optional extra step](#round-window-buttons-optional).

## Install

```bash
git clone https://github.com/parxtaa/noir-material.git
cd noir-material
./install.sh
```

Run it as your normal user from inside Plasma. It asks before each part, backs up your settings first, and can be run again safely.

```bash
./install.sh -y --city Paris --wallpaper ~/Pictures/wall.png   # no questions
./install.sh --help                                            # all options
```

`-y` says yes to everything, including replacing your panels, adding the Terra repo and theming the login screen. Add `--no-login`, `--no-layout` and so on to leave parts out.

### Round window buttons (optional)

```
bash windows/install.sh          # turn on
bash windows/install.sh remove   # back to Darkly's own buttons
```

This is a small modified copy of Darkly's window decoration. The first run builds it in a container, so it needs `podman` and `git` and downloads a few hundred MB. It asks for your password to copy one file into `/usr/lib64/qt6/plugins`. Fedora only. If a KDE update makes it stop loading, run `bash windows/build.sh` and then install again.

## What you get

| Part | What changes |
|---|---|
| Desktop | Colors, font, rounded windows, Android-style icons, wallpaper, open/close/minimize animations |
| Layout | Slim top bar with the active app, a music player and a clock, round dock with dots for open apps, five cards: clock, weather, battery, system, music |
| Lock screen | Large two-line clock |
| Login screen | Same colors, font and wallpaper (Plasma Login Manager only) |
| Apps, if installed | kitty, VS Code, Firefox, Brave, VLC, Telegram for desktop and Android |

Close Firefox, Brave and VLC first, or they are skipped. Telegram themes are applied by hand: send `apps/telegram/Noir.tdesktop-theme` (desktop) or `Noir.attheme` (Android) to your Saved Messages and open it there.

## Needs

- **Fedora with KDE Plasma 6:** packages are installed for you. Darkly comes from the third-party [Terra](https://terra.fyralabs.com) repo, and the script asks before adding it.
- **Other distros (not tested):** install these yourself first: [Darkly](https://github.com/Bali10050/Darkly), Breeze icons, JetBrains Mono, qdbus for Qt 6, python3, curl, tar, rsync, fontconfig.
- **Internet**, for the icon set and the weather.

## Undo

```bash
./uninstall.sh              # or: noir-undo
sudo noir-login-undo        # login screen, if you themed it
```

This brings back the settings you had before the first install. Packages stay installed.

## Good to know

- The cards and panels are made for one 1080p screen. Smaller screens get smaller cards. Extra monitors get only the wallpaper.
- The weather card gets its data from [Open-Meteo](https://open-meteo.com), using the city's coordinates. Right-click it to change the city.

## Credits and licenses

Scripts, widgets, colors and the VS Code theme are under the [MIT License](LICENSE). Other parts keep their own (texts in [`licenses/`](licenses) and next to the fonts):

- [Google Sans Flex](https://fonts.google.com/specimen/Google+Sans+Flex) (rounded cut): SIL Open Font License, in `assets/fonts`
- [Material Symbols](https://github.com/google/material-design-icons): Apache License 2.0, in `assets/symbols`
- [YAMIS](https://bitbucket.org/dirn-typo/yet-another-monochrome-icon-set) icons by dirn: GPL-3.0, downloaded and restyled during install
- `effects/` are tuned copies of KWin's scale and squash effects by Vlad Zahorodnii: see the license lines in each file
- `apps/telegram/base-night.attheme` comes from Telegram for Android: GPL-2.0, and `Noir.attheme` is made from it
- [Darkly](https://github.com/Bali10050/Darkly): installed as a package; its Plasma theme is recolored on your computer. `windows/` holds a patch for its window decoration (GPL-2.0-or-later)
