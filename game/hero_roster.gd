class_name HeroRoster
extends RefCounted

# Keep Taleen's original internal ID so old unlocks stay valid after the rename.
const DEFAULT_ID := &"toota"
const TALEEN := preload("res://resources/characters/toota.tres")
const LULU := preload("res://resources/characters/lulu.tres")
const IYAD := preload("res://resources/characters/iyad.tres")
const BIJAD := preload("res://resources/characters/bijad.tres")
const ZIYAD := preload("res://resources/characters/ziyad.tres")
const JAWAD := preload("res://resources/characters/jawad.tres")
const YAZAN := preload("res://resources/characters/yazan.tres")
const JOJO := preload("res://resources/characters/jojo.tres")
const JOURI := preload("res://resources/characters/jouri.tres")
const MAJOUDI := preload("res://resources/characters/majoudi.tres")
const PROFILES: Array[HeroProfile] = [TALEEN, LULU, IYAD, BIJAD, ZIYAD, JAWAD, YAZAN, JOJO, JOURI, MAJOUDI]

static func find_profile(id: StringName) -> HeroProfile:
	for profile: HeroProfile in PROFILES:
		if profile.character_id == id: return profile
	return TALEEN
