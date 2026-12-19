class_name CampaignMaps
extends RefCounted

const CORAL := &"coral_kingdom"
const CANDY := &"candy_kingdom"
const CASTLE := &"starlight_castle"
const CORAL_LAYOUT := {
	"spawn":Vector2(150,450), "bounds":4650, "fall_y":690,
	"stone":[Rect2(-150,468,700,200),Rect2(628,440,285,215),Rect2(998,397,250,210),Rect2(1338,451,300,200),Rect2(1725,424,290,240),Rect2(2105,364,240,280),Rect2(2448,413,330,220),Rect2(2886,459,255,205),Rect2(3235,405,275,230),Rect2(3613,362,235,260),Rect2(3959,419,255,238),Rect2(4315,443,350,210)],
	"ledges":[Rect2(745,330,125,22),Rect2(1430,347,150,22),Rect2(1813,304,132,22),Rect2(2516,320,145,22),Rect2(2990,348,126,22),Rect2(3685,263,137,22),Rect2(4015,318,135,22)],
	"lifts":[{"at":Vector2(1271,382),"swing":Vector2(43,14),"period":4.8,"width":128.0,"phase":0.15},{"at":Vector2(3190,372),"swing":Vector2(35,18),"period":5.2,"width":124.0,"phase":0.4}],
	"crystals":[Vector2(1082,357),Vector2(1878,265),Vector2(3720,324)], "key":Vector2(4065,279),
	"stars":[Vector2(1505,307),Vector2(2580,280),Vector2(3752,223)],
	"checks":[Vector2(838,440),Vector2(2250,364),Vector2(3010,459),Vector2(4350,443)],
	"monsters":[{"at":Vector2(3055,348),"kind":&"pearl","range":42.0}],
	"exit":Vector2(4525,443), "gate":Rect2(4430,248,25,195),
	"coin_pattern":[3,3,3,3,3,3,3,3,3,3,3,3],
	"sections":[[360,&"beach"],[770,&"coral"],[1280,&"lift"],[1500,&"pearl"],[1880,&"reef"],[2270,&"ruins"],[3055,&"shell"],[3240,&"arches"],[4220,&"sanctuary"]]
}

const CANDY_LAYOUT := {
	"spawn":Vector2(151,455), "bounds":4930, "fall_y":690,
	"stone":[Rect2(-145,472,665,200),Rect2(598,455,242,210),Rect2(915,416,215,220),Rect2(1218,367,222,255),Rect2(1545,445,275,184),Rect2(1932,402,238,230),Rect2(2275,448,265,190),Rect2(2660,374,255,250),Rect2(3010,425,225,200),Rect2(3350,366,220,255),Rect2(3682,417,210,210),Rect2(3998,354,272,280),Rect2(4385,420,215,215),Rect2(4710,448,242,200)],
	"ledges":[Rect2(687,372,102,21),Rect2(1310,262,103,21),Rect2(1668,335,100,21),Rect2(2414,342,105,21),Rect2(3057,316,128,21),Rect2(4077,249,106,21),Rect2(4515,318,75,21)],
	"lifts":[{"at":Vector2(1168,402),"swing":Vector2(36,18),"period":4.4,"width":108.0,"phase":0.1},{"at":Vector2(2593,400),"swing":Vector2(35,22),"period":4.1,"width":105.0,"phase":0.45},{"at":Vector2(4340,392),"swing":Vector2(35,20),"period":4.6,"width":112.0,"phase":0.7}],
	"crystals":[Vector2(1023,376),Vector2(1710,295),Vector2(3785,377)], "key":Vector2(4550,278),
	"stars":[Vector2(1350,222),Vector2(2470,302),Vector2(4115,209)],
	"checks":[Vector2(772,455),Vector2(2050,402),Vector2(3186,425),Vector2(4739,448)],
	"monsters":[{"at":Vector2(3121,316),"kind":&"gumdrop","range":35.0}],
	"exit":Vector2(4880,448), "gate":Rect2(4795,242,25,206),
	"coin_pattern":[4,3,3,2,4,3,3,3,3,3,3,3,3,2],
	"sections":[[280,&"path"],[720,&"puffs"],[1050,&"hills"],[1370,&"tunnel"],[2030,&"gingerbread"],[2595,&"jelly"],[3120,&"sweets"],[3835,&"sugar"],[4220,&"ribbons"],[4660,&"candy_gate"]]
}

const CASTLE_LAYOUT := {
	"spawn":Vector2(145,447), "bounds":5180, "fall_y":695,
	"stone":[Rect2(-143,466,650,205),Rect2(590,451,275,212),Rect2(965,401,222,229),Rect2(1286,340,220,265),Rect2(1618,411,240,227),Rect2(1955,369,245,252),Rect2(2311,443,224,194),Rect2(2660,367,227,238),Rect2(3006,305,188,269),Rect2(3314,392,232,235),Rect2(3670,446,220,193),Rect2(4010,369,235,237),Rect2(4380,416,245,211),Rect2(4750,455,445,188)],
	"ledges":[Rect2(697,343,112,22),Rect2(1356,236,107,21),Rect2(1700,299,110,21),Rect2(2384,333,118,21),Rect2(3390,282,120,21),Rect2(4088,253,123,21),Rect2(4500,305,90,21)],
	"lifts":[{"at":Vector2(1205,371),"swing":Vector2(34,22),"period":4.6,"width":108.0,"phase":0.1},{"at":Vector2(2590,396),"swing":Vector2(36,18),"period":4.4,"width":120.0,"phase":0.5},{"at":Vector2(3607,407),"swing":Vector2(35,25),"period":4.7,"width":123.0,"phase":0.3},{"at":Vector2(4315,370),"swing":Vector2(32,22),"period":4.3,"width":115.0,"phase":0.7}],
	"crystals":[Vector2(1070,361),Vector2(1751,259),Vector2(3096,265)], "key":Vector2(4542,265),
	"stars":[Vector2(1422,196),Vector2(2438,293),Vector2(4150,213)],
	"checks":[Vector2(781,451),Vector2(2066,369),Vector2(3760,446),Vector2(4795,455)],
	"monsters":[{"at":Vector2(3448,282),"kind":&"starling","range":36.0}],
	"exit":Vector2(5070,455), "gate":Rect2(4908,226,24,229),
	"coin_pattern":[4,3,3,2,3,3,3,3,2,3,3,3,3,4],
	"sections":[[250,&"entrance"],[750,&"windows"],[1290,&"lift"],[1470,&"tower"],[2060,&"bridge"],[2600,&"observatory"],[3140,&"spires"],[3720,&"courtyard"],[4300,&"bridge"],[4950,&"crown"]]
}

static func layout(id: StringName) -> Dictionary:
	match id:
		CORAL: return CORAL_LAYOUT
		CANDY: return CANDY_LAYOUT
		CASTLE: return CASTLE_LAYOUT
		_: return {}
