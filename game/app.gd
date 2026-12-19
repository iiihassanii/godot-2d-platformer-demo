extends Node

const FOREST := preload("res://scenes/levels/forest.tscn")
const ARABIC_FONT := preload("res://art/NotoSansArabic-Bold.ttf")
const COVER := preload("res://art/forest_cover.webp")
const LOGO := preload("res://art/icon.svg")
const TITLE_FONT := preload("res://art/Fraunces.ttf")
const TEXT_FONT := preload("res://art/Nunito.ttf")
const CREAM := Color("fff1da")
const LILAC := Color("ded1e8")
const GOLD := Color("ffdba1")
const INK := Color("282038")
var ui: Control
var active: AdventureForest
var touch: AdventureTouch
var page: StringName
var last_page: StringName
var notice_label: Label
var count_label: Label
var notice_tween: Tween
var result: Dictionary
var map_id := AdventureMaps.FOREST
var music_on := true
var sfx_on := true
var storage_ok := true
const MAX_CARDS_PER_PAGE := 6
var roster_page := 0
var world_page := 0
const WORLDS_PER_PAGE := 3

func _ready() -> void:
	process_mode=Node.PROCESS_MODE_ALWAYS
	music_on=Progress.data.music; sfx_on=Progress.data.sfx; Soundscape.set_music(music_on)
	var layer:=CanvasLayer.new(); layer.layer=8; add_child(layer)
	ui=Control.new(); layer.add_child(ui); ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); ui.mouse_filter=Control.MOUSE_FILTER_IGNORE
	show_page(&"splash")
	create_tween().tween_callback(func():
		if page==&"splash": show_page(&"home")
	).set_delay(0.78)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_ESCAPE:
		match page:
			&"game": show_page(&"pause")
			&"pause": show_page(&"game")
			&"settings": show_page(last_page)
			&"world", &"character": show_page(&"home")
			&"level": show_page(&"world")

