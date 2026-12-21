# Status

## Progress

The README shows a progress bar: **9 of 28 checks verified (32%)**. The game has 14 campaign chapters and 6 arenas; the checks are those 14 chapters,
those 6 arenas and 8 systems (movies, menus and saves, audio, graphics, keyboard and mouse, widescreen and resolution, the launcher and app,
controllers). A check counts only once it has been played on a real Mac; unchecked means untested, not known to be broken.

Verified (9): boot and intro movies, menus / new game / saving and loading, audio, graphics (shadows, bloom, bump mapping, scaling up to 2160p),
keyboard and mouse, widescreen and resolution, the launcher and app, chapter 1 with its cutscenes, one arena.

Missing (19): chapters 2 to 14 (13), five arenas (5), game controllers (1). When something is verified, change the numbers in `scripts/make_progress.py`'s
command line, run it, and update the README and this section.

Tested with the PAL release (`default.xbe`, XDK build 5849) on an Apple M4.

## Works

Boot, intro movies, title, menus, new game, save and load, level 1, cutscenes, the arena mode, audio, keyboard and mouse input,
internal resolution scaling, anisotropic filtering, stencil shadows, bump-mapped bloom post-processing.

## Known problems

* **Enter sometimes does not register** on menus, in cutscenes or on the death screen. Press `Esc` instead (Start during a scene, back in menus). Cause not found.
* The glowing ring that should appear in front of treasure chests is never drawn: the game does not submit any draw for it, so the cause is in
  game logic rather than the renderer. Not yet found.
* Only part of the game has been played through. Later acts, boss fights and the rest of the arena modes have not been verified; expect bugs.
* Heavy combat scenes have not been profiled. Frame rate has only been measured in menus, cutscenes and the first area.
* Memory: the game uses about 52 MB of the console's 64 MB in level 1. A real heap with frees is implemented, but the Act 1 -> Act 2
  transition has not been verified.
* Movie audio/video sync is untested; some rarely used pixel-shader texture modes and cube maps are not implemented (the game does not use them in the parts played).
* Keyboard and mouse have had less testing in a real window than scripted input; mouse-look feel is still being tuned.
* Game controllers (Xbox, PlayStation, Switch) are implemented, with rumble and remapping, but have never been tried on real hardware.
* Only the PAL executable is supported by a given build.

## Ideas

* A 60 fps-unlocked simulation if the game's timing allows it (widescreen is done: see WIDESCREEN.md).
* Aim assist options for controllers.
* A notarised release (the app is built and ad-hoc signed already; it prepares the game from the user's disc on first launch).
* Save states, input recording/replay for regression tests (the scripted-input system is the start of it).
* A Linux/Windows renderer (Vulkan) now that the NV2A model is separate from Metal.
* A regression suite that plays scripted runs and compares frames.
