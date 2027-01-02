extends Node2D

const CAP = 4
const LAST = 100
const CHAPTERS = ["Learn", "Mix", "Deep", "Expert", "Master"]
const REWARD = 25
const AD_COINS = 50
const SHAPES = [["Classic", 0], ["Test tube", 100], ["Flask", 200], ["Potion", 300]]
const BACKS = {"Night": [0, "3b2a7a", "10132e"], "Ocean": [100, "1c7ed6", "062a4f"], "Sunset": [200, "e8590c", "3b0d4a"], "Forest": [300, "2b8a3e", "0b2416"]}
const SLOT = 60.0
const WIDTH = 74.0
const SAVE = "user://save.cfg"
const COLORS = [Color("ff5d6c"), Color("4dabf7"), Color("ffd43b"), Color("51cf66"), Color("b197fc"), Color("ff922b"), Color("f783ac"), Color("22d3c5"), Color("a0673c"), Color("ced4da")]

var level = 1
var unlocked = 1
var stars = {}
var page = 0
var squeeze = 1.0
var earned = 0
var levels_button
var card
var win_t = 0.0
var cheer
var home_bg = preload("res://assets/home/bg.jpg")
var logo = preload("res://assets/home/logo.png")
var tube_art = preload("res://assets/home/tubes.png")
var tagline = preload("res://assets/home/tagline.png")
var home = {}
var font_bold = preload("res://fonts/Nunito-Bold.ttf")
var font_main = preload("res://fonts/Nunito-ExtraBold.ttf")
var font_black = preload("res://fonts/Nunito-Black.ttf")
var arrow_left = preload("res://assets/levels/arrow_left.png")
var arrow_right = preload("res://assets/levels/arrow_right.png")
var title_levels = preload("res://assets/levels/title_banner.png")
var ribbon = preload("res://assets/levels/ribbon.png")
var back_art = preload("res://assets/levels/btn_back.png")
var menu_t = 0.0
var lake = preload("res://assets/home/bg.jpg")
var tools = []
var pause_button
var undos_left = 3
var hints_left = 3
var hint_to = -1
var tubes = []
var start = []
var history = []
var selected = -1
var extra_used = false
var won = false
var screen = "menu"
var coins = 0
var owned = ["Classic", "Night"]
var ads = {}
var shape = "Classic"
var back = "Night"
var tab = 0
var ad_playing = false
var shop_nodes = []
var shop_previews = []
var coin_label
var shop_button
var menu_button
var sound_on = true
var vibrate_on = true
var last_gift = ""
var last_ad = ""  # date the +50 coins ad was last used
var total_moves = 0
var moves = 0
var popup
var daily_button
var settings_button
var help_button
var busy = false
var src = -1
var dst = -1
var amount = 0
var fly = 0.0
var shake = 0.0
var shake_tube = -1
var lifts = {}
var confetti = []
var bubbles = []
var bubble_wait = 0.0
var clock = 0.0
var nodes = 0
var buttons = []
var title
var next_button
var play_button
var player
var water

func _ready():
	get_window().content_scale_size = Vector2i(720, 720)
	var cfg = ConfigFile.new()
	if cfg.load(SAVE) == OK:
		unlocked = mini(cfg.get_value("game", "level", 1), LAST)
		level = unlocked
		stars = cfg.get_value("game", "stars", {})
		coins = cfg.get_value("game", "coins", 0)
		owned = cfg.get_value("game", "owned", owned)
		ads = cfg.get_value("game", "ads", {})
		shape = cfg.get_value("game", "shape", shape)
		back = cfg.get_value("game", "back", back)
		sound_on = cfg.get_value("game", "sound", true)
		vibrate_on = cfg.get_value("game", "vibrate", true)
		last_gift = cfg.get_value("game", "gift", "")
		last_ad = cfg.get_value("game", "ad_day", "")
		total_moves = cfg.get_value("game", "moves", 0)
	ThemeDB.fallback_font = font_main
	title = Label.new()
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 44)
	title.add_theme_color_override("font_outline_color", Color("2b1d5c"))
	title.add_theme_constant_override("outline_size", 12)
	add_child(title)
	for item in [["Undo", undo, "4dabf7"], ["Restart", restart, "ff922b"], ["+ Tube", ask_extra, "b197fc"]]:
		buttons.append(make_button(item[0], item[1], Color(item[2])))
	coin_label = Label.new()
	coin_label.add_theme_font_size_override("font_size", 30)
	coin_label.add_theme_color_override("font_color", Color("ffe066"))
	coin_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(coin_label)
	shop_button = make_button("Shop", open_screen.bind("shop"), Color("f08c00"), Vector2(250, 74))
	menu_button = make_button("Menu", open_screen.bind("menu"), Color("5f3dc4"), Vector2(130, 64))
	daily_button = make_button("Daily Gift", claim_gift, Color("e64980"), Vector2(250, 74))
	settings_button = make_button("Settings", open_settings, Color("5f3dc4"), Vector2(250, 74))
	help_button = make_button("How to Play", open_help, Color("1c7ed6"), Vector2(250, 74))
	levels_button = make_button("Level Select", open_levels, Color("0c8599"), Vector2(520, 70))
	next_button = make_button("Next level", next_level, Color("37b24d"))
	play_button = make_button("Play", play, Color("2f9e44"), Vector2(520, 100))
	player = AudioStreamPlayer.new()
	add_child(player)
	water = AudioStreamPlayer.new()
	add_child(water)
	cheer = AudioStreamPlayer.new()
	add_child(cheer)
	for item in [["undo", undo], ["pause_btn", open_pause], ["extra", ask_extra], ["hint", hint]]:
		tools.append(picture_button(load("res://assets/game/%s.png" % item[0]), item[1]))
	pause_button = picture_button(back_art, open_screen.bind("menu"))
	for item in [["coins", coin_bar], ["gift", claim_gift], ["play", play], ["btn_levels", open_levels], ["btn_shop", open_screen.bind("shop")], ["btn_settings", open_settings], ["btn_help", open_help]]:
		home[item[0]] = picture_button(load("res://assets/home/%s.png" % item[0]), item[1])
	card = Node2D.new()
	card.draw.connect(draw_card)
	add_child(card)
	get_viewport().size_changed.connect(layout)
	new_level()

func make_button(text, action, colour, size = Vector2(190, 74)):
	var b = Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.size = size
	b.pivot_offset = size / 2
	b.add_theme_font_size_override("font_size", 28)
	for state in ["normal", "hover", "pressed", "disabled"]:
		var box = StyleBoxFlat.new()
		box.bg_color = Color("5c5f77") if state == "disabled" else colour
		box.set_corner_radius_all(28)
		box.border_width_bottom = 3 if state == "pressed" else 8
		box.border_color = box.bg_color.darkened(0.35)
		box.shadow_color = Color(0, 0, 0, 0.35)
		box.shadow_size = 8
		box.shadow_offset = Vector2(0, 6)
		b.add_theme_stylebox_override(state, box)
	b.button_down.connect(bounce.bind(b))
	b.pressed.connect(action)
	add_child(b)
	return b

func picture_button(picture, action):
	var b = TextureButton.new()
	b.texture_normal = picture
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_SCALE
	b.button_down.connect(bounce.bind(b))
	b.pressed.connect(action)
	add_child(b)
	return b

# Scale for the home screen, and the spare height on tall phones.
func home_unit():
	var s = get_viewport_rect().size
	return minf(s.x / 720.0, s.y / 1280.0)

func home_rect(picture, x, y, width, shift = 0.0):
	var s = get_viewport_rect().size
	var u = home_unit()
	var extra = s.y - 1280.0 * u
	var size = Vector2(width, width * picture.get_height() / picture.get_width()) * u
	return Rect2(Vector2(s.x / 2 + (x - 360) * u, y * u + extra * shift), size)

