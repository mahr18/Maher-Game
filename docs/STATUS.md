# Status after the control audit (2026-12-23, 10:25 +03)

## What is in the build now
- `view/ui/screen.gd`: press guard. Every button is watched; if a press changes
  nothing visible on the screen and does not navigate, `dev_notice()` shows the
  single notice band. `dev_notice` is a full-width opaque strip at y=792.
- Every screen's `_not_built()` now calls `dev_notice("")`, so one string is used
  everywhere: "هذه الميزة قيد التطوير — تحتاج خادماً".
- Icon buttons are centred properly (anchor bug fixed in `UIW.icon_button`).
- RTL: quality/frames segments read lowest-first right to left; sliders fill from
  the right; toggles sit on the left when on; tab rows in friends, leaderboard,
  shop and inventory are right-anchored; lobby bottom pills inside the safe area.

## Tools added
- `tools/audit_controls.gd`: presses every control by signal on 24 screens.
  Last run: 157 controls, 0 silent, 22 show the notice, 49 navigate, 66 change
  state, 20 open a panel. Output TSV -> /tmp/auditC.tsv, CSV in out/audit-controls.csv.
- `tools/click_test.gd`: real left-button press+release at each control centre on
  7 screens. Last run: 92 controls, 23 nav, 37 notice, 11 state, 21 silent.
  The silent ones are mostly controls already in their selected state; the shop
  and inventory tab rows need a second look (clicking a non-active tab reported
  silent although the signal press switches it).
- `tools/capture_notice.gd`: capture a screen with the notice band visible.

## Open
1. Reconcile the click-test silent rows with the signal audit, starting with the
   shop and inventory tab rows.
2. Publishing blocked: vault secrets cannot be read into a shell, and the cloud
   browser refuses uploads over 25 MiB while index.wasm is 32,000,415 bytes.
   Options reported to the parent: user pushes with the token, or the two-chunk
   plus Actions workflow route.
