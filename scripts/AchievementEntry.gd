extends PanelContainer

func setup(achievement_name: String, reward: int, completed: bool) -> void:
	$HBoxContainer/NameLabel.text = achievement_name
	$HBoxContainer/RewardLabel.text = str(reward)
	
	if completed:
		modulate = Color.WHITE
	else:
		modulate = Color(0.4, 0.4, 0.4)
