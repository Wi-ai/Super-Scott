extends Enemy

class_name Koop
var in_a_shell = false


const KOOP_SHELL_COLLISION_SHAPE_POSITION = Vector2(0, 5)
const KOOP_FULL_COLLISION_SHAPE = preload("res://Resources/CollisionShapes/koop_full_collision_shape.tres")
const KOOP_SHELL_COLLISION_SHAPE = preload("res://Resources/CollisionShapes/koop_shell_collision_shape.tres")
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

@export var slide_speed = 200


func _ready() -> void:
	collision_shape_2d.shape = KOOP_FULL_COLLISION_SHAPE
	
func die():
	if !in_a_shell:
		super.die()
		
	collision_shape_2d.shape.set_deferred("shape", KOOP_SHELL_COLLISION_SHAPE)
	collision_shape_2d.set_deferred("position", KOOP_SHELL_COLLISION_SHAPE_POSITION)
	in_a_shell = true
		
func on_stomp(player_position: Vector2) -> void:
	set_collision_mask_value(1, false)
	set_collision_layer_value(3, false)
	set_collision_layer_value(4, true)
	
	var movement_direction = 1 if player_position.x <= global_position.x else -1
	horizontal_speed = -movement_direction * slide_speed
