class_name TitlePage
extends Control
## the name of the game and what can be done with it.

var menu: Menu = Menu.new()

var _menus: Menus

func _init(menus: Menus) -> void:
	_menus = menus

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(menu)
	menu.ink = Palette.PALE_STEEL
	Settings.changed.connect(_lay_out)
	_lay_out()

func _lay_out() -> void:
	var rows: Array[Dictionary] = []
	var latest: int = SaveManager.latest()
	if latest > 0 and not SaveManager.look(latest)["run"]["beat"].is_empty():
		rows.append(Menu.press_row("go on", _menus.resume.bind(latest)))
	rows.append(Menu.press_row("begin", _menus.open_new_game))
	if range(1, SaveManager.SLOTS + 1).any(func(slot: int) -> bool: return SaveManager.look(slot)["health"] != SaveManager.Health.EMPTY):
		rows.append(Menu.press_row("saves", _menus.open_saves))
	rows.append(Menu.press_row("settings", _menus.open_settings))
	rows.append(Menu.press_row("who made this", _menus.open_credits))
	if not OS.has_feature("web"):
		rows.append(Menu.press_row("leave", _menus.stage.leave))
	var widest: float = 0.0
	for row: Dictionary in rows:
		widest = maxf(widest, Lettering.measure(row["text"], Lettering.Face.SPOKEN))
	menu.size = Vector2(Menu.MARGIN + widest, rows.size() * menu.row_height())
	menu.position = Vector2(462, 256) - menu.size
	menu.fill(rows, menu.picked)

func _draw() -> void:
	Lettering.draw(self, Vector2(18, 226), "master of none", Lettering.Face.SPOKEN, Palette.FROST, 3)
