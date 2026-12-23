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
