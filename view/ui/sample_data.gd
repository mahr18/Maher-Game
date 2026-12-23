class_name SampleData
extends RefCounted
## The art book's own sample content, used to fill the offline shells so the
## screens read exactly like the mockups without pretending to be online.

const PLAYER_NAME := "PlayerOne"
const LEVEL := 12
const XP := 2450
const XP_MAX := 3000
const COINS := 12450
const GEMS := 320
const RANK := "رتبة ذهبية"

const FRIENDS := [
	{"name": "BuzzKing", "level": 14, "online": true},
	{"name": "WingIt", "level": 11, "online": true},
	{"name": "NightFlyer", "level": 9, "online": true},
	{"name": "StingKing", "level": 17, "online": false},
]

const LEADERBOARD := [
	{"rank": 1, "name": "BuzzQueen", "score": 9850, "move": 0},
	{"rank": 2, "name": "StingKing", "score": 9420, "move": 1},
	{"rank": 3, "name": "BubbleBoy", "score": 8975, "move": -1},
	{"rank": 4, "name": "NightFlyer", "score": 8120, "move": 2},
	{"rank": 5, "name": "WingIt", "score": 7860, "move": -1},
	{"rank": 6, "name": "BuzzKing", "score": 7690, "move": 1},
	{"rank": 7, "name": "PlayerOne", "score": 7540, "move": 0, "me": true},
]

const CLAN_MEMBERS := [
	{"name": "BuzzQueen", "role": "القائد", "online": true},
	{"name": "StingKing", "role": "نائب القائد", "online": true},
	{"name": "NightFlyer", "role": "عضو بارز", "online": true},
	{"name": "WingIt", "role": "عضو", "online": true},
	{"name": "BubbleBoy", "role": "عضو", "online": false},
	{"name": "PlayerOne", "role": "عضو", "online": true},
]

const MISSIONS := [
	{"title": "افوز ٣ مباريات", "progress": 2, "total": 3, "reward": "500 عملة", "action": "اذهب"},
	{"title": "افقّع ٥٠ فقاعة", "progress": 35, "total": 50, "reward": "20 جوهرة", "action": "اذهب"},
	{"title": "العب بالناموسة", "progress": 1, "total": 1, "reward": "300 عملة", "action": "استلم"},
	{"title": "ادعُ صديقاً", "progress": 0, "total": 1, "reward": "50 جوهرة", "action": "ادعُ"},
]

const SHOP_ITEMS := [
	{"name": "الذبابة الذهبية", "price": "2,500 عملة", "tag": "جديد", "faction": 0},
	{"name": "ناموسة النينجا", "price": "3,000 عملة", "tag": "رائج", "faction": 1},
	{"name": "قاذف الفقاعات", "price": "150 جوهرة", "tag": "", "faction": 0},
	{"name": "فقاعات قوس قزح", "price": "1,200 عملة", "tag": "", "faction": 1},
	{"name": "درع الفقاعات", "price": "180 جوهرة", "tag": "", "faction": 0},
	{"name": "أجنحة سريعة", "price": "2,000 عملة", "tag": "", "faction": 1},
]

const SKINS := [
	{"name": "التاج الذهبي", "equipped": true, "locked": false, "faction": 0},
	{"name": "النظارة الشمسية", "equipped": false, "locked": false, "faction": 0},
	{"name": "النينجا", "equipped": false, "locked": false, "faction": 1},
	{"name": "قبعة الحفلة", "equipped": false, "locked": false, "faction": 0},
	{"name": "الملكي", "equipped": false, "locked": false, "faction": 1},
	{"name": "نظارة النجوم", "equipped": false, "locked": true, "faction": 0},
]

const WEAPONS := [
	{"name": "قاذف الفقاعات", "equipped": true, "level": 5, "locked": false},
	{"name": "فقاعات قوس قزح", "equipped": false, "level": 3, "locked": false},
	{"name": "فقاعات الجليد", "equipped": false, "level": 2, "locked": false},
	{"name": "الفقاعات الذهبية", "equipped": false, "level": 2, "locked": false},
	{"name": "درع الفقاعات", "equipped": false, "level": 1, "locked": false},
	{"name": "فقاعات النجوم", "equipped": false, "level": 1, "locked": true},
]

const NOTIFICATIONS := [
	{"kind": "friends", "title": "طلب صداقة", "who": "BuzzKing", "action": "اقبل"},
	{"kind": "clan", "title": "دعوة كلان", "who": "Buzz Legends", "action": "انضم"},
	{"kind": "events", "title": "مكافأة حدث", "who": "مهرجان الفقاعات", "action": "استلم"},
	{"kind": "missions", "title": "مهمة يومية", "who": "افقّع ٥٠ فقاعة", "action": "اذهب"},
	{"kind": "clan", "title": "حرب كلان", "who": "18 - 14", "action": "حارب"},
]
