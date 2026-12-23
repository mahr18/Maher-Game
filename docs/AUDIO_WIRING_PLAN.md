# Audio wiring plan (night build)

Pack is in place: assets/audio/{amb,char,impact,swing,ui}/ 54 ogg files, mono 44.1 kHz, pre-levelled.
Play at 0 dB, do not re-normalise. Details in README-INTEGRATION.

## 1. Replace the four sines in the same change that deletes them
- assets/audio/buzz_fly.wav + .import        -> char/buzz_fly_loop.ogg
- assets/audio/buzz_mosquito.wav + .import   -> char/buzz_mosquito_loop.ogg
- assets/audio/hit_pop.wav + .import         -> impact/hit_light_* and hit_heavy_*
- assets/audio/fire_bubble.wav + .import     -> char/shot_*
Delete the wav files only after `grep -rn "buzz_fly.wav\|buzz_mosquito.wav\|hit_pop.wav\|fire_bubble.wav" view/ sim/` returns nothing.

## 2. Code points in view/main.gd
- ~445: the team-indexed buzz list has no existence guard. Point it at the loop oggs, set volume_db 0.0
  (was -46 for a sine), and make it an AudioStreamPlayer3D per entity, max_distance 24, loop on.
- ~459-465: fire_bubble/hit_pop loaders behind ResourceLoader.exists -> shot_* and impact/*.
- ~503: `if hit_player and hit_player.stream and not hit_player.playing` drops every hit inside the
  previous sample. Replace the single player with a pool of 6 AudioStreamPlayer3D, take the next free
  one, drop the quietest if all are busy, cap at 4 concurrent impacts.
- ~801: second hit_player.play() call, same pool.
- Rotation, not random: keep a per-type index, advance it. pitch_scale = randf_range(0.95, 1.05).
- Trigger table from the README: swing fires at attack start (contact offset 120/140/150/90 ms),
  impact fires on the contact frame, crit/heavy/death/block by outcome, hurt_fly/hurt_mosquito at -6 dB
  by attacker team.
- UI: one 2D AudioStreamPlayer, ui_button_* rotation on every button, ui_back/confirm/error/menu/tick/go/
  victory/defeat where the flow reaches them.

## 3. Bus layout
No default_bus_layout.tres exists and project.godot has no bus config. Add a bus layout with Master
plus a limiter on Master: threshold -6 dB, ceiling -0.5 dB. After load, assert the effect is present
(check the bus effects array length and the effect resource class) and print the result, so the check
is evidence and not a claim.

## 4. Verify
- `--headless --import` pass so the new oggs get import files.
- Run the match scene headless/opengl3, confirm no missing-stream errors and that the limiter assertion passes.
- Positional audio in the web build: state plainly whether it was verified or not.
- Frame rate on the match scene before/after.

## 5. Then, in this order
Core hit feedback (hit-stop 2-4 frames on landed hits only, floating numbers on crits/big hits, hit
marker, target ring/outline, shake small and behind a setting), then build web + signed APK from one
commit with a bumped version, then cold-load measurement.
