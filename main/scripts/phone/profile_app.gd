extends VBoxContainer

@onready var level_label: Label = $LevelLabel
@onready var xp_label: Label = $XpLabel
@onready var stats_label: Label = $StatsLabel
@onready var achievemnts_list: VBoxContainer = $AchievementsList

func _ready() -> void:
	ProgressionManager.updated.connect(_refresh)
	_refresh()

func _refresh() -> void:
	level_label.text = "Level %d" % ProgressionManager.level
	xp_label.text = "XP: %d / %d" % [ProgressionManager.xp, ProgressionManager.xp_needed()]
	stats_label.text = "Games %d | Wins: %d | Won: %d CHP" % [
		ProgressionManager.games_played,
		ProgressionManager.wins_count,
		ProgressionManager.total_won,
	]
	
	for child in achievemnts_list.get_children():
		child.queue_free()
	
	if ProgressionManager.achievements.is_empty():
		var ibl := Label.new()
		ibl.text = "No achivements yet"
		ibl.add_theme_font_size_override("font_size", 18)
		achievemnts_list.add_child(ibl)
		return
	
	for a in ProgressionManager.achievements:
		var ibl := Label.new()
		ibl.text = " " + a
		ibl.add_theme_font_size_override("font_size", 18)
		achievemnts_list.add_child(ibl)