func _notification(what: int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_instance_valid(touch):
		touch.clear()
		if is_instance_valid(active): active.player.clear_touch()
		if page==&"game": show_page(&"pause")

func _wipe() -> void:
	if notice_tween and notice_tween.is_valid(): notice_tween.kill()
	if is_instance_valid(touch): touch.clear()
	if is_instance_valid(active): active.player.clear_touch()
	for n: Node in ui.get_children(): ui.remove_child(n); n.queue_free()
	ui.mouse_filter=Control.MOUSE_FILTER_IGNORE

func show_page(id: StringName) -> void:
	if id==&"character" and page!=&"character":
		roster_page=floori(float(HeroRoster.PROFILES.find(Progress.selected_hero()))/roster_capacity())
	_wipe(); page=id
	get_tree().paused=id in [&"pause",&"complete"] or (id==&"settings" and last_page==&"pause")
	match id:
		&"splash", &"home", &"world", &"level": _book(id)
		&"character": _characters()
		&"game": _hud()
		&"pause", &"complete", &"settings": _panel(id)
	if id!=&"game":
		ui.modulate.a=0.0
		var fade:=create_tween(); fade.tween_property(ui,"modulate:a",1.0,0.21); fade.tween_callback(Events.transition_finished.emit)
	else: ui.modulate.a=1

func _background(is_menu: bool, art: Texture2D=COVER) -> void:
	if is_menu:
		var tx:=TextureRect.new(); tx.texture=art; tx.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; tx.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED; tx.mouse_filter=Control.MOUSE_FILTER_IGNORE
		ui.add_child(tx); tx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var wash:=ColorRect.new(); wash.color=Color(0.08,0.05,0.15,0.28 if is_menu else 0.66); wash.mouse_filter=Control.MOUSE_FILTER_IGNORE
	ui.add_child(wash); wash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _book(id: StringName) -> void:
	_background(true,AdventureMaps.cover(map_id) if id==&"level" else COVER)
	var body:=VBoxContainer.new(); body.add_theme_constant_override("separation",13); ui.add_child(body)
	body.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT); body.position.x=76
	var h:=470 if id==&"home" else 368
	body.offset_top=-h*0.5
	var hero_anchor:=Control.new(); hero_anchor.mouse_filter=Control.MOUSE_FILTER_IGNORE; ui.add_child(hero_anchor)
	hero_anchor.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT); hero_anchor.position-=Vector2(245,83)
	if id==&"home":
		var hero:=Progress.selected_hero().puppet_scene.instantiate() as StoryPuppet; hero.base_scale=3.45; hero.pose=&"idle"; hero_anchor.add_child(hero)
	if id==&"splash":
		var mark:=TextureRect.new(); mark.texture=LOGO; mark.custom_minimum_size=Vector2(86,86); mark.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; mark.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT; body.add_child(mark)
		body.add_child(_label("Family Magical\nAdventure",54,true)); body.add_child(_label("A little wonder goes a long way.",22));
	elif id==&"home":
		body.add_child(_label("✦   A  F A M I L Y   S T O R Y B O O K",18,false,GOLD))
		body.add_child(_label("Family Magical\nAdventure",62,true)); body.add_child(_label("Follow %s into the Enchanted Forest."%Progress.selected_hero().display_name,21))
		var play:=_button("Play",func(): show_page(&"world"),true,Vector2(340,62)); play.name="Play"; body.add_child(play)
		var row:=HBoxContainer.new(); row.add_theme_constant_override("separation",10); body.add_child(row)
		var characters:=_button("Choose character",func(): show_page(&"character"),false,Vector2(198,52)); characters.name="ChooseCharacter"; row.add_child(characters)
		row.add_child(_button("Settings",func(): _settings(&"home"),false,Vector2(162,48)))
		var snd := _button("Music: %s"%("On" if music_on else "Off"), func(): _toggle_music(); show_page(&"home"),false,Vector2(0,44)); body.add_child(snd)
	elif id==&"world":
		body.offset_top=-241
		body.add_child(_label("✦   T H E   A D V E N T U R E   M A P",18,false,GOLD)); body.add_child(_label("Choose a world",55,true))
		var first:=world_page*WORLDS_PER_PAGE
		for i in range(first,mini(first+WORLDS_PER_PAGE,AdventureMaps.IDS.size())):
			var id_in_list: StringName=AdventureMaps.IDS[i]
			var can_play:=Progress.can_play(id_in_list)
			var title:=String(AdventureMaps.WORLDS[id_in_list])
			var status: String="  ✓" if Progress.data.completed.get(String(id_in_list),false) else "  ›"
			var card:=_button("%02d   %s%s"%[AdventureMaps.number(id_in_list),title,status if can_play else "  ·  Locked"],_pick_map.bind(id_in_list),can_play,Vector2(442,58))
			card.name=AdventureMaps.BUTTONS[id_in_list]; card.disabled=not can_play; body.add_child(card)
		body.add_child(_label("Restore each world to open the next one.",18,false,LILAC))
		if AdventureMaps.IDS.size()>WORLDS_PER_PAGE:
			var nav:=HBoxContainer.new(); nav.add_theme_constant_override("separation",8); body.add_child(nav)
			var prev:=_button("‹  Previous",_world_page.bind(-1),false,Vector2(142,43)); prev.name="PreviousWorlds"; prev.disabled=world_page==0; nav.add_child(prev)
			nav.add_child(_label("%d / %d" % [world_page+1,ceili(float(AdventureMaps.IDS.size())/WORLDS_PER_PAGE)],18,false,LILAC))
			var next:=_button("Next  ›",_world_page.bind(1),false,Vector2(142,43)); next.name="NextWorlds"; next.disabled=first+WORLDS_PER_PAGE>=AdventureMaps.IDS.size(); nav.add_child(next)
		body.add_child(_button("‹  Main menu",func(): show_page(&"home"),false,Vector2(220,44)))
	elif id==&"level":
		body.offset_top=-205
		body.add_child(_label("✦   WORLD %02d   /   %s"%[AdventureMaps.number(map_id),String(AdventureMaps.WORLDS[map_id]).to_upper()],18,false,GOLD))
		body.add_child(_label(AdventureMaps.TITLES[map_id],55,true)); body.add_child(_label(AdventureMaps.DESCRIPTIONS[map_id],21))
		body.add_child(_label("Playing as %s"%Progress.selected_hero().display_name,18,false,GOLD)); body.add_child(_label(_progress_text(),18,false,LILAC))
		var start:=_button("Start level   ›",_start_game,true,Vector2(360,60)); start.name="StartLevel"; body.add_child(start); body.add_child(_button("‹  Worlds",func(): show_page(&"world")))

func _world_page(step: int) -> void:
	world_page=clampi(world_page+step,0,ceili(float(AdventureMaps.IDS.size())/WORLDS_PER_PAGE)-1)
	show_page(&"world")

func _pick_map(id: StringName) -> void:
	if Progress.can_play(id):
		map_id=id; world_page=(AdventureMaps.number(id)-1)/WORLDS_PER_PAGE; show_page(&"level")

