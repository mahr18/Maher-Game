# Dev notes (queued items from Maher via main)

## Queued after the mosquito and the audio

### Arena and screen readability
Desaturate the ground so it stops competing with the characters. Keep two or three warm light pools
as the only warm thing on screen. Let effects be the only saturated colour. Keep the HUD pinned to
the edges so the middle of the screen stays clear. Test: six small characters at about a tenth of
the frame height must still be followable, the way the reference shot is.

### Audio mix for a phone speaker
A phone speaker reproduces almost nothing below about 400-500 Hz, so the low boom layer is the first
thing to vanish on his iPhone. Keep a mid-range component in every hit so it still lands on a small
speaker, and check the balance on the phone rather than on headphones. For the hit sound: the
reference that pairs with our six-layer model uses two recorded layers per hit, one tuned element
and one texture element, with a reverb and a volume curve drawing the decay. If our pack's impacts
sound thin on the phone, that is the shape of the fix.

## Crits: approved, keep and build on
He approved the crit system in build 2 and wants it kept and developed further later. It is not a
placeholder and it is not to be stripped out. Current rule: a bubble that has flown 9 units or more
before it lands does 1.6x, deterministic, no RNG (sim/config.gd CRIT_DISTANCE / CRIT_MULT).

## Player state persistence (next, first item of the full pass)

Why: progress does not survive a restart today. Only `user://settings.cfg` is
written (audio/display). Level, XP, coins, gems, trophies, win count and the
player name are in-memory values rebuilt from `view/ui/sample_data.gd` on every
launch. Maher's rule is that a player must not lose season progress between
sessions, and the profile screen's dev line cannot be reworded to
"progress saved on this device" until this is true.

Status: steps 1-2 done (`view/player_state.gd`, autoload `Player`, atomic
save to `user://player.json`, save on change and on pause/close). Restart test:
`tests/test_persist_write.gd` then `tests/test_persist_read.gd`, prints PERSIST
PASS across two processes. Steps 4-6 remain.

Plan:
1. New `view/player_state.gd` (autoload `Player`): fields name, level, xp,
   xp_next, coins, gems, trophies, wins, matches, best_win_pct, best_player,
   unlocked characters/skins, season, season_points.
2. `load()` in `_ready` from `user://player.json`; `save()` writes atomically
   (temp file then rename) and is called on every mutating event and on
   NOTIFICATION_APPLICATION_PAUSED / WM_CLOSE_REQUEST, not on a timer.
3. Defaults come from today's sample values so a fresh install looks the same.
4. Screens stop reading `SampleData.PLAYER_NAME` / literal stats and read
   `Player.*`. Leaderboard/clan opponent rows stay sample data - only the local
   player's own row comes from Player.
5. `tools/audit_persistence.gd`: run the game, mutate coins/xp, quit, relaunch,
   assert the values came back. Wired into tests/run_tests.gd as a separate
   process check, not a same-process assertion (a same-process test proves
   nothing about restart).
6. Only after 5 passes: replace the profile dev line with player-facing wording
   ("وضع تجريبي - تقدمك محفوظ على هذا الجهاز").
