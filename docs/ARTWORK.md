# Artwork

The logo, the app icon and the launcher's look are drawn in code for this project. **No game artwork is used.**

| Piece | Made by |
| --- | --- |
| Logo (`assets/logo.png`) | `scripts/make_logo.m`: embossed gold lettering from a system font, a blue light streak, a row of shield teeth |
| App icon | `scripts/make_icon.m`: a bronze shield with an inlaid lambda; `scripts/make_app.sh` runs it |
| Social preview (`assets/social-preview.png`) | `scripts/make_social.m`, from the logo |
| Progress bar (`assets/progress.svg`) | `scripts/make_progress.py <done> <total>` |
| Launcher (clouds, rune bands, bronze controls) | `runtime/launcher_ui.m` |

Each script has its build command in the comment at the top. To set the repository's social preview, upload `assets/social-preview.png` under
*Settings > General > Social preview* (it cannot be set from the repository).