func _characters(save_failed := false) -> void:
	_background(true)
	var center:=CenterContainer.new()
	center.mouse_filter=Control.MOUSE_FILTER_IGNORE
	ui.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var co:=VBoxContainer.new(); co.add_theme_constant_override("separation",9); center.add_child(co)
	_center_label(co,"✦   T H E   F A M I L Y",17,false,GOLD)
	_center_label(co,"Choose your character",45,true,CREAM)
	var active_hero:=Progress.selected_hero()
	_center_label(co,"Couldn't save the choice. Try again." if save_failed else "Choose who will explore the six worlds.",21,false,LILAC)
	var row:=HBoxContainer.new(); row.alignment=BoxContainer.ALIGNMENT_CENTER; row.add_theme_constant_override("separation",12); co.add_child(row)
	var initial_focus: Button
	var total_pages:=ceili(float(HeroRoster.PROFILES.size())/roster_capacity())
	var card_width:=minf(240.0, 1068.0/roster_capacity()-12.0)
	var start:=roster_page*roster_capacity()
	for index in range(start,mini(start+roster_capacity(),HeroRoster.PROFILES.size())):
		var profile:=HeroRoster.PROFILES[index]
		var selected:=profile==active_hero
		var card:=PanelContainer.new(); card.custom_minimum_size=Vector2(card_width,0); row.add_child(card)
		var frame:=ForestTerrain.surface(Color("332541") if selected else Color("292337"),GOLD if selected else Color("94799a"),23)
		frame.set_border_width_all(2 if selected else 1)
		frame.content_margin_left=9; frame.content_margin_right=9; frame.content_margin_top=13; frame.content_margin_bottom=13
		card.add_theme_stylebox_override("panel",frame)
		var col:=VBoxContainer.new(); col.add_theme_constant_override("separation",5); card.add_child(col)
		var art:=TextureRect.new(); art.texture=profile.portrait; art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED; art.custom_minimum_size=Vector2(0,165 if total_pages>1 else 184); art.mouse_filter=Control.MOUSE_FILTER_IGNORE; col.add_child(art)
		var name_tag:=_center_label(col,profile.name_ar,29,false,CREAM)
		name_tag.add_theme_font_override("font",ARABIC_FONT); name_tag.language="ar"; name_tag.text_direction=Control.TEXT_DIRECTION_RTL
		_center_label(col,profile.display_name,19,false,GOLD if selected else LILAC)
		var choose:=_button("Selected ✓" if selected else "Select %s"%profile.display_name,_pick_character.bind(profile),selected,Vector2(card_width-21,55))
		choose.add_theme_font_size_override("font_size",20)
		choose.name=profile.display_name+"Choice"
		col.add_child(choose)
		if selected or not is_instance_valid(initial_focus): initial_focus=choose
	if total_pages>1:
		var nav:=HBoxContainer.new(); nav.alignment=BoxContainer.ALIGNMENT_CENTER; co.add_child(nav)
		var prev:=_button("‹  Previous",_turn_roster_page.bind(-1),false,Vector2(144,46)); prev.name="PreviousCharacters"; prev.disabled=roster_page==0; nav.add_child(prev)
		var next:=_button("Next  ›",_turn_roster_page.bind(1),false,Vector2(144,46)); next.name="NextCharacters"; next.disabled=roster_page+1==total_pages; nav.add_child(next)
		_center_label(nav,"  %d / %d  " % [roster_page+1,total_pages],18,false,LILAC)
		nav.move_child(next,2)
	var footer:=HBoxContainer.new(); footer.alignment=BoxContainer.ALIGNMENT_CENTER; footer.add_theme_constant_override("separation",12); co.add_child(footer)
	footer.add_child(_button("‹  Main menu",func(): show_page(&"home"),false,Vector2(180,51)))
	var proceed:=_button("Continue  ›",func(): show_page(&"world"),true,Vector2(198,51)); proceed.name="ContinueFromCharacters"; footer.add_child(proceed)
	if is_instance_valid(initial_focus): initial_focus.grab_focus()

func roster_capacity() -> int:
	var count := HeroRoster.PROFILES.size()
	var pages := maxi(1,ceili(float(count)/MAX_CARDS_PER_PAGE))
	return maxi(1,ceili(float(count)/pages))

func _turn_roster_page(step: int) -> void:
	roster_page=clampi(roster_page+step,0,ceili(float(HeroRoster.PROFILES.size())/roster_capacity())-1)
	show_page(&"character")

func _center_label(parent: Control, txt: String, px: int, serif: bool, ink: Color) -> Label:
	var label:=_label(txt,px,serif,ink); label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; parent.add_child(label); return label