func coin_bar():
	if busy or won:
		return
	if screen == "menu":
		open_screen("shop")
	else:
		coin_ad()

var pause_layer

func close_pause():
	if pause_layer:
		pause_layer.queue_free()
		pause_layer = null

# Pause popup; "quit" shows the are-you-sure question instead.
func open_pause(quit = false):
	if busy or won or ad_playing:
		return
	close_pause()
	var s = get_viewport_rect().size
	pause_layer = ColorRect.new()
	pause_layer.color = Color(0, 0.03, 0.12, 0.7)
	pause_layer.size = s
	pause_layer.z_index = 20
	add_child(pause_layer)
	var panel = art("quit_panel" if quit else "pause_panel")
	var u = s.x * 0.82 / panel.get_width()
	var origin = (s - panel.get_size() * u) / 2
	var back_panel = TextureRect.new()
	back_panel.texture = panel
	back_panel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	back_panel.position = origin
	back_panel.size = panel.get_size() * u
	pause_layer.add_child(back_panel)
	var k = u * panel.get_width() / 967.0  # mockup pixels to screen
	var add = func(name, action, y):
		var b = picture_button(art(name), action)
		b.reparent(pause_layer)
		b.position = origin + Vector2(161, y - 122) * k
		b.size = Vector2(641, b.texture_normal.get_height() * 641.0 / b.texture_normal.get_width()) * k
		b.pivot_offset = b.size / 2
		return b
	var label = func(text, rect, size):
		var l = Label.new()
		l.text = text
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.add_theme_font_override("font", font_black)
		l.add_theme_font_size_override("font_size", int(size * k))
		l.add_theme_color_override("font_color", Color.WHITE)
		l.add_theme_color_override("font_outline_color", Color("5a2a08"))
		l.add_theme_constant_override("outline_size", int(16 * k))
		pause_layer.add_child(l)
		l.position = rect.position
		l.size = rect.size
	if quit:
		label.call("Are you sure\nyou want to quit?", Rect2(origin + Vector2(80, 270) * k, Vector2(807, 240) * k), 66)
		var no = add.call("green", close_pause, 630)
		var yes = add.call("red", quit_game, 850)
		for item in [[no, "No, keep playing"], [yes, "Yes, quit"]]:
			item[0].stretch_mode = TextureButton.STRETCH_SCALE
			item[0].size = Vector2(641, 170) * k
			label.call(item[1], Rect2(item[0].position, item[0].size), 58)
	else:
		add.call("pause_resume", close_pause, 370)
		add.call("pause_again", pause_restart, 610)
		add.call("pause_exit", open_pause.bind(true), 850)

func pause_restart():
	close_pause()
	restart()

func quit_game():
	close_pause()
	open_screen("menu")

func home_place(name, x, y, width, shift = 0.0):
	var b = home[name]
	var rect = home_rect(b.texture_normal, x, y, width, shift)
	b.position = rect.position
	b.size = rect.size
	b.pivot_offset = rect.size / 2

func bounce(node):
	node.scale = Vector2(0.85, 0.85)
	create_tween().tween_property(node, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func layout():
	var s = get_viewport_rect().size
	var game = screen == "game"
	title.position = Vector2(0, maxf(55.0, s.y * 0.08) if screen == "menu" else 18.0)
	title.add_theme_font_size_override("font_size", 82 if screen == "menu" else 44)
	title.add_theme_color_override("font_color", Color("ffd43b") if screen == "menu" else Color.WHITE)
	title.size = Vector2(s.x, 60)
	if screen == "menu":
		title.text = "COLOUR SORT"
	elif screen == "shop":
		title.text = "Shop"
	elif screen == "levels":
		title.text = "Chapter %d: %s" % [page + 1, CHAPTERS[page]]
	else:
		title.text = "Level %d complete!  +%d" % [level, earned] if won else ("HARD " if level % 10 == 0 else "") + "Level %d   Moves %d" % [level, moves]
	coin_label.text = "Coins: %d" % coins
	coin_label.position = Vector2(s.x - 260, 10 if screen == "menu" else 85)
	coin_label.size = Vector2(240, 40)
	for i in buttons.size():
		buttons[i].position = Vector2(s.x / 2 - 305 + i * 210, s.y - 90)
		buttons[i].visible = game and not won
	menu_button.position = Vector2(20, 75)
	menu_button.visible = game and not won
	next_button.position = Vector2(s.x / 2 - 95, s.y - 190)
	next_button.visible = false
	var top = minf(s.y * 0.55, s.y - 390)
	levels_button.position = Vector2(s.x / 2 - 260, top + 304)
	levels_button.visible = screen == "menu"
	play_button.position = Vector2(s.x / 2 - 260, top)
	play_button.text = "PLAY  -  Level %d" % unlocked
	var grid = [daily_button, shop_button, settings_button, help_button]
	for i in 4:
		grid[i].position = Vector2(s.x / 2 - 260 + (i % 2) * 270, top + 120 + int(i / 2) * 92)
		grid[i].visible = screen == "menu"
	play_button.visible = screen == "menu"
	daily_button.disabled = last_gift == Time.get_date_string_from_system()
	daily_button.text = "Come tomorrow" if daily_button.disabled else "Daily Gift +50"
	for b in buttons + [menu_button, play_button, shop_button, daily_button, settings_button, help_button, levels_button]:
		b.visible = false
	var in_game = screen == "game"
	title.visible = false
	coin_label.visible = false
	var u = s.x / 1024.0
	var slot = s.x / 4.0
	var k = slot * 0.95 / 268.0  # 268 = widest button art
	for i in 4:
		var tex = tools[i].texture_normal.get_size()
		tools[i].size = tex * k
		tools[i].pivot_offset = tools[i].size / 2
		tools[i].position = Vector2(slot * (i + 0.5) - tex.x * k / 2, s.y - (26 + [218, 214, 227, 223][i]) * k)  # line up the bottom edges
		tools[i].visible = in_game and not won
	tools[2].modulate = Color(0.5, 0.5, 0.5) if extra_used else Color.WHITE
	pause_button.position = Vector2(42, 24) * u
	pause_button.size = Vector2(160, 113) * u
	pause_button.pivot_offset = pause_button.size / 2
	pause_button.visible = false
	home_place("coins", 14, 30, 300)
	home_place("gift", 456, 20, 250)
	home_place("play", 130, 735, 460, 0.55)
	var row = ["btn_levels", "btn_shop", "btn_settings", "btn_help"]
	for i in 4:
		home_place(row[i], 12 + i * 176, 960, 168, 0.8)
	for b in home.values():
		b.visible = screen == "menu"
	build_shop()
	home["coins"].visible = screen in ["menu", "shop"] or (in_game and not won)
	if screen != "menu":
		home["coins"].scale = Vector2.ONE
		home["coins"].modulate = Color.WHITE
	build_levels()

func play():
	if level != unlocked:
		start_level(unlocked)
	open_screen("game")
	beep(660)

func open_screen(name):
	if busy or ad_playing:
		return
	if name == "menu" and screen != "menu":
		menu_t = 0.0
	screen = name
	selected = -1
	confetti = []
	bubbles = []
	layout()

func save_game():
	var cfg = ConfigFile.new()
	for item in [["level", unlocked], ["stars", stars], ["coins", coins], ["owned", owned], ["ads", ads], ["shape", shape], ["back", back], ["sound", sound_on], ["vibrate", vibrate_on], ["gift", last_gift], ["ad_day", last_ad], ["moves", total_moves]]:
		cfg.set_value("game", item[0], item[1])
	cfg.save(SAVE)

func claim_gift():
	var today = Time.get_date_string_from_system()
	if last_gift == today:
		open_popup("DAILY GIFT", "Come back tomorrow for 50 more coins.", [])
		return
	last_gift = today
	coins += 50
	save_game()
	beep(990)
	burst(home["gift"].position + home["gift"].size / 2, 90)
	layout()

func open_popup(heading, body, choices):
	close_popup()
	var s = get_viewport_rect().size
	popup = ColorRect.new()
	popup.color = Color(0, 0, 0, 0.75)
	popup.size = s
	add_child(popup)
	var panel = Panel.new()
	var box = StyleBoxFlat.new()
	box.bg_color = Color("2b2562")
	box.set_corner_radius_all(36)
	box.set_border_width_all(5)
	box.border_color = Color("ffd43b")
	panel.add_theme_stylebox_override("panel", box)
	panel.position = s / 2 - Vector2(300, 300)
	panel.size = Vector2(600, 600)
	popup.add_child(panel)
	var label = Label.new()
	label.text = heading + "\n\n" + body
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 28)
	label.position = Vector2(30, 30)
	label.size = Vector2(540, 250)
	panel.add_child(label)
	choices.append(["Close", close_popup])
	for i in choices.size():
		var b = make_button(choices[i][0], choices[i][1], Color("2f9e44"), Vector2(400, 74))
		b.reparent(panel)
		b.position = Vector2(100, 580 - (choices.size() - i) * 92)

