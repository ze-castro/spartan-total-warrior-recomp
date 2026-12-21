<h1 align="center">
  <img src="assets/logo.png" alt="Spartan: Total Warrior Recomp: play Spartan Total Warrior natively on Mac" width="640">
</h1>

<p align="center">
  <b>Play <i>Spartan: Total Warrior</i> on your Mac.</b><br>
  The original Xbox game, running <b>natively on Apple Silicon</b>, in 16:9 and up to 4K.<br>
  Not an emulator: the game's own code is recompiled for your Mac.
</p>

<p align="center">
  <a href="https://github.com/ze-castro/spartan-total-warrior-recomp/releases/latest"><img alt="Download for macOS" src="https://img.shields.io/badge/%E2%AC%87%20Download%20for%20macOS-c9a227?style=for-the-badge&logoColor=white"></a>
</p>

<p align="center">
  <a href="https://github.com/ze-castro/spartan-total-warrior-recomp/releases/latest"><img alt="Release" src="https://img.shields.io/github/v/release/ze-castro/spartan-total-warrior-recomp?style=flat-square&color=c9a227"></a>
  <a href="https://github.com/ze-castro/spartan-total-warrior-recomp/releases"><img alt="Downloads" src="https://img.shields.io/github/downloads/ze-castro/spartan-total-warrior-recomp/total?style=flat-square&color=c9a227"></a>
  <a href="https://github.com/ze-castro/spartan-total-warrior-recomp/stargazers"><img alt="Stars" src="https://img.shields.io/github/stars/ze-castro/spartan-total-warrior-recomp?style=flat-square&color=c9a227"></a>
  <img alt="macOS 13+ on Apple Silicon" src="https://img.shields.io/badge/macOS%2013%2B-Apple%20Silicon-1f6feb?style=flat-square&logo=apple&logoColor=white">
  <img alt="Graphics: Metal" src="https://img.shields.io/badge/graphics-Metal-8a8a8a?style=flat-square">
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-2ea44f?style=flat-square"></a>
  <a href="https://playported.com/ports/3578-spartan-total-warrior/"><img alt="Listed on PlayPorted" src="https://playported.com/badge.svg" height="20"></a>
</p>

<p align="center">
  <a href="#-install">Install</a> ·
  <a href="#-features">Features</a> ·
  <a href="#-controls">Controls</a> ·
  <a href="#-progress">Progress</a> ·
  <a href="#-build-from-source">Build</a> ·
  <a href="#-documentation">Docs and FAQ</a>
</p>

---

> [!IMPORTANT]
> **You need your own copy of the game.** This repository and its downloads contain no game code, no assets, and nothing generated from them.
> You supply a disc image of the Xbox **PAL / Europe** release that you own, and the app translates it on your Mac. Not affiliated with or
> endorsed by SEGA, Creative Assembly, Microsoft or anyone else. _Spartan: Total Warrior_ is a trademark of its owners.

## ⚔️ What is this?

**Spartan: Total Warrior** (Creative Assembly, 2005) is a hack-and-slash for the original Xbox. It never came to the Mac. This project is a **native
macOS port** made by _static recompilation_: the game's x86 machine code is translated to C once, compiled for Apple Silicon, and run against a small
re-implementation of the console underneath (kernel, the NV2A GPU drawn with Metal, audio, controllers and files). No console emulation sits between
the game and your CPU, which is why it can render far above the Xbox's 480 lines. How it works: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## ✨ Features

| Feature              | What you get                                                                                                              |
| -------------------- | ------------------------------------------------------------------------------------------------------------------------- |
| **Native speed**     | the game's code runs as native ARM64; about 55–60 fps in menus, cutscenes and the first areas on an M-series Mac          |
| **Resolution**       | Original (480 lines), 720p, 1080p, 1440p or 2160p, with 8x anisotropic filtering; change it live with `F1` / `F2`         |
| **Widescreen**       | a real 16:9 view built by the game itself, with the HUD kept in proportion (or the original 4:3)                          |
| **Image quality**    | FXAA or 2x / 4x MSAA, contrast-adaptive sharpening, smoother bloom                                                        |
| **Controls**         | keyboard and mouse with **every action rebindable**, plus controller support (not yet tested on real hardware)            |
| **Launcher**         | pick your disc, resolution, aspect ratio, mouse sensitivity, Metal performance HUD and full screen before the game starts |
| **Playable**         | intro movies, cutscenes, audio, saving and loading, the first chapter and one arena (see Progress)                        |
| **Downloadable app** | a normal `.app`: open it, point it at your disc, and it prepares the game for your Mac on the first run                   |

<table>
  <tr>
    <td align="center"><img src="docs/images/launcher-display.png" width="380" alt="Launcher: display"><br><sub>Display, resolution and aspect ratio</sub></td>
    <td align="center"><img src="docs/images/launcher-controls.png" width="380" alt="Launcher: controls"><br><sub>Every keyboard and mouse action is rebindable</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/images/launcher-controller.png" width="380" alt="Launcher: controller"><br><sub>Controller mapping, dead zones and rumble</sub></td>
    <td align="center"><img src="docs/images/launcher-quality.png" width="380" alt="Launcher: quality"><br><sub>Anti-aliasing, sharpening and bloom</sub></td>
  </tr>
</table>

## 📦 Install

**What you need:** macOS 13 or later on Apple Silicon, the Xcode command line tools (`xcode-select --install`), and your own PAL disc image
(`.iso`) of the game. About 12 GB of free disk space.

