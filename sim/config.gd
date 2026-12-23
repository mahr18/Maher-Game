class_name SimConfig
extends RefCounted
## Single tuning source (DECISIONS baseline).
const DT := 1.0 / 60.0
const ROOM_HALF := Vector3(59.4, 29.7, 43.2) # 119x59x86 big bedroom bedroom, y up
const CRUISE := 11.0
const VERTICAL := 6.5
const DASH := 24.0
const HOVER_FACTOR := 0.4
const K_ACCEL := 6.0
const K_STOP := 4.0
const RADIUS := 0.6
const MAX_HEALTH := 100.0
const RESPAWN_TICKS := 600
const BUBBLE_DAMAGE := 18.0
const BUBBLE_SPEED := 38.0
const BUBBLE_RANGE := 55.0
const BUBBLE_COOLDOWN_TICKS := 17
## A bubble that has flown this far before it lands crits. Deterministic on
## purpose: the sim has no RNG and its state hash must not start depending on one.
const CRIT_DISTANCE := 9.0
const CRIT_MULT := 1.6
const SOFT_MARGIN := 3.0
# Special ability: a push pulse around the player. Values are the owner's
# starting point and stay tunable after playtesting.
const SPECIAL_RADIUS := 9.0
const SPECIAL_TICKS := 24          # 0.4 s at 60 Hz
const SPECIAL_COOLDOWN_TICKS := 1200  # 20 s
const SPECIAL_PUSH := 26.0         # impulse added to nearby enemies
# Match loop (3v3 local): first team to target, or higher score at time limit.
const MATCH_TARGET_SCORE := 8
const MATCH_TIME_TICKS := 180 * 60 # 3 minutes at 60 Hz
# Cover obstacles [center, half]: lamp, tables, pillow fort, headboard,
# wardrobe, shelf, books, toy castle, dresser, plant, curtain, sleeper head.
const OBSTACLES: Array = [
	[Vector3(0, -10.8, -5.4), Vector3(14.85, 5.4, 9.45)],      # pillow + sleeper head zone
	[Vector3(0, -17.55, 8.1), Vector3(21.6, 4.05, 12.15)],      # bed body / blanket
	[Vector3(0, -8.1, -18.9), Vector3(22.95, 12.15, 1.62)],   # headboard wall
	[Vector3(39.15, -8.1, -10.8), Vector3(2.97, 13.5, 2.97)], # right lamp (hide above/behind)
	[Vector3(-39.15, -8.1, -10.8), Vector3(2.97, 13.5, 2.97)],# left lamp
	[Vector3(39.15, -22.95, -10.8), Vector3(6.75, 6.75, 6.75)],     # right side table
	[Vector3(-39.15, -22.95, -10.8), Vector3(6.75, 6.75, 6.75)],    # left side table
	[Vector3(-18.9, -13.5, 18.9), Vector3(8.1, 5.4, 4.05)],    # pillow fort left
	[Vector3(18.9, -13.5, 18.9), Vector3(8.1, 5.4, 4.05)],     # pillow fort right
	[Vector3(-51.3, -5.4, -27), Vector3(6.75, 24.3, 9.45)],   # wardrobe
	[Vector3(51.3, -5.4, -27), Vector3(6.75, 24.3, 9.45)],    # shelf unit
	[Vector3(-35.1, -18.9, 24.3), Vector3(6.75, 8.1, 6.75)],    # toy castle left
	[Vector3(35.1, -18.9, 24.3), Vector3(6.75, 8.1, 6.75)],     # toy castle right
	[Vector3(0, 16.2, -32.4), Vector3(13.5, 4.05, 4.05)],     # high shelf above bed
	[Vector3(-45.9, -16.2, 10.8), Vector3(5.4, 13.5, 5.4)],    # plant corner
	[Vector3(45.9, -16.2, 10.8), Vector3(5.4, 13.5, 5.4)],     # dresser corner
	[Vector3(-24.3, 8.1, 32.4), Vector3(9.45, 10.8, 2.7)],      # curtain left
	[Vector3(24.3, 8.1, 32.4), Vector3(9.45, 10.8, 2.7)],       # curtain right
	[Vector3(0, -21.6, 32.4), Vector3(10.8, 5.4, 5.4)],      # book stack centre-front
]
const SPAWNS := [
	[Vector3(-48.6, 2.7, 21.6), Vector3(-48.6, 10.8, -2.7), Vector3(-40.5, -2.7, 32.4), Vector3(-51.3, 16.2, 8.1)],
	[Vector3(48.6, 2.7, 21.6), Vector3(48.6, 10.8, -2.7), Vector3(40.5, -2.7, 32.4), Vector3(51.3, 16.2, 8.1)],
]
# Named hiding spots bots use (above lamp, beside bed, around sleeper...)
const HIDE_SPOTS: Array = [
	Vector3(39.15, 8.1, -10.8), Vector3(-39.15, 8.1, -10.8), Vector3(0, 5.4, -21.6),
	Vector3(-18.9, -5.4, 18.9), Vector3(18.9, -5.4, 18.9), Vector3(-35.1, -8.1, 24.3),
	Vector3(35.1, -8.1, 24.3), Vector3(0, 22.95, -32.4), Vector3(-45.9, 0, 10.8),
	Vector3(45.9, 0, 10.8), Vector3(0, -13.5, 32.4), Vector3(-24.3, 20.25, 32.4),
	Vector3(24.3, 20.25, 32.4), Vector3(16.2, 2.7, -5.4), Vector3(-16.2, 2.7, -5.4),
]