func close_popup():
	if popup:
		popup.queue_free()
		popup = null

func open_settings():
	open_screen("settings")

func toggle(what):
	if what == "sound":
		sound_on = not sound_on
	else:
		vibrate_on = not vibrate_on
	save_game()
	layout()

func open_help():
	open_screen("help")

func shop_items():
	if tab == 0:
		return SHAPES
	var list = []
	for name in BACKS:
		list.append([name, BACKS[name][0]])
	return list

func shop_add(node):
	shop_nodes.append(node)

# Shop and help are laid out in the mockup's 949x1658 space, then scaled to fit.
func mock(x, y, shift = 0.0):
	var s = get_viewport_rect().size
	var u = minf(s.x / 949.0, s.y / 1658.0)
	return Vector2(s.x / 2 + (x - 474.5) * u, y * u + (s.y - 1658.0 * u) * shift)

func mock_unit():
	var s = get_viewport_rect().size
	return minf(s.x / 949.0, s.y / 1658.0)

func art(name):
	return load("res://assets/shop/%s.png" % name)

func put(node, x, y, w, h, shift = 0.0):
	node.position = mock(x, y, shift)
	node.size = Vector2(w, h) * mock_unit()
	node.pivot_offset = node.size / 2
	add_child(node)
	shop_add(node)
	return node

func image(name, x, y, w, h, shift = 0.0):
	var t = TextureRect.new()
	t.texture = art(name)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	return put(t, x, y, w, h, shift)

func art_button(name, action, x, y, w, h, shift = 0.0):
	var b = picture_button(art(name), action)
	remove_child(b)
	return put(b, x, y, w, h, shift)

func words_label(text, x, y, w, h, size, shift = 0.0, colour = Color.WHITE):
	var l = Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("font", font_black)
	l.add_theme_font_size_override("font_size", int(size * mock_unit()))
	l.add_theme_color_override("font_color", colour)
	l.add_theme_color_override("font_outline_color", Color("1d2a6b"))
	l.add_theme_constant_override("outline_size", int(11 * mock_unit()))
	return put(l, x, y, w, h, shift)

func text_button(name, text, action, x, y, w, h, size = 44, shift = 0.0, inset = 0):
	var b = art_button(name, action, x, y, w, h, shift)
	var l = words_label(text, x, y, w, h - 8, size, shift)
	l.reparent(b)
	l.position = Vector2(inset * mock_unit(), 0)
	l.size.x -= inset * mock_unit()
	return b

func row_card(y, used):
	var panel = Panel.new()
	var box = StyleBoxFlat.new()
	box.bg_color = Color("fff6dcdd")
	box.set_corner_radius_all(int(40 * mock_unit()))
	box.set_border_width_all(int((9 if used else 3) * mock_unit()))
	box.border_color = Color("ffb000") if used else Color("b9772f")
	box.shadow_color = Color(0, 0, 0, 0.25)
	box.shadow_size = int(8 * mock_unit())
	panel.add_theme_stylebox_override("panel", box)
	put(panel, 22, y, 905, 158)

func build_shop():
	for node in shop_nodes:
		node.queue_free()
	shop_nodes = []
	shop_previews = []
	if screen == "help":
		build_help()
	if screen == "settings":
		build_settings()
	if screen != "shop":
		return
	if last_gift != Time.get_date_string_from_system():
		art_button("gift", claim_gift, 600, 8, 310, 144)
	image("sign", 155, 158, 623, 200)
	text_button("tab_green" if tab == 0 else "tab_purple", "Tubes", set_tab.bind(0), 155, 374, 314, 113)
	text_button("tab_green" if tab == 1 else "tab_purple", "Backgrounds", set_tab.bind(1), 489, 374, 314, 113, 38)
	var list = shop_items()
	for i in list.size():
		var name = list[i][0]
		var y = 522.0 + i * 172
		var used = name == (shape if tab == 0 else back)
		row_card(y, used)
		if tab == 0:
			image("tube%d" % i, 40, y + 9, 120, 138)
		else:
			var swatch = ColorRect.new()
			swatch.color = Color(BACKS[name][1])
			put(swatch, 55, y + 28, 90, 100)
		words_label(name, 170, y + 38, 250, 80, 42).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		if name in owned:
			var use = text_button("grey" if used else "green", "Selected" if used else "Use", equip.bind(name), 427, y + 23, 481, 112)
			use.disabled = used
		else:
			var buy = text_button("orange", "%d" % list[i][1], buy_item.bind(name, list[i][1]), 420, y + 25, 262, 108, 42, 0.0, 70)
			if coins < list[i][1]:
				buy.modulate = Color(0.75, 0.75, 0.75)
			text_button("blue", "Ad %d/3" % ads.get(name, 0), show_rewarded_ad.bind(ad_unlock.bind(name)), 690, y + 25, 228, 108, 34, 0.0, 70)
	if last_ad != Time.get_date_string_from_system():
		art_button("watch", coin_ad, 189, 1269, 573, 136, 0.7)
	text_button("back", "Back", open_screen.bind("menu"), 295, 1443, 361, 121, 52, 0.9)

func build_help():
	image("board", 155, 135, 623, 200)
	words_label("Help", 155, 140, 623, 180, 110)
	words_label("How to play", 174, 360, 600, 80, 54)
	var steps = ["Tap a tube, then tap\nanother one to pour.", "Pour onto the same colour\nor into an empty tube.", "Fill each tube with\none colour to win."]
	for i in 3:
		var y = 480.0 + i * 235
		var card_panel = Panel.new()
		var box = StyleBoxFlat.new()
		box.bg_color = Color("2b2f86e6")
		box.set_corner_radius_all(int(36 * mock_unit()))
		box.set_border_width_all(3)
		box.border_color = Color("ffd43b")
		card_panel.add_theme_stylebox_override("panel", box)
		put(card_panel, 55, y, 839, 200)
		words_label(str(i + 1), 75, y, 80, 200, 72, 0.0, Color("ffe45c"))
		image("tube%d" % [0, 1, 3][i], 160, y + 28, 120, 142)
		words_label(steps[i], 290, y, 590, 200, 39)
	text_button("back", "Back", open_screen.bind("menu"), 295, 1443, 361, 121, 52, 0.9)

func settings_card(y, h):
	var panel = Panel.new()
	var box = StyleBoxFlat.new()
	box.bg_color = Color("2b2f86e6")
	box.set_corner_radius_all(int(36 * mock_unit()))
	box.set_border_width_all(3)
	box.border_color = Color("ffd43b")
	panel.add_theme_stylebox_override("panel", box)
	put(panel, 55, y, 839, h)