func _pick_character(profile: HeroProfile) -> void:
	var okay:=Progress.select_hero(profile)
	if okay: show_page(&"character")
	else:
		_wipe(); _characters(true)

func _panel(id: StringName) -> void:
	_background(id==&"settings" and last_page!=&"pause")
	var center:=CenterContainer.new(); center.mouse_filter=Control.MOUSE_FILTER_IGNORE; ui.add_child(center); center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel:=PanelContainer.new(); panel.custom_minimum_size.x=493; center.add_child(panel)
	var box:=ForestTerrain.surface(Color("2d233b"),Color("8d7295"),29); box.content_margin_left=38; box.content_margin_right=38; box.content_margin_top=30; box.content_margin_bottom=30
	panel.add_theme_stylebox_override("panel",box)
	var col:=VBoxContainer.new(); col.add_theme_constant_override("separation",13); panel.add_child(col)
	if id==&"pause":
		col.add_child(_label("✦   T A K E   A   B R E A T H",16,false,GOLD)); col.add_child(_label("Paused",54,true))
		col.add_child(_button("Resume",func(): show_page(&"game"),true)); col.add_child(_button("Settings",func(): _settings(&"pause"))); col.add_child(_button("Restart level",_start_game)); col.add_child(_button("Main menu",_home))
	elif id==&"complete":
		var finale:=map_id==AdventureMaps.CASTLE
		col.add_child(_label("✦   T H E   S T A R L I G H T   R E T U R N S   ✦" if finale else "✦   T H E   F O R E S T   S H I N E S   A G A I N",15,false,GOLD))
		var heading:=_label("Adventure complete!" if finale else "Level complete!",52,true)
		heading.name="CompletionHeading"; col.add_child(heading)
		if finale: col.add_child(_label("All six worlds are shining again.",22,false,LILAC))
		col.add_child(_label("%d coins  ·  %d / 3 stars  ·  %d / 3 crystals"%[result.get("coins",0),result.get("stars",[]).size(),result.get("crystals",0)],21))
		if not storage_ok: col.add_child(_label("Progress could not be saved on this device.",17,false,GOLD))
		var next_id:=AdventureMaps.next(map_id)
		if storage_ok and next_id!=&"" and Progress.can_play(next_id):
			var onward:=_button("Next world  ›",func(): _clear_level(); _pick_map(next_id),true); onward.name="NextWorld"; col.add_child(onward)
		var worlds:=_button("World map",_worlds,next_id==&""); worlds.name="WorldMap"; col.add_child(worlds)
		col.add_child(_button("Play again",_start_game)); col.add_child(_button("Main menu",_home))
	else:
		col.add_child(_label("✦   M A K E   I T   Y O U R S",16,false,GOLD)); col.add_child(_label("Settings",54,true)); col.add_child(_button("Music: %s"%("On" if music_on else "Off"),func(): _toggle_music(); show_page(&"settings"),true)); col.add_child(_button("Sound effects: %s"%("On" if sfx_on else "Off"),func(): _toggle_sfx(); show_page(&"settings")))
		col.add_child(_label("Keyboard: A / D or arrows  ·  Space: jump\nEsc: pause  ·  Touch: use the on-screen buttons",17,false,LILAC)); col.add_child(_button("‹  Back",func(): show_page(last_page)))

func _hud() -> void:
	if not is_instance_valid(active): return
	touch=AdventureTouch.new(); ui.add_child(touch)
	var player := active.player
	touch.move_axis.connect(func(v: float):
		if is_instance_valid(player) and player.is_inside_tree(): player.mobile_axis=v
	)
	touch.jump.connect(player.push_jump)
	var strip:=PanelContainer.new(); ui.add_child(strip); strip.position=Vector2(23,22)
	var box:=ForestTerrain.surface(Color(0.10,0.11,0.18,0.90),Color("7d7292"),21); box.content_margin_left=18; box.content_margin_right=18; box.content_margin_top=10; box.content_margin_bottom=10
	strip.add_theme_stylebox_override("panel",box)
	count_label=_label("",20,false,GOLD); strip.add_child(count_label)
	_refresh(active.coins,active.stars.size(),active.crystals,active.has_key)
	var p:=_button("Ⅱ",func(): show_page(&"pause"),false,Vector2(68,56)); ui.add_child(p); p.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT); p.position-=Vector2(88,-21)
	notice_label=_label("",21,false,CREAM); notice_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; notice_label.mouse_filter=Control.MOUSE_FILTER_IGNORE; ui.add_child(notice_label)
	notice_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); notice_label.offset_left=-380; notice_label.offset_right=380; notice_label.offset_top=90
	if active.player.position.x<225: _notice(AdventureMaps.HINTS[map_id])

