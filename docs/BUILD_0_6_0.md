# Build 2 - version 0.6.0-playtest (night build)

Web:  https://mahr18.github.io/Maher-Game/
APK:  https://github.com/mahr18/Maher-Game/releases/download/v0.6.0-build2/buzzwar-0.6.0-playtest.apk
Release page: https://github.com/mahr18/Maher-Game/releases/tag/v0.6.0-build2

Both artifacts exported from the same working tree at 18:42 (web 18:42, APK 18:42), version 0.6.0,
versionCode 3.

## In it
- The full audio pack wired: 51 one-shots + 3 loops, round-robin rotation, pitch jitter, polyphony caps.
- Impacts, swings and shots are AudioStreamPlayer3D; the buzz is a 3D loop per entity at 0 dB.
- Every UI button clicks (HUD gameplay pads excluded on purpose).
- Master limiter -6 dB / -0.5 dB in default_bus_layout.tres, asserted at load and printed.
- The four sine wavs deleted in the same change that repointed the code.
- Hit feedback: 3-frame hit-stop on the player's landed hits (4 on crit), crit damage number,
  hit marker, target ring on the enemy nearest the crosshair.
- Crit rule added to the sim so the number means something: a bubble that has flown >= 9 units
  before it lands does 1.6x. Deterministic, no RNG, state hash unchanged in shape.

## Not in it
- The mosquito rebuild (paused, not in the game; in-game mosquito unchanged).
- Arena readability pass, full effect library, music.

## Measured
- Tests: 14/14 pass (tests/run_tests.gd). One stale assertion fixed: the button mask test expected
  7, the mask has included BTN_SPECIAL (15) for a while.
- Audio bank loads in the browser: console shows "bank 23 keys / 51 streams, loops 3" and
  "limiter present on Master: threshold -6.0 dB, ceiling -0.5 dB" from the web build itself.
- Match scene draw calls 284, objects 697 at 800x450 under software GL. fps there (1-2) is llvmpipe
  and says nothing about a phone.
- Cold load, server-side Chrome: 43 MB payload (wasm 32.0, pck 11.9). Engine logs ~5 s after
  navigation, loading overlay cleared between 12 s and 27 s on an uncached load.
