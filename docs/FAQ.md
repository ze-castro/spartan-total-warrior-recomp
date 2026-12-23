# FAQ

**Can I play Spartan: Total Warrior on a Mac?**
Yes, with this project. It runs the original Xbox version natively on Apple Silicon Macs (M1 and later) running macOS 13 or newer. There was never an
official Mac version.

**Is this an emulator?**
No. An emulator interprets the console's CPU while the game runs. Here the game's code is translated ahead of time into native Apple Silicon code,
so it runs directly on your CPU. A small layer re-implements the Xbox kernel, GPU and audio, drawing with Metal. See [ARCHITECTURE.md](ARCHITECTURE.md).

**Does the download include the game?**
No. The repository and the downloads contain no game code and no game assets. You need your own disc image of the Xbox **PAL / Europe** release,
and the app prepares it for your Mac on the first run. Your disc image stays where it is.

**Which version of the game do I need?**
The Xbox **PAL / Europe** release of *Spartan: Total Warrior* (Title ID `0x53450084`), whose `default.xbe` has this SHA-256:
`0c3b02a328a035babeb23a4df64e0cb9e26d93424fed31eb24c89deb61d7f8e0` (3,096,576 bytes, built 29 August 2005, Xbox SDK build 5849). Other regions and revisions
need their own build and are not supported.

To check yours, the easy way is to choose it in the launcher: a disc that does not match gets a message saying so. By hand, with an extracted
folder (or `game/` after `scripts/prepare.sh`):

```sh
shasum -a 256 "/path/to/extracted/default.xbe"
python3 tools/xbe_info.py "/path/to/extracted/default.xbe"      # title, title ID and region flag
```

**Can another version be supported?**
Not by the app: it is built for one executable (the hash above lives in `runtime/data/supported_xbe.sha256`). A developer can build from a checkout with
`scripts/prepare.sh` and another disc, but the translator and the handwritten parts were only tested against this release, so expect work.

**Does it work on an Intel Mac, Windows or Linux?**
Not at the moment. It needs an Apple Silicon Mac. A Vulkan renderer for other platforms is only an idea, see [STATUS.md](STATUS.md).

**Can I play in widescreen or at 4K?**
Yes. Pick a real 16:9 view (or the original 4:3) and a resolution from 480 lines up to 2160p in the launcher, and change the resolution live in game
with `F1` / `F2`. 2160p with 4x MSAA has not been tested. See [WIDESCREEN.md](WIDESCREEN.md) for how it works and its limits.

**Can it run faster than 60 fps?**
Yes, at 120: choose it under *Frame rate* in the launcher. The game still runs at normal speed. You need a display of 120 Hz or more, and if your Mac
cannot keep up the game goes into slow motion instead of skipping frames. It is in the source but not yet in the 1.0.2 download.

**Can I use a controller?**
Yes: Xbox, PlayStation and Switch Pro pads, with rumble and rebinding in the launcher. It has only been tried with one Bluetooth pad so far, so reports
are welcome. See [CONTROLS.md](CONTROLS.md).

**macOS says the app can't be opened.**
The app is not signed with an Apple developer account. Right-click it, choose **Open**, then **Open** again. Or run
`xattr -dr com.apple.quarantine "/Applications/Spartan Total Warrior.app"` in Terminal.

**`Enter` does nothing on a menu or in a cutscene.**
Press `Esc`: it sends Start during a scene and goes back in menus. `Shift+Enter` also sends Start. The cause is not found yet.

**Where are my saves?**
In `~/Library/Application Support/Spartan Total Warrior Recomp/`, next to the prepared game files and the log (`stw.log`).

**How do I report a problem?**
[Open an issue](https://github.com/ze-castro/spartan-total-warrior-recomp/issues) and attach `stw.log` from the folder above. For crashes or freezes,
run the app from Terminal with `STW_FPS=1 STW_HEAPLOG=1` and see [DEBUGGING.md](DEBUGGING.md).