func build_settings():
	image("board", 155, 135, 623, 200)
	words_label("Settings", 155, 140, 623, 180, 100)
	var rows = [["Sound", "sound", sound_on], ["Vibration", "vibrate", vibrate_on]]
	for i in rows.size():
		var y = 440.0 + i * 210
		var on = rows[i][2]
		settings_card(y, 180)
		words_label(rows[i][0], 100, y, 380, 180, 52).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		text_button("green" if on else "grey", "On" if on else "Off", toggle.bind(rows[i][1]), 540, y + 33, 310, 114, 48)
	settings_card(880, 280)
	words_label("Your progress", 55, 900, 839, 80, 48, 0.0, Color("ffe45c"))
	words_label("Levels completed: %d of %d" % [stars.size(), LAST], 55, 990, 839, 60, 40)
	words_label("Total moves: %d" % total_moves, 55, 1060, 839, 60, 40)
	text_button("back", "Back", open_screen.bind("menu"), 295, 1443, 361, 121, 52, 0.9)

func set_tab(i):
	tab = i
	layout()

func equip(name):
	if tab == 0:
		shape = name
	else:
		back = name
	save_game()
	layout()

func buy_item(name, price):
	if name in owned:
		return
	if coins < price:
		beep(220)
		open_popup("NOT ENOUGH COINS", "You need %d more coins." % (price - coins), [])
		return
	coins -= price
	owned.append(name)
	beep(880)
	equip(name)

func ad_unlock(name):
	ads[name] = ads.get(name, 0) + 1
	if ads[name] >= 3:
		owned.append(name)
		equip(name)
	else:
		save_game()
		layout()

# The +50 coins ad works once a day.
func coin_ad():
	if last_ad == Time.get_date_string_from_system():
		open_popup("COINS", "Come back tomorrow for another 50 coins.", [])
		return
	show_rewarded_ad(ad_coins)

func ad_coins():
	last_ad = Time.get_date_string_from_system()
	coins += AD_COINS
	save_game()
	layout()

# TEST AD ONLY. Replace with your AdMob rewarded ad and call reward.call() when it is earned.
func show_rewarded_ad(reward):
	if ad_playing:
		return
	ad_playing = true
	var cover = ColorRect.new()
	cover.color = Color(0, 0, 0, 0.92)
	cover.size = get_viewport_rect().size
	add_child(cover)
	var text = Label.new()
	text.text = "Test ad... 3 seconds"
	text.add_theme_font_size_override("font_size", 36)
	text.position = cover.size / 2 - Vector2(180, 25)
	cover.add_child(text)
	await get_tree().create_timer(3.0).timeout
	cover.queue_free()
	ad_playing = false
	reward.call()

# Every 10th level is hard (one empty tube). The level after it is a breather.
func colour_count(n):
	if n % 10 == 0:
		return mini(3 + int(n / 20), 6)
	var count = 3
	for limit in [6, 13, 20, 30, 50, 70, 90]:
		if n > limit:
			count += 1
	if n > 1 and n % 10 == 1:
		count -= 1
	return count

func start_level(n):
	if busy:
		return
	level = n
	won = false
	screen = "game"
	new_level()

func open_levels():
	page = int((unlocked - 1) / 20)
	open_screen("levels")

func turn_page(step):
	page = clampi(page + step, 0, 4)
	layout()

# A spot on the 720 x 1280 level screen, moved down a little on tall phones.
func at_level(x, y, shift = 0.35):
	var s = get_viewport_rect().size
	var u = home_unit()
	return Vector2(s.x / 2 + (x - 360) * u, y * u + (s.y - 1280.0 * u) * shift)

func build_levels():
	if screen != "levels":
		return
	var u = home_unit()
	for i in 20:
		var n = page * 20 + i + 1
		var art = "locked"
		if n <= unlocked:
			art = ("red_" if n % 10 == 0 else "green_") + str(stars.get(n, 0))
		var tile = picture_button(load("res://assets/levels/tile_%s.png" % art), start_level.bind(n))
		tile.disabled = n > unlocked
		tile.size = Vector2(128, 122) * u
		tile.pivot_offset = tile.size / 2
		tile.position = at_level(86 + (i % 4) * 140, 312 + int(i / 4) * 138)
		tile.draw.connect(draw_tile.bind(tile, n))
		# Tiles pop in one after another, then the newest level pulses.
		tile.scale = Vector2.ZERO
		var tw = tile.create_tween()
		tw.tween_property(tile, "scale", Vector2.ONE, 0.3).set_delay(i * 0.02).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if n == unlocked and not stars.has(n):
			tw.tween_callback(pulse.bind(tile))
		shop_add(tile)
	for step in [-1, 1]:
		var arrow = picture_button(arrow_left if step < 0 else arrow_right, turn_page.bind(step))
		arrow.size = Vector2(66, 79) * u
		arrow.pivot_offset = arrow.size / 2
		arrow.position = at_level(360 + step * 185 - 33, 144)
		arrow.disabled = page + step < 0 or page + step > 4
		arrow.modulate.a = 0.4 if arrow.disabled else 1.0
		shop_add(arrow)
	var close = picture_button(back_art, open_screen.bind("menu"))
	close.size = Vector2(160, 113) * u
	close.pivot_offset = close.size / 2
	close.position = at_level(24, 1140, 0.9)
	shop_add(close)

func text_at(item, text, centre, size, colour = Color.WHITE, edge = Color("26315e"), font = null):
	if font == null:
		font = font_main
	var start = centre + Vector2(-200, size * 0.36)
	item.draw_string_outline(font, start, text, HORIZONTAL_ALIGNMENT_CENTER, 400, size, maxi(1, int(size / 5)), edge)
	item.draw_string(font, start, text, HORIZONTAL_ALIGNMENT_CENTER, 400, size, colour)

func pulse(tile):
	var tw = tile.create_tween().set_loops()
	tw.tween_property(tile, "scale", Vector2.ONE * 1.08, 0.5)
	tw.tween_property(tile, "scale", Vector2.ONE, 0.5)

# Only the number is written here. Stars and padlock are part of the pictures.
func draw_tile(tile, n):
	var u = home_unit()
	var mid = tile.size.x / 2
	if n <= unlocked:
		var edge = Color("7d0000") if n % 10 == 0 else Color("146b0a")
		text_at(tile, str(n), Vector2(mid, 38 * u), int(44 * u), Color.WHITE, edge)
	else:
		text_at(tile, str(n), Vector2(mid, 22 * u), int(20 * u), Color.WHITE, Color("26315e"), font_bold)

func round_box(rect, fill, edge, radius):
	var box = StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(3)
	box.set_corner_radius_all(int(radius))
	draw_style_box(box, rect)

func draw_levels_screen():
	var u = home_unit()
	var bob = sin(clock * 1.6) * 4.0 * u
	var banner = at_level(80, 6, 0.1) + Vector2(0, bob)
	draw_texture_rect(title_levels, Rect2(banner, Vector2(560, 158) * u), false)
	text_at(self, "Level Select", banner + Vector2(326, 81) * u, int(53 * u), Color.WHITE, Color("5a2508"), font_black)
	round_box(Rect2(at_level(230, 153), Vector2(260, 60) * u), Color("2b2f8f"), Color("5c6bd6"), 30 * u)
	text_at(self, "Chapter %d / 5" % (page + 1), at_level(360, 183), int(30 * u))
	draw_texture_rect(ribbon, Rect2(at_level(195, 221), Vector2(330, 67) * u), false)
	text_at(self, CHAPTERS[page], at_level(360, 251), int(28 * u), Color("6b3410"), Color("ffe8b0"))
	round_box(Rect2(at_level(70, 297), Vector2(580, 708) * u), Color(0.25, 0.6, 1.0, 0.45), Color(0.8, 0.9, 1.0, 0.7), 30 * u)
	round_box(Rect2(at_level(220, 1022), Vector2(280, 62) * u), Color("26318c"), Color("5c6bd6"), 31 * u)
	for i in 5:
		var centre = at_level(260 + i * 50, 1053)
		draw_circle(centre, 15 * u, Color("8c9bea"))
		draw_circle(centre, 12 * u, Color("ffd43b") if i == page else Color("26318c"))
	var total = 0
	for value in stars.values():
		total += value
	text_at(self, "Stars %d / %d" % [total, LAST * 3], at_level(360, 1112), int(21 * u), Color.WHITE, Color("26315e"), font_bold)

