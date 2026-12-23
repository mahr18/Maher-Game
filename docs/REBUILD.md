# BUZZ WAR — vertical slice: how to rebuild everything

Godot 4.8. Project root = this folder (the one with `project.godot`).

## One step: build the web version

```bash
godot --headless --path . --export-release "Web" ../out/web/index.html
```

That is the whole build. Output lands in `../out/web/` — upload that folder to any static host and open `index.html`.
It needs to be served over http (not `file://`) because of the `.pck` fetch and the audio worklets:

```bash
cd ../out/web && python3 -m http.server 8080   # then open http://127.0.0.1:8080/
```

## Optional: the other artefacts

```bash
# splash loop -> 91 PNG frames -> mp4 (first frame == last frame)
godot --headless --path . -s tools/render_splash_loop.gd
ffmpeg -framerate 30 -i /tmp/splash_seq/f_%04d.png \
  -c:v libx264 -pix_fmt yuv420p -crf 18 -movflags +faststart ../out/splash-loop-1600x900-30fps.mp4

# screenshots of every screen at 1600x900
godot --headless --path . -s tools/capture_screens.gd      # writes /tmp/shots/*.png

# logo master render + the seven delivery forms
godot --headless --path . -s tools/dump_logo.gd            # writes /tmp/logo_master.png
python3 tools/make_logo_exports.py                          # writes ../out/logo/*.png

# headless smoke test (25 screens instantiate, router + back stack, 4v4 roster, HUD, pause, result)
godot --headless --path . -s tests/ui_smoke.gd
```

Headless rendering needs a display; on a GPU-less machine use:

```bash
xvfb-run -a godot --rendering-driver opengl3 --path . -s tools/capture_screens.gd
```

## Where things live

| Path | What |
| --- | --- |
| `view/ui/tokens.gd` | design tokens: palette, type scale, radii, spacing, sizes |
| `view/ui/widgets.gd` | the UI kit (buttons, cards, chips, bars, avatars, hex badges, scroll) |
| `view/ui/glyph.gd` | vector icon set, drawn in code — no icon files |
| `view/ui/backdrop.gd` | hex-grid backdrop used by every menu |
| `view/ui/screen.gd` | base screen: title, back button, body area |
| `view/ui/router.gd` | navigation graph — 25 screens in one `REGISTRY`, back stack, 1600x900 stage |
| `view/ui/sample_data.gd` | the offline sample data (names, coins, missions…) shown in the online screens |
| `view/screens/*.gd` | one file per screen |
| `assets/ui/logo_lockup.svg` | the single logo source (SVG); `assets/ui/logo.png` is the in-game render |
| `assets/ui/chars/*.png` | character stills rendered from the shipped GLBs |
| `assets/ui/bg_bedroom.png` | bedroom backdrop rendered from the real scene |
| `view/main.gd` | game loop: keeps the original 3D/sim/audio, adds the UI layer and match flow |

## Design numbers

Palette, type scale, radii and the ten hard constraints come from the spec
(`docs/BUZZ-WAR-art-and-screens-spec.md`). Palette: navy `#0B1230` base, teal
`#2BE3E8` (fly, always left), purple `#8B5CF6` (mosquito, always right), gold
`#FFC42E` (primary action), green `#3DDC84` (online), red `#FF4D5E` (destructive).

## RTL note (the trap that cost the most time)

Godot mirrors anchors when `layout_direction` is RTL. Keep every Control's
layout direction **LTR** and set `text_direction = RTL` on the Labels only.
Otherwise buttons fly off screen and the whole layout inverts.

## Android APK (one step)

```bash
tools/build_android.sh            # -> ../out/android/buzzwar.apk
```

It sets up the JDK/SDK paths, exports a debug APK for arm64-v8a + armeabi-v7a,
then prints the package line, the ABI list and the signing certificate so the
build checks itself.

What the toolchain needs (already installed on this machine):

| Piece | Path | Version |
| --- | --- | --- |
| JDK | `/home/sandbox/jdk17` | Temurin 17.0.21 |
| Android SDK | `/home/sandbox/android-sdk` | build-tools 36.1.0, platform android-36 |
| Godot Android templates | `~/.local/share/godot/export_templates/4.8.stable/android_{debug,release}.apk` | 4.8.stable |
| debug keystore | `~/.local/share/godot/keystores/debug.keystore` | alias `androiddebugkey`, pass `android` |

The export preset `Android` in `export_presets.cfg` holds the package name
(`com.buzzwar.game`), version (`0.1.0`, code 1) and the two ABIs. Godot's
non-gradle export is used on purpose: no Gradle, no NDK, nothing to download
beyond the SDK packages above. minSdk 24, targetSdk 36, landscape.
