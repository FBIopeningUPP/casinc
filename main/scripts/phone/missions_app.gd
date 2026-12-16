extends VBoxContainer

@onready var daily_list: VBoxContainer = $DailyList
@onready var weekly_list: VBoxContainer = $WeeklyList

func _ready() -> void:
	ProgressionManager.updated.connect(_refresh)
	_refresh()

func _refresh() -> void:
	_fill_list(daily_list, [
		{"id":"play_5", "title": "Play 5 games", "cur": ProgressionManager.games_played, "target": 5, "chp": 150, "xp": 50},
		{"id":"win_2", "title":"Win 2 Games", "cur": ProgressionManager.wins_count, "target": 2, "chp": 200, "xp": 75}
	])
	_fill_list(weekly_list, [
		{"id":"play_25", "title": "Play 25 games", "cur": ProgressionManager.games_played, "target": 25, "chp": 500, "xp": 150},
		{"id":"win_1000", "title": "Win 1000 CHP", "cur": ProgressionManager.total_won, "target": 1000, "chp": 750, "xp": 250}
	])

func _fill_list(container: VBoxContainer, missions: Array[Dictionary]) -> void:
	for child in container.get_children():
		child.queue_free()
	
	for m in missions:
		var row := HBoxContainer.new()
		var clamped := mini(m["cur"], m["target"])
		var is_done: bool = clamped >= m["target"]
		var is_claimed: bool = m["id"] in ProgressionManager.claimed_missions
		
		var lbl := Label.new()
		lbl.text = "%s (%d/%d)" % [m["title"], clamped, m["target"]]
		lbl.add_theme_font_size_override("font_size", 16)
		row.add_child(lbl)
		
		var btn := Button.new()
		if is_claimed:
			btn.text = "Claimed"
			btn.disabled = true
		elif is_done:
			btn.text = "Claim +%d" % m["chp"]
			btn.pressed.connect(func(): ProgressionManager.claim_mission(m["id"], m["chp"], m["xp"]))
		else:
			btn.text = "+%d CHP" % m["chp"]
			btn.disabled = true
		row.add_child(btn)
		container.add_child(row)