# Random deals are kept only if the solver can finish them.
func new_level():
	var colours = colour_count(level)
	var empty = 1 if level % 10 == 0 else 2
	var rng = RandomNumberGenerator.new()
	rng.seed = level * 7919
	while true:
		var bag = []
		for c in colours:
			for i in CAP:
				bag.append(c)
		for i in range(bag.size() - 1, 0, -1):
			var j = rng.randi_range(0, i)
			var t = bag[i]
			bag[i] = bag[j]
			bag[j] = t
		var deal = []
		for c in colours:
			deal.append(bag.slice(c * CAP, (c + 1) * CAP))
		for i in empty:
			deal.append([])
		nodes = 0
		if not solved(deal) and solve(deal, {}):
			start = deal
			break
	restart()

func solve(state, seen):
	if solved(state):
		return true
	nodes += 1
	if nodes > 20000:
		return false
	var parts = []
	for t in state:
		parts.append(str(t))
	parts.sort()
	var key = "|".join(parts)
	if seen.has(key):
		return false
	seen[key] = true
	for a in state.size():
		for b in state.size():
			if not can_pour(state, a, b):
				continue
			if state[b].is_empty() and run_length(state[a]) == state[a].size():
				continue
			var copy = state.duplicate(true)
			pour(copy, a, b)
			if solve(copy, seen):
				return true
	return false

func run_length(t):
	var n = 0
	while n < t.size() and t[t.size() - 1 - n] == t.back():
		n += 1
	return n

func can_pour(state, a, b):
	if a == b or state[a].is_empty() or state[b].size() >= CAP:
		return false
	return state[b].is_empty() or state[b].back() == state[a].back()

func pour(state, a, b):
	var n = mini(run_length(state[a]), CAP - state[b].size())
	for i in n:
		state[b].append(state[a].pop_back())

func solved(state):
	for t in state:
		if not t.is_empty() and (t.size() != CAP or run_length(t) != CAP):
			return false
	return true

func restart():
	if busy or won:
		return
	tubes = start.duplicate(true)
	history = []
	selected = -1
	extra_used = false
	won = false
	moves = 0
	undos_left = 3
	hints_left = 3
	hint_to = -1
	lifts = {}
	confetti = []
	bubbles = []
	buttons[2].disabled = false
	layout()

func undo():
	if busy or won or history.is_empty():
		return
	if undos_left <= 0:
		show_rewarded_ad(refill.bind("undo"))
		return
	undos_left -= 1
	hint_to = -1
	var last = history.pop_back()
	if extra_used and last.size() < tubes.size():
		last.append([])
	tubes = last
	bubbles = []
	selected = -1
	beep(330)

# Put your AdMob rewarded ad here. Give the tube only after the ad is watched.
func refill(what):
	if what == "undo":
		undos_left = 3
	else:
		hints_left = 3

# Shows the first move that the solver can still finish from.
func hint():
	if busy or won:
		return
	if hints_left <= 0:
		show_rewarded_ad(refill.bind("hint"))
		return
	for a in tubes.size():
		for b in tubes.size():
			if not can_pour(tubes, a, b):
				continue
			if tubes[b].is_empty() and run_length(tubes[a]) == tubes[a].size():
				continue
			var copy = tubes.duplicate(true)
			pour(copy, a, b)
			nodes = 0
			if solve(copy, {}):
				selected = a
				hint_to = b
				hints_left -= 1
				beep(660)
				return
	open_popup("HINT", "No good move found. Try Undo or Restart.", [])

func ask_extra():
	if extra_used or won or busy:
		return
	extra_used = true
	tubes.append([])
	layout()

func next_level():
	if level == LAST:
		open_levels()
	else:
		start_level(level + 1)

# Dark panel behind each row, so tubes stand out on any background.
func draw_tube_shade():
	var box = StyleBoxFlat.new()
	box.bg_color = Color(0.03, 0.05, 0.16, 0.55)
	box.set_corner_radius_all(36)
	box.set_border_width_all(3)
	box.border_color = Color(1, 1, 1, 0.25)
	var rows = {}
	for i in tubes.size():
		var p = tube_pos(i)
		var r = Rect2(p.x - 58 * squeeze, p.y - 30, 116 * squeeze, CAP * SLOT + 40)
		rows[p.y] = rows[p.y].merge(r) if rows.has(p.y) else r
	for r in rows.values():
		draw_style_box(box, r.grow_individual(6, 0, 6, 0))

func tube_pos(i):
	var s = get_viewport_rect().size
	var per_row = int(ceil(tubes.size() / 2.0))
	var row = int(i / per_row)
	var count = per_row if row == 0 else tubes.size() - per_row
	var gap = min(170.0, s.x / per_row)
	squeeze = minf(1.0, gap / 116.0)
	var x = s.x / 2 + (i - row * per_row - (count - 1) / 2.0) * gap
	return Vector2(x, s.y / 2 - 270 + row * 290)

func _unhandled_input(event):
	if won and screen == "game" and win_t > 1.9 and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		card_click(event.position)
		return
	if busy or won or ad_playing or screen != "game":
		return
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	for i in tubes.size():
		var p = tube_pos(i)
		if Rect2(p.x - 55 * squeeze, p.y - 30, 110 * squeeze, CAP * SLOT + 45).has_point(event.position):
			tap(i)
			return

func tap(i):
	hint_to = -1
	if selected == -1:
		if not tubes[i].is_empty():
			selected = i
			beep(440)
	elif i == selected:
		selected = -1
	elif can_pour(tubes, selected, i):
		move(selected, i)
	else:
		shake_tube = i
		if vibrate_on:
			Input.vibrate_handheld(60)
		create_tween().tween_property(self, "shake", 0.0, 0.35).from(1.0)
		beep(150)
		selected = -1

func move(a, b):
	busy = true
	history.append(tubes.duplicate(true))
	moves += 1
	total_moves += 1
	src = a
	dst = b
	layout()
	amount = mini(run_length(tubes[a]), CAP - tubes[b].size())
	selected = -1
	var tw = create_tween()
	tw.tween_property(self, "fly", 1.0, 1.0).from(0.0)
	var fill = float(tubes[b].size() + amount) / CAP
	tw.parallel().tween_callback(pour_sound.bind(0.4, fill)).set_delay(0.3)
	await tw.finished
	pour(tubes, a, b)
	busy = false
	lifts[a] = 0.0
	if tubes[b].size() == CAP and run_length(tubes[b]) == CAP:
		burst(tube_pos(b), 25)
		beep(760)
	if solved(tubes):
		won = true
		var colours = colour_count(level)
		var score = 3 if moves <= colours * 4 else (2 if moves <= colours * 5 else 1)
		earned = 0
		if not stars.has(level):
			earned = REWARD * (2 if level % 10 == 0 else 1)
		coins += earned
		stars[level] = maxi(score, stars.get(level, 0))
		unlocked = clampi(level + 1, unlocked, LAST)
		save_game()
		burst(get_viewport_rect().size / 2, 160)
		win_t = -0.4
		layout()
		if sound_on:
			cheer.stream = preload("res://audio/yay.wav")
			cheer.play()

