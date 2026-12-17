extends Node

const SAVE := "user://adventure-v1.json"
const BACKUP := "user://adventure-v1.bak"
const TMP := "user://adventure-v1.tmp"
var data := defaults()

func defaults() -> Dictionary:
	var initial_items: Array = []
	add_roster_unlocks(initial_items)
	return {"version":1,"unlocked_world":1,"completed":{},"stars":{},"total_coins":0,"unlocked_items":initial_items,"selected_character":String(HeroRoster.DEFAULT_ID),"music":true,"sfx":true}

func add_roster_unlocks(items: Array) -> void:
	for hero: HeroProfile in HeroRoster.PROFILES:
		for item: StringName in [hero.character_id,hero.outfit_id]:
			if not items.has(String(item)): items.append(String(item))

func _ready() -> void:
	data=read_save()

func read_save() -> Dictionary:
	for path: String in [SAVE,BACKUP]:
		if not FileAccess.file_exists(path): continue
		var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
		if not raw is Dictionary or raw.get("version")!=1: continue
		var v:=defaults()
		for k: String in ["completed","stars","unlocked_items","music","sfx"]:
			if typeof(raw.get(k))==typeof(v[k]): v[k]=raw[k]
		var stars_by_level: Dictionary={}
		for k: Variant in v.stars.keys():
			if k is String and v.stars[k] is Array:
				var ids: Array[String]=[]
				for id: Variant in v.stars[k]:
					if id is String and not ids.has(id): ids.append(id)
				stars_by_level[k]=ids
		v.stars=stars_by_level
		for k: String in ["total_coins","unlocked_world"]:
			var n: Variant=raw.get(k)
			if n is float or n is int: v[k]=clampi(int(n),0,2147483647)
		# v1 saves have no selection; leave existing stats and unlock IDs intact.
		var saved_hero: Variant=raw.get("selected_character")
		if saved_hero is String:
			v.selected_character=String(HeroRoster.find_profile(StringName(saved_hero)).character_id)
		add_roster_unlocks(v.unlocked_items)
		v.unlocked_world=maxi(int(v.unlocked_world),derived_unlock(v.completed))
		return v
	return defaults()

func selected_hero() -> HeroProfile:
	return HeroRoster.find_profile(StringName(data.selected_character))

func select_hero(profile: HeroProfile) -> bool:
	var before: String=data.selected_character
	var id := String(profile.character_id)
	if before == id: return true
	data.selected_character=id
	if persist(): return true
	data.selected_character=before
	return false

func persist() -> bool:
	var out:=FileAccess.open(TMP,FileAccess.WRITE)
	if out==null: return false
	out.store_string(JSON.stringify(data)); out.flush(); out=null
	var dir:=DirAccess.open("user://")
	if dir==null: return false
	if dir.file_exists(SAVE.get_file()) and DirAccess.copy_absolute(SAVE,BACKUP)!=OK: return false
	return DirAccess.rename_absolute(TMP,SAVE)==OK

func derived_unlock(completed: Dictionary) -> int:
	var open:=1
	for id: StringName in AdventureMaps.IDS:
		if not completed.get(String(id),false): break
		open=mini(open+1,AdventureMaps.IDS.size())
	return open

func can_play(id: StringName) -> bool:
	return AdventureMaps.IDS.has(id) and AdventureMaps.number(id)<=int(data.unlocked_world)

func finish(collect: Dictionary) -> bool:
	var id:=StringName(collect.get("level_id",AdventureMaps.FOREST))
	if not AdventureMaps.IDS.has(id): return false
	var key:=String(id)
	data.completed[key]=true
	var seen: Array=data.stars.get(key,[])
	for s: Variant in collect.get("stars",[]):
		var star_id:=String(s)
		if not seen.has(star_id): seen.append(star_id)
	data.stars[key]=seen
	data.total_coins=mini(2147483647,int(data.total_coins)+int(collect.get("coins",0)))
	data.unlocked_world=maxi(int(data.unlocked_world),derived_unlock(data.completed))
	if id==AdventureMaps.FOREST and not data.unlocked_items.has("lantern_charm"): data.unlocked_items.append("lantern_charm")
	return persist()
