extends Block

class_name Brick


func bump(player_mode: Scott.PlayerMode) -> void:
	if player_mode == Scott.PlayerMode.SMALL:
		super.bump(player_mode)