func burst(at, count):
	for i in count:
		var v = Vector2.from_angle(randf() * TAU) * randf_range(120, 520) + Vector2(0, -250)
		confetti.append({"pos": at, "vel": v, "col": COLORS[randi() % COLORS.size()], "life": randf_range(1.0, 2.2)})

func _process(delta):
	clock += delta
	for i in tubes.size():
		lifts[i] = lerpf(lifts.get(i, 0.0), 1.0 if i == selected else 0.0, minf(1.0, delta * 14.0))
	for bit in confetti:
		bit["vel"] += Vector2(0, 700) * delta
		bit["pos"] += bit["vel"] * delta
		bit["life"] -= delta
	confetti = confetti.filter(func(bit): return bit["life"] > 0.0)
	update_bubbles(delta)
	if won and screen == "game":
		var before = win_t
		win_t += delta
		for i in stars_now():
			var at = 0.45 + i * 0.3
			if before < at and win_t >= at:
				beep(700 + i * 180)
				burst(card_centre() + Vector2((i - 1) * 165, -170), 20)
	if screen == "menu":
		animate_home(delta)
	card.queue_redraw()
	queue_redraw()

func beep(freq):
	if not sound_on:
		return
	var data = PackedByteArray()
	data.resize(2000)
	for i in 1000:
		var v = sin(TAU * freq * i / 11025.0) * (1.0 - i / 1000.0) * 8000.0
		data.encode_s16(i * 2, int(v))
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = 11025
	wav.data = data
	player.stream = wav
	player.play()

func pour_sound(_seconds, fill):
	if not sound_on:
		return
	water.stream = preload("res://audio/pour.mp3")
	water.volume_db = 0.0
	water.pitch_scale = 0.95 + fill * 0.15
	water.play()
	var tw = create_tween()
	tw.tween_interval(0.15)
	tw.tween_property(water, "volume_db", -35.0, 0.4)

# How many slots of liquid tube i shows right now, including a pour in progress.
func liquid_height(i):
	if busy and i == dst:
		return tubes[i].size() + amount * clampf((fly - 0.3) / 0.4, 0.0, 1.0)
	return float(tubes[i].size())

func update_bubbles(delta):
	var floor_y = CAP * SLOT + 8
	# New bubbles appear only while the stream is hitting the liquid.
	if busy and fly > 0.3 and fly < 0.7:
		bubble_wait -= delta
		while bubble_wait <= 0.0:
			bubble_wait += 0.018
			var surface = floor_y - liquid_height(dst) * SLOT
			bubbles.append({"tube": dst, "x": randf_range(-1.0, 1.0), "y": minf(surface + randf_range(12, 70), floor_y - 6), "r": randf_range(2.5, 6.5), "speed": randf_range(45, 100), "phase": randf() * TAU, "pop": 0.0})
	for b in bubbles:
		var surface = floor_y - liquid_height(b["tube"]) * SLOT
		if b["pop"] > 0.0 or b["y"] <= surface + b["r"]:
			# Reached the top: stay on the surface and burst.
			b["y"] = surface
			b["pop"] += delta
		else:
			b["y"] -= b["speed"] * delta
	bubbles = bubbles.filter(func(b): return b["pop"] < 0.18)

func draw_bubbles(i, mouth):
	draw_set_transform(mouth, 0.0, Vector2(squeeze, 1.0))
	for b in bubbles:
		if b["tube"] != i:
			continue
		var room = maxf(0.0, half_width(shape, b["y"]) - 6.0 - b["r"])
		var at = Vector2(clampf(b["x"] * room + sin(clock * 9.0 + b["phase"]) * 3.0, -room, room), b["y"])
		if b["pop"] > 0.0:
			var k = b["pop"] / 0.18
			draw_arc(at, b["r"] * (1.0 + k * 1.2), 0.0, TAU, 14, Color(1, 1, 1, 0.8 * (1.0 - k)), 1.5, true)
		else:
			draw_circle(at, b["r"], Color(1, 1, 1, 0.22))
			draw_arc(at, b["r"], 0.0, TAU, 14, Color(1, 1, 1, 0.75), 1.5, true)
			draw_circle(at + Vector2(-0.35, -0.35) * b["r"], b["r"] * 0.25, Color(1, 1, 1, 0.9))
	draw_set_transform(Vector2.ZERO)

# Half width of the glass at depth y, for each tube shape.
func half_width(kind, y):
	var h = CAP * SLOT + 12
	if kind == "Test tube":
		return 30.0 if y < h - 30 else 4.0 + sqrt(maxf(0.0, 676.0 - pow(y - h + 30, 2)))
	if kind == "Flask":
		var w = lerpf(22.0, 52.0, clampf((y - 60.0) / (h - 72.0), 0.0, 1.0))
		return w - maxf(0.0, y - h + 12) * 0.7
	if kind == "Potion":
		var t = (y - 161.0) / 91.0
		var w = maxf(24.0, 52.0 * sqrt(maxf(0.0, 1.0 - t * t)))
		return 24.0 if y < 90 else w
	return 41.0 if y < h - 41 else 4.0 + sqrt(maxf(0.0, 1369.0 - pow(y - h + 41, 2)))

func strip(kind, top, bottom, a, b, inset = 4.0):
	var one = PackedVector2Array()
	var two = PackedVector2Array()
	var y = top
	while true:
		var w = half_width(kind, y) - inset
		one.append(Vector2(w * b, y))
		two.append(Vector2(w * a, y))
		if y >= bottom:
			break
		y = minf(y + 6.0, bottom)
	two.reverse()
	one.append_array(two)
	return one

func oval(y, rx, ry):
	var points = PackedVector2Array()
	for i in 25:
		points.append(Vector2(cos(TAU * i / 24.0) * rx, y + sin(TAU * i / 24.0) * ry))
	return points

# Glass tube with shaded liquid, drawn from its mouth so it can tilt.
func draw_tube(mouth, angle, colours, level_height, glow, kind = "", zoom = 1.0):
	if kind == "":
		kind = shape
	draw_set_transform(mouth, angle, Vector2(zoom * (squeeze if zoom == 1.0 else 1.0), zoom))
	var floor_y = CAP * SLOT + 8
	draw_colored_polygon(strip(kind, 0.0, floor_y + 4, -1.0, 1.0, 0.0), Color(0.8, 0.9, 1.0, 0.1))
	for k in colours.size():
		var h = clampf(level_height - k, 0.0, 1.0) * SLOT
		if h < 1.0:
			continue
		var top = floor_y - k * SLOT - h
		var c = COLORS[colours[k]]
		draw_colored_polygon(strip(kind, top, top + h, -1.0, 1.0), c)
		draw_colored_polygon(strip(kind, top, top + h, 0.45, 1.0), Color(0, 0, 0, 0.2))
		draw_colored_polygon(strip(kind, top, top + h, -0.8, -0.45), Color(1, 1, 1, 0.18))
		if k >= level_height - 1.0:
			var w = half_width(kind, top) - 4.0
			draw_colored_polygon(oval(top, w, 6.0).slice(0, 24), c.lightened(0.35))
	var edge = Color("ffe066") if glow else Color(0.85, 0.93, 1.0, 0.75)
	draw_colored_polygon(strip(kind, 14.0, floor_y - 24, -0.82, -0.62, 0.0), Color(1, 1, 1, 0.35))
	draw_colored_polygon(strip(kind, 30.0, floor_y - 50, 0.72, 0.8, 0.0), Color(1, 1, 1, 0.2))
	draw_polyline(strip(kind, 0.0, floor_y + 4, -1.0, 1.0, 0.0), edge, 3.0, true)
	var rim = half_width(kind, 0.0) + 5
	draw_polyline(oval(0.0, rim, 8.0), edge, 5.0, true)
	draw_set_transform(Vector2.ZERO)

