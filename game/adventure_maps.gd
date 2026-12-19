class_name AdventureMaps
extends RefCounted

const FOREST := &"lantern_trail"
const CAVE := &"moonstone_caverns"
const SKY := &"cloudtop_gardens"
const CORAL := &"coral_kingdom"
const CANDY := &"candy_kingdom"
const CASTLE := &"starlight_castle"
const IDS: Array[StringName] = [FOREST,CAVE,SKY,CORAL,CANDY,CASTLE]
const TITLES := {FOREST:"The Lantern Trail", CAVE:"The Echoing Steps", SKY:"Islands in the Wind", CORAL:"The Lost Pearl Kingdom", CANDY:"The Sweetest Adventure", CASTLE:"The Castle Beyond the Stars"}
const WORLDS := {FOREST:"The Enchanted Forest", CAVE:"Moonstone Caverns", SKY:"Cloudtop Gardens", CORAL:"Coral Kingdom", CANDY:"Candy Kingdom", CASTLE:"Starlight Castle"}
const BUTTONS := {FOREST:"ForestWorld", CAVE:"CaveWorld", SKY:"SkyWorld", CORAL:"CoralWorld", CANDY:"CandyWorld", CASTLE:"CastleWorld"}
const HINTS := {FOREST:"Follow the lanterns. Tap jump again in the air.", CAVE:"Follow the glowing stones. Look up for side paths.", SKY:"Follow the floating islands. Save your second jump for the gaps.", CORAL:"Follow the pearls. The shell lifts always come back.", CANDY:"Follow the sweets. Wait for a jelly lift when you need a breather.", CASTLE:"Golden lifts return. Keep your second jump for the final bridges."}
const DESCRIPTIONS := {FOREST:"Find three crystals and the key to the old gate.", CAVE:"Climb the glowing cavern steps and restore the moonstones.", SKY:"Cross the floating gardens and relight the sky crystals.", CORAL:"Explore the coral ruins on foot and ride the shell lifts.", CANDY:"Cross jelly lifts and explore the hidden candy tunnel.", CASTLE:"Cross the golden bridges and light the last three crystals."}
const COVERS := {FOREST:preload("res://art/forest_cover.webp"), CAVE:"res://art/moonstone.webp", SKY:"res://art/cloudtop.webp", CORAL:"res://art/campaign/coral_back.svg", CANDY:"res://art/campaign/candy_back.svg", CASTLE:"res://art/campaign/starlight_back.svg"}
const GEOMETRY := {
	CAVE: {
		"spawn":Vector2(153,472), "exit":Vector2(3000,432), "gate":Rect2(2840,242,24,190), "bounds":3180,
		"stone":[Rect2(-170,490,730,250),Rect2(630,452,410,265),Rect2(1090,389,160,94),Rect2(1300,455,370,275),Rect2(1750,381,320,155),Rect2(2160,469,420,265),Rect2(2670,432,520,270)],
		"ledges":[Rect2(323,386,165,25),Rect2(1370,356,176,26),Rect2(2710,330,136,24)],
		"crystals":[Vector2(795,407),Vector2(1880,336),Vector2(2330,424)], "key":Vector2(2480,426),
		"stars":[Vector2(405,343),Vector2(1470,311),Vector2(2780,284)],
		"enemy":Vector2(1455,356),
		"checks":[Vector2(915,451),Vector2(1565,453),Vector2(2230,467)],
		"coins":[Vector2(232,447),Vector2(303,447),Vector2(482,448),Vector2(685,409),Vector2(965,408),Vector2(1150,346),Vector2(1365,412),Vector2(1600,413),Vector2(1810,338),Vector2(1970,343),Vector2(2215,427),Vector2(2400,425),Vector2(2535,426),Vector2(2719,388),Vector2(2775,389),Vector2(2920,389)]
	},
	SKY: {
		"spawn":Vector2(152,440), "exit":Vector2(3020,409), "gate":Rect2(2880,209,24,201), "bounds":3200,
		"stone":[Rect2(-140,462,640,115),Rect2(600,415,198,100),Rect2(875,342,214,95),Rect2(1180,414,325,100),Rect2(1600,356,190,95),Rect2(1870,288,184,98),Rect2(2145,381,240,95),Rect2(2485,322,184,85),Rect2(2750,410,455,112)],
		"ledges":[Rect2(320,348,126,18),Rect2(1290,306,135,18),Rect2(2230,265,130,18)],
		"crystals":[Vector2(975,300),Vector2(1962,246),Vector2(2295,339)], "key":Vector2(2574,279),
		"stars":[Vector2(382,305),Vector2(1350,263),Vector2(2290,221)],
		"enemy":Vector2(1355,306),
		"checks":[Vector2(1060,341),Vector2(1425,412),Vector2(2198,379)],
		"coins":[Vector2(225,418),Vector2(279,420),Vector2(425,419),Vector2(659,367),Vector2(741,370),Vector2(920,303),Vector2(1029,297),Vector2(1230,370),Vector2(1390,370),Vector2(1654,310),Vector2(1720,311),Vector2(1920,242),Vector2(2026,242),Vector2(2214,340),Vector2(2320,338),Vector2(2520,277),Vector2(2788,365),Vector2(2877,365),Vector2(2960,366)]
	}
}

static func layout(id: StringName) -> Dictionary:
	return GEOMETRY[id] if GEOMETRY.has(id) else CampaignMaps.layout(id)

static func cover(id: StringName) -> Texture2D:
	var entry: Variant=COVERS.get(id,COVERS[FOREST])
	return load(entry) if entry is String else entry

static func number(id: StringName) -> int:
	return maxi(1,IDS.find(id)+1)

static func next(id: StringName) -> StringName:
	var n:=IDS.find(id)+1
	return IDS[n] if n>0 and n<IDS.size() else &""
