extends VBoxContainer

@onready var daily_list: VBoxContainer = $DailyList
@onready var weekly_list: VBoxContainer = $WeeklyList

func _ready() -> void:
	ProgressionManager.updated.connect(_refresh)
	_refresh()
func _refresh() -> void:
	_fill_list(daily_list, [
		_format_mission("Play 5 games", ProgressionManager.games_played, 5),
		_format_mission("Win 2 Games", ProgressionManager.wins_count, 2),
	])
	_fill_list(weekly_list, [
		_format_mission("Play 25 games", ProgressionManager.games_played, 25),
		_format_mission("Win 1000 CHP", ProgressionManager.total_won, 1000),
	])

func _format_mission(title: String, current: int, target: int) -> String:
	var clamped := mini(current, target)
	var done  := "[DONE]" if clamped >= target else ""
	return "%s%s (%d/%d)" % [done, title, clamped, target]
	
func _fill_list(container: VBoxContainer, items: Array[String]) -> void:
	for child in container.get_children():
		child.queue_free()
	for text in items:
		var ibl := Label.new()
		ibl.text = text
		ibl.add_theme_font_size_override("font_size", 18)
		container.add_child(ibl)
	