func draw_background(s, kind):
	if screen == "menu" or screen == "levels":
		# Fill the whole screen and crop the edges, so nothing stretches.
		var scale_up = maxf(s.x / home_bg.get_width(), s.y / home_bg.get_height())
		var cover = home_bg.get_size() * scale_up
		draw_texture_rect(home_bg, Rect2((s - cover) / 2, cover), false)
		if screen == "levels":
			draw_levels_screen()
			return
		draw_magic(s)
		var u = home_unit()
		var drop = 1.0 - ease_back(0.05)
		var logo_box = home_rect(logo, 60, 125, 600, 0.2)
		logo_box.position.y += (sin(clock * 1.6) * 8.0 - drop * 500.0) * u
		draw_texture_rect(logo, logo_box, false)
		var tube_box = home_rect(tube_art, 110, 420, 500, 0.4)
		var grow = maxf(0.001, ease_back(0.2))
		draw_texture_rect(tube_art, Rect2(tube_box.get_center() - tube_box.size * grow / 2, tube_box.size * grow), false)
		# Bubbles rising inside the four tubes.
		if menu_t > 0.7:
			for i in 16:
				var rise = fposmod(clock * (0.35 + (i % 4) * 0.08) + i * 0.27, 1.0)
				var at = Vector2(133 + (i % 4) * 131 + sin(clock * 3.0 + i) * 18, 260 - rise * 180)
				draw_circle(tube_box.position + at * (tube_box.size.x / tube_art.get_width()), (3 + i % 3) * u, Color(1, 1, 1, 0.7 * (1.0 - rise)))
		var tag_box = home_rect(tagline, 140, 1140, 440, 0.9)
		tag_box.position.y += (1.0 - ease_back(0.55)) * 300.0 * u
		draw_texture_rect(tagline, tag_box, false)
		return
	if kind == "Night":
		var k = maxf(s.x / lake.get_width(), s.y / lake.get_height())
		var full = lake.get_size() * k
		draw_texture_rect(lake, Rect2((s - full) / 2, full), false)
		return
	var a = Color(BACKS[kind][1])
	var b = Color(BACKS[kind][2])
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(s.x, 0), s, Vector2(0, s.y)]), PackedColorArray([a, a, b, b]))
	for layer in 3:
		for i in 7:
			var y = fposmod(i * 263.0 + layer * 97.0 - clock * (12 + layer * 14), s.y + 120) - 60
			var x = fposmod(i * 181.0 + layer * 59.0, s.x) + sin(clock + i) * 12
			draw_circle(Vector2(x, y), 34 - layer * 10, Color(1, 1, 1, 0.03 + layer * 0.02))

func _draw():
	var s = get_viewport_rect().size
	draw_background(s, back)
	if screen == "levels":
		return
	if screen in ["shop", "help", "settings"]:
		var k = maxf(s.x / lake.get_width(), s.y / lake.get_height())
		var size = lake.get_size() * k
		draw_texture_rect(lake, Rect2((s - size) / 2, size), false)
		return
	if screen == "menu":
		return
	draw_tube_shade()
	for i in tubes.size():
		if busy and i == src:
			continue
		var mouth = tube_pos(i) + Vector2(sin(shake * 30.0) * 12.0 * shake if i == shake_tube else 0.0, -10 - 28 * lifts.get(i, 0.0))
		var colours = tubes[i]
		var height = colours.size()
		if busy and i == dst:
			colours = tubes[i].duplicate()
			for n in amount:
				colours.append(tubes[src].back())
			height = liquid_height(i)
		draw_tube(mouth, 0.0, colours, height, i == selected or i == hint_to)
		draw_bubbles(i, mouth)
		if tubes[i].size() == CAP and run_length(tubes[i]) == CAP and not (busy and i == dst):
			draw_circle(mouth + Vector2(0, -24 + sin(clock * 4.0 + i) * 4), 9, Color("ffe066"))
	if busy:
		var target = tube_pos(dst) + Vector2(0, -10)
		var side = 1.0 if target.x >= s.x / 2 else -1.0
		var home = tube_pos(src) + Vector2(0, -38)
		var go = smoothstep(0.0, 0.3, fly) - smoothstep(0.7, 1.0, fly)
		var rim = Vector2(half_width(shape, 0.0) * side, 0).rotated(deg_to_rad(70) * side)
		var mouth = home.lerp(target + Vector2(-rim.x, -65), go)
		var poured = clampf((fly - 0.3) / 0.4, 0.0, 1.0)
		if poured > 0.0 and poured < 1.0:
			var colour = COLORS[tubes[src].back()]
			var lip = mouth + rim
			var surface = target.y + CAP * SLOT + 8 - (tubes[dst].size() + amount * poured) * SLOT
			draw_line(lip, Vector2(target.x, surface), colour, 10.0, true)
			for n in 4:
				draw_circle(Vector2(target.x + sin(clock * 30 + n * 2) * 22, surface - absf(cos(clock * 22 + n)) * 12), 4, colour)
		draw_tube(mouth, deg_to_rad(70) * go * side, tubes[src], tubes[src].size() - amount * poured, true)

func card_centre():
	return get_viewport_rect().size / 2

func stars_now():
	var colours = colour_count(level)
	return 3 if moves <= colours * 4 else (2 if moves <= colours * 5 else 1)

# Grows from 0 to 1 with a small overshoot, starting at time "from".
func pop(from):
	var t = clampf((win_t - from) / 0.35, 0.0, 1.0) - 1.0
	return maxf(0.001, 1.0 + t * t * (2.7 * t + 1.7))

func card_click(at):
	var p = at - card_centre()
	if p.distance_to(Vector2(285, -285)) < 55:
		open_screen("menu")
	elif p.distance_to(Vector2(-180, 160)) < 80:
		open_levels()
	elif p.distance_to(Vector2(0, 160)) < 80:
		start_level(level)
	elif p.distance_to(Vector2(180, 160)) < 80:
		next_level()

func star_points(r):
	var points = PackedVector2Array()
	for i in 10:
		points.append(Vector2.from_angle(-PI / 2 + i * PI / 5) * (r if i % 2 == 0 else r * 0.46))
	return points

func panel_box(rect, fill, edge, radius):
	var box = StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(10)
	box.set_corner_radius_all(radius)
	box.shadow_color = Color(0, 0, 0, 0.3)
	box.shadow_size = 12
	card.draw_style_box(box, rect)

func words(text, y, size, colour):
	card.draw_string_outline(ThemeDB.fallback_font, Vector2(-250, y), text, HORIZONTAL_ALIGNMENT_CENTER, 500, size, 8, Color("8a5a00"))
	card.draw_string(ThemeDB.fallback_font, Vector2(-250, y), text, HORIZONTAL_ALIGNMENT_CENTER, 500, size, colour)

func write(text, centre, size, colour = Color.WHITE):
	card.draw_string(ThemeDB.fallback_font, centre + Vector2(-200, size * 0.36), text, HORIZONTAL_ALIGNMENT_CENTER, 400, size, colour)

func pill(rect, fill):
	var box = StyleBoxFlat.new()
	box.bg_color = fill
	box.set_corner_radius_all(int(rect.size.y / 2))
	card.draw_style_box(box, rect)