1. Download the latest `.dmg` (or `.zip`) from the [**Releases**](https://github.com/ze-castro/spartan-total-warrior-recomp/releases/latest) page and drag the app to _Applications_.
2. The app is not signed by an Apple developer account. The first time, **right-click the app and choose Open**, then **Open** again. (Or run
   `xattr -dr com.apple.quarantine "/Applications/Spartan Total Warrior.app"`.)
3. Open it and choose your disc image. The first run prepares the game for your Mac, which takes about 5 minutes, once.
4. Press **Play**.

Your disc image stays where it is. The game files and your saves live in `~/Library/Application Support/Spartan Total Warrior Recomp/`.

**Supported game version.** Exactly one release works; the launcher checks the disc and tells you if it is a different one.

| Game              | _Spartan: Total Warrior_, original Xbox, **PAL / Europe** release (SEGA, 2005)                        |
| ----------------- | ----------------------------------------------------------------------------------------------------- |
| Title ID          | `0x53450084`                                                                                          |
| Region            | PAL / Europe (certificate region flag `0x4`)                                                          |
| Executable        | `default.xbe`, 3,096,576 bytes, certificate version 3, built 29 August 2005, Xbox SDK build 5849      |
| SHA-256           | `0c3b02a328a035babeb23a4df64e0cb9e26d93424fed31eb24c89deb61d7f8e0`                                    |

Not sure yours matches? See [docs/FAQ.md](docs/FAQ.md#which-version-of-the-game-do-i-need).

## 🎮 Controls

All keyboard and mouse controls can be changed in the launcher's **Controls** tab. Defaults:

| Action   | Default         | Action       | Default                                          |
| -------- | --------------- | ------------ | ------------------------------------------------ |
| Move     | `W` `A` `S` `D` | Attack 1     | left click                                       |
| Walk     | hold `Shift`    | Attack 2     | `Shift` + left click                             |
| Jump     | `Space`         | Shield       | right click                                      |
| Interact | `E`             | Rage moves   | `Cmd` + left click, `Cmd` + `Shift` + left click |
| Camera   | mouse           | Zoom         | scroll wheel                                     |
| Accept   | `Enter`         | Pause / back | `Esc`                                            |

**In game:** `F1` / `F2` lower / raise the resolution · `F3` Metal HUD · `F10` full screen · `Cmd+Q` quit.
On a Mac the `F` keys act as media keys unless you hold `fn`.

> [!TIP]
> If `Enter` does nothing on a menu or in a cutscene, press **`Esc`** (or `Shift+Enter`). Controllers and the full list: [docs/CONTROLS.md](docs/CONTROLS.md).

## 🛠️ Build from source

```sh
git clone https://github.com/ze-castro/spartan-total-warrior-recomp.git && cd spartan-total-warrior-recomp
scripts/prepare.sh "/path/to/Spartan - Total Warrior (Europe).iso"   # once: extract, analyse and translate the game
make && ./build/stw                                                   # compile, then open the launcher
```

The downloadable app is built with `scripts/make_app.sh`. Details and troubleshooting: [docs/BUILDING.md](docs/BUILDING.md).

## 🧭 Progress

<p align="center"><img src="assets/progress.svg" alt="Verified so far: 32% (9 of 28 checks passed)" width="760"></p>

Chapter 1, one arena, the menus, saves, audio, graphics and input are verified; the rest is **untested, not known to be broken**. How the 28 checks are
counted: [docs/STATUS.md](docs/STATUS.md). Still missing:

| What                   | State                                                                                       |
| ---------------------- | ------------------------------------------------------------------------------------------- |
| Chapters 2 to 14       | not played yet, boss fights included                                                        |
| Five of the six arenas | not played yet                                                                              |
| Game controllers       | implemented, never tried on real hardware                                                   |
| Heavy combat           | frame rate only measured in menus, cutscenes and the first area (about 55 to 60 fps there)  |
| Known bugs             | `Enter` is sometimes ignored (use `Esc`); the glow ring in front of treasure chests is missing |

Only the **PAL** release is supported. Found something else? [Open an issue](https://github.com/ze-castro/spartan-total-warrior-recomp/issues) with
`stw.log` from `~/Library/Application Support/Spartan Total Warrior Recomp/`.

## 📚 Documentation

| Guide                                | What is inside                                          |
| ------------------------------------ | ------------------------------------------------------- |
| [FAQ](docs/FAQ.md)                   | Mac support, emulator or not, controllers, saves, macOS warnings |
| [Building](docs/BUILDING.md)         | prepare, build, run, the app bundle                     |
| [Controls](docs/CONTROLS.md)         | keyboard, mouse, controllers, rebinding                 |
| [Widescreen](docs/WIDESCREEN.md)     | how 16:9 works and its limits                           |
| [Architecture](docs/ARCHITECTURE.md) | the translator and the runtime in detail                |
| [Debugging](docs/DEBUGGING.md)       | environment variables, frame dumps, how to test changes |
| [Status](docs/STATUS.md)             | progress, what works, what does not, ideas              |
| [Artwork](docs/ARTWORK.md)           | how the logo, icon and launcher look are made           |

## 🤝 Contributing

Contributions are welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md) first: _never commit anything derived from the game_, and _check the picture, not only the numbers_.

## 📄 License

The code in this repository is released under the [MIT License](LICENSE). That covers this repository's code only, never
the game. Third-party material and how it is used is listed in [THIRD_PARTY.md](THIRD_PARTY.md).

---

<p align="center"><sub><b>Spartan: Total Warrior Mac</b> · macOS port · Xbox static recompilation · Apple Silicon · Metal</sub></p>

<p align="center"><sub>Made by <a href="https://github.com/ze-castro">ze-castro</a> · Fan project, not affiliated with the game's owners.</sub></p>
