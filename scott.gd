extends CharacterBody2D

class_name Scott

signal points_scored(points: int)

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

enum PlayerMode {
	SMALL,
	BIG,
	SHOOTING
}

#On raedy
const POINTS_LABEL_SCENE = preload("res://Scenes/points_label.tscn")


# Reference
@onready var animated_sprite_2d = $AnimatedSprite2D as ScottAnimatedSprie
@onready var area_2d: Area2D = $Area2D
@onready var area_collision_shape: CollisionShape2D = $Area2D/AreaCollisionShape
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

@export_group("Locomotion")
@export var run_speed_damping = 0.5
@export var speed = 300.0
@export var jump_velocity = -350
@export_group("")

@export_group("Stamping enemies")
@export var min_stomp_degree = 35
@export var max_stomp_degree = 145
@export var stomp_y_velocity = -150
@export_group("")

var player_node = PlayerMode.SMALL


# Player state flags
var is_dead = false

func _physics_process(delta: float) -> void:
	
	# Apply gravity
	if not is_on_floor():
		velocity.y += gravity * delta

	# Handle jumps
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
	
	if Input.is_action_just_released("jump") and velocity.y < 0:
		velocity.y += 0.5
		
	
	# Handle axis movement
	var direction = Input.get_axis("left", "right")
	
	if direction:
		velocity.x = lerpf(velocity.x, speed * direction, run_speed_damping * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, speed * delta)
	
	animated_sprite_2d.trigger_animation(velocity, direction, player_node)
	
	var collision = get_last_slide_collision()
	if collision != null:
		handle_movement_collision(collision)

	move_and_slide()
	
	


func _on_area_2d_area_entered(area: Area2D) -> void:
	if area is Enemy:
		handle_enemy_collision(area)

func handle_enemy_collision(enemy: Enemy) -> void:
	if enemy == null && is_dead:
		return
	
	if is_instance_of(enemy, Koop) and (enemy as Koop).in_a_shell:
		(enemy as Koop).on_stomp(global_position)
		spawn_points_label(enemy)
	else:
		var angle_of_collision = rad_to_deg(position.angle_to_point(enemy.position))
		
		if angle_of_collision > min_stomp_degree && max_stomp_degree > angle_of_collision:
			enemy.die()
			on_enemy_stomped()
			spawn_points_label(enemy)
		else:
			die()
		

func spawn_points_label(enemy) -> void:
	var points_label = POINTS_LABEL_SCENE.instantiate()
	points_label.position = enemy.position + Vector2(-20, -20)
	get_tree().root.add_child(points_label)
	points_scored.emit(100)


func on_enemy_stomped() -> void:
	velocity.y = stomp_y_velocity


func die() -> void:
	if player_node == PlayerMode.SMALL:
		is_dead = true
		animated_sprite_2d.play("die")

		area_2d.set_collision_mask_value(3, false)
		set_collision_layer_value(1, false)

		set_physics_process(false)
		
		var death_tween = get_tree().create_tween()
		death_tween.tween_property(self, "position", position + Vector2(0, -48), .5)
		death_tween.chain().tween_property(self, "position", position + Vector2(0, 256), 1)
		death_tween.tween_callback(func (): get_tree().reload_current_scene())
		
	else:
		print("Big to small")
	
	
func handle_movement_collision(collision: KinematicCollision2D) -> void:
	if collision.get_collider() is Block:
		var collision_angle = rad_to_deg(collision.get_angle())
		if roundf(collision_angle) == 180:
			(collision.get_collider() as Block).bump(player_node)