func draw_hud():
	var s = get_viewport_rect().size
	var bar = home["coins"]
	if bar.visible:
		write(str(coins), bar.position + Vector2(bar.size.x * 0.49, bar.size.y * 0.5), int(38 * home_unit()))
	if screen == "menu":
		var u = home_unit()
		var button = home["play"]
		var centre = button.position + Vector2(button.size.x / 2, button.size.y * 0.0 - 26 * u)
		pill(Rect2(centre - Vector2(115, 25) * u, Vector2(230, 50) * u), Color("5f2da8"))
		write("Level %d" % unlocked, centre, int(32 * u))
	elif screen == "game":
		var u = s.x / 1024.0
		card.draw_set_transform(Vector2.ZERO, 0.0, Vector2(u, u))
		pill(Rect2(590, 30, 404, 78), Color("8f1d2c" if level % 10 == 0 else "222a66"))
		write("Level %d" % level, Vector2(792, 69), 50)
		if not won:
			# The live count sits exactly over the badge printed on the button art.
			card.draw_set_transform(Vector2.ZERO)
			var badges = [[0, Vector2(209, 44), undos_left], [2, Vector2(224, 44), 0 if extra_used else 1], [3, Vector2(221, 42), hints_left]]
			for item in badges:
				var button = tools[item[0]]
				var k = button.size.x / button.texture_normal.get_size().x
				var centre = button.position + item[1] * k
				var text = str(item[2]) if item[2] > 0 else ("-" if item[0] == 2 else "+")
				card.draw_circle(centre, 41 * k, Color("e03131"))
				write(text, centre, int(48 * k))
		card.draw_set_transform(Vector2.ZERO)

func draw_card():
	draw_hud()
	var c = card_centre()
	if won and screen == "game" and win_t > 0.0:
		var s = get_viewport_rect().size
		card.draw_rect(Rect2(Vector2.ZERO, s), Color(0, 0, 0, 0.6 * clampf(win_t * 3.0, 0.0, 1.0)))
		var zoom = pop(0.0)
		card.draw_set_transform(c, 0.0, Vector2(zoom, zoom))
		panel_box(Rect2(-300, -300, 600, 600), Color("4bb3b0"), Color("b8f4ff"), 60)
		card.draw_circle(Vector2(285, -285), 48, Color.WHITE)
		card.draw_line(Vector2(265, -305), Vector2(305, -265), Color("e03131"), 16, true)
		card.draw_line(Vector2(305, -305), Vector2(265, -265), Color("e03131"), 16, true)
		for i in 3:
			var at = c + Vector2((i - 1) * 165, -150 if i != 1 else -185) * zoom
			var r = 90.0 if i == 1 else 72.0
			card.draw_set_transform(at, 0.0, Vector2(zoom, zoom))
			card.draw_colored_polygon(star_points(r), Color(0, 0, 0, 0.25))
			if i < stars_now() and win_t > 0.45 + i * 0.3:
				var grow = pop(0.45 + i * 0.3)
				card.draw_set_transform(at, (1.0 - grow) * 2.0, Vector2(grow, grow))
				card.draw_colored_polygon(star_points(r + 10), Color("fff3bf"))
				card.draw_colored_polygon(star_points(r), Color("fcc419"))
				card.draw_colored_polygon(star_points(r * 0.6), Color("ffd866"))
		var band = pop(1.3)
		if win_t > 1.3:
			card.draw_set_transform(c, 0.0, Vector2(band, 1.0))
			for side in [-1, 1]:
				card.draw_colored_polygon(PackedVector2Array([Vector2(side * 230, -40), Vector2(side * 340, -40), Vector2(side * 305, 0), Vector2(side * 340, 40), Vector2(side * 230, 40)]), Color("c98a12"))
			panel_box(Rect2(-280, -65, 560, 100), Color("e8a81c"), Color("ffe066"), 14)
			words("LEVEL COMPLETED", 2, 46, Color.WHITE)
			words("+%d coins" % earned, 80, 32, Color("ffe066"))
		for i in 3:
			if win_t <= 1.45 + i * 0.15:
				continue
			var grow = pop(1.45 + i * 0.15)
			card.draw_set_transform(c + Vector2((i - 1) * 180, 160), 0.0, Vector2(grow, grow))
			card.draw_circle(Vector2(0, 7), 75, Color(0, 0, 0, 0.25))
			card.draw_circle(Vector2.ZERO, 75, Color("51cf66"))
			card.draw_circle(Vector2.ZERO, 57, Color("c5f6fa"))
			var gold = Color("e8a300")
			if i == 0:
				for k in 3:
					card.draw_rect(Rect2(-30, -30 + k * 25, 60, 12), gold)
			elif i == 1:
				card.draw_arc(Vector2.ZERO, 27, 0.0, PI * 1.6, 32, gold, 12, true)
				card.draw_colored_polygon(PackedVector2Array([Vector2(5, -45), Vector2(32, -25), Vector2(3, -9)]), gold)
			else:
				card.draw_colored_polygon(PackedVector2Array([Vector2(-22, -34), Vector2(36, 0), Vector2(-22, 34)]), gold)
	card.draw_set_transform(Vector2.ZERO)
	for bit in confetti:
		card.draw_rect(Rect2(bit["pos"], Vector2(10, 14)), bit["col"])

func ease_back(from):
	var t = clampf((menu_t - from) / 0.5, 0.0, 1.0) - 1.0
	return 1.0 + t * t * (2.7 * t + 1.7)

func animate_home(delta):
	var before = menu_t
	menu_t += delta
	var order = ["coins", "gift", "play", "btn_levels", "btn_shop", "btn_settings", "btn_help"]
	for i in order.size():
		var from = 0.1 + i * 0.09
		# Buttons pop in one after another.
		if before < from + 0.6:
			home[order[i]].scale = Vector2.ONE * maxf(0.001, ease_back(from))
	if menu_t > 1.0:
		home["play"].scale = Vector2.ONE * (1.0 + sin(clock * 3.5) * 0.04)
	# The gift shakes every few seconds while it can be claimed.
	var wait = fposmod(clock, 3.0)
	var ready_gift = last_gift != Time.get_date_string_from_system()
	home["gift"].visible = screen == "menu" and last_gift != Time.get_date_string_from_system()
	home["gift"].rotation = sin(wait * 30.0) * 0.09 * (1.0 - wait / 0.6) if ready_gift and wait < 0.6 else 0.0

# Twinkling stars, fireflies and light on the water.
func draw_magic(s):
	var u = home_unit()
	for i in 24:
		var at = Vector2(fposmod(i * 173.0, s.x), fposmod(i * 89.0, s.y * 0.25))
		var glow = maxf(0.0, sin(clock * 2.0 + i * 1.7))
		draw_line(at - Vector2(9, 0) * u * glow, at + Vector2(9, 0) * u * glow, Color(1, 1, 0.85, glow), 2.0)
		draw_line(at - Vector2(0, 9) * u * glow, at + Vector2(0, 9) * u * glow, Color(1, 1, 0.85, glow), 2.0)
	for i in 18:
		var x = fposmod(i * 211.0, s.x) + sin(clock * 0.7 + i) * 40.0
		var y = s.y - fposmod(clock * (18.0 + i % 5 * 7) + i * 137.0, s.y * 0.65)
		var light = 0.5 + 0.5 * sin(clock * 4.0 + i)
		draw_circle(Vector2(x, y), 9 * u, Color(1.0, 0.85, 0.3, 0.15 * light))
		draw_circle(Vector2(x, y), 3 * u, Color(1.0, 0.95, 0.6, 0.9 * light))
	for i in 14:
		var at = Vector2(s.x * 0.2 + fposmod(i * 97.0, s.x * 0.65), s.y * (0.56 + fposmod(i * 0.037, 0.16)))
		var shine = maxf(0.0, sin(clock * 1.5 + i * 2.1))
		draw_line(at, at + Vector2(28 * shine, 0) * u, Color(1, 1, 1, 0.55 * shine), 2.0)
