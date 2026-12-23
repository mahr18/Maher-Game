# BUZZ WAR project rules

- Use Godot 4.8, GDScript, and the Compatibility renderer. Keep the current direct ANGLE launch path available.
- Keep `sim/` deterministic and independent of rendering, nodes, and wall-clock time. Simulate at 60 Hz; keep presentation effects in `view/`.
- Keep gameplay and input tunables in `sim/config.gd`. Use fixed-step checks for movement, bounds, damage, and respawn.
- Preserve the full 3D art direction and readable fly/mosquito silhouettes. Do not replace requested models with primitive placeholder geometry in product scenes.
- Work locally on `D:\BuzzWar\game`. Keep `game-reference-2026-12-21` intact. Do not upload, merge, delete assets, change renderer, add paid services, or introduce dependencies without Maher’s explicit approval.
- Before a change, state its purpose in `D:\BuzzWar\WORKLOG-على-جهاز-ماهر.txt`; after the change, run relevant existing checks, launch the direct game build when practical, and record actual results. Do not claim a check passed unless observed.
- Keep each change reviewable and do not proceed to the next change while the current change has a failing regression check.