func _notice(text: String) -> void:
	if page!=&"game" or not is_instance_valid(notice_label): return
	if notice_tween and notice_tween.is_valid(): notice_tween.kill()
	notice_label.text=text; notice_label.modulate.a=1; notice_label.add_theme_color_override("font_outline_color",Color("25203c")); notice_label.add_theme_constant_override("outline_size",8)
	notice_tween=create_tween(); notice_tween.tween_property(notice_label,"modulate:a",0,0.44).set_delay(3.1)

func _refresh(c: int,s: int,r: int,k: bool) -> void:
	if page==&"game" and is_instance_valid(count_label): count_label.text="COINS %02d     STARS %d / 3     CRYSTALS %d / 3%s"%[c,s,r,"     KEY ✓" if k else ""]

func _settings(from: StringName) -> void:
	last_page=from; show_page(&"settings")

func _start_game() -> void:
	if not Progress.can_play(map_id): return
	_clear_level(); active=FOREST.instantiate() as AdventureForest; active.process_mode=Node.PROCESS_MODE_PAUSABLE; active.map_id=map_id
	(active.get_node("Player") as AdventurePlayer).profile=Progress.selected_hero()
	add_child(active)
	active.counts_changed.connect(_refresh); active.notice.connect(_notice); active.completed.connect(_level_complete); active.sound.connect(_sound)
	show_page(&"game")

func _clear_level() -> void:
	_wipe()
	if is_instance_valid(active): remove_child(active); active.queue_free(); active=null

func _level_complete(outcome: Dictionary) -> void:
	result=outcome
	storage_ok=Progress.finish(outcome)
	Events.trail_restored.emit()
	create_tween().tween_callback(func():
		if is_instance_valid(active) and active.complete: show_page(&"complete")
	).set_delay(0.74)

func _home() -> void:
	_clear_level(); show_page(&"home")

func _worlds() -> void:
	_clear_level(); show_page(&"world")

func _label(txt: String, px: int, serif:=false, ink:=CREAM) -> Label:
	var l:=Label.new(); l.text=txt; l.add_theme_font_override("font",TITLE_FONT if serif else TEXT_FONT); l.add_theme_font_size_override("font_size",px); l.add_theme_color_override("font_color",ink); return l

func _button(txt: String, act: Callable, primary:=false, minimum:=Vector2(330,50)) -> Button:
	var b:=Button.new(); b.text=txt; b.custom_minimum_size=minimum
	b.add_theme_font_override("font",TEXT_FONT); b.add_theme_font_size_override("font_size",22)
	for name: String in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]: b.add_theme_color_override(name,INK if primary else CREAM)
	b.add_theme_stylebox_override("normal",ForestTerrain.surface(Color("f5c28d") if primary else Color("483756"),Color("fff0b7") if primary else Color("897091"),17))
	b.add_theme_stylebox_override("hover",ForestTerrain.surface(Color("ffdaa2") if primary else Color("5c466d"),Color("fff2c9"),17))
	b.add_theme_stylebox_override("disabled",ForestTerrain.surface(Color("292438"),Color("67607c"),17))
	b.add_theme_color_override("font_disabled_color",Color("cfc2db"))
	b.add_theme_stylebox_override("pressed",ForestTerrain.surface(Color("dfa779") if primary else Color("392943"),Color("eccaab"),17))
	var f:=ForestTerrain.surface(Color(0,0,0,0),Color("ffda9d"),17); f.set_expand_margin_all(3); b.add_theme_stylebox_override("focus",f)
	b.pressed.connect(func(): _sound(&"button"); act.call()); return b

func _progress_text() -> String:
	var key:=String(map_id)
	var count: int=Progress.data.stars.get(key,[]).size()
	return "Restored  ·  %d / 3 saved stars  ·  %d lifetime coins"%[count,Progress.data.total_coins] if Progress.data.completed.get(key,false) else "3 crystals + gate key  ·  3 optional stars"
func _toggle_music() -> void:
	music_on=not music_on; Progress.data.music=music_on; Soundscape.set_music(music_on); storage_ok=Progress.persist()
func _toggle_sfx() -> void:
	sfx_on=not sfx_on; Progress.data.sfx=sfx_on; storage_ok=Progress.persist()
func _sound(cue: StringName) -> void:
	Soundscape.cue(cue)
