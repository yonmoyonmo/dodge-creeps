extends Node

@export var mob_scene: PackedScene
@export var special_mob_scene: PackedScene
var score
var special_spawned := false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func game_over():
	$ScoreTimer.stop()
	$MobTimer.stop()
	$HUD.show_game_over()
	$Music.stop()
	$DeathSound.play()

func new_game():
	score = 0
	special_spawned = false
	$Player.start($StartPosition.position)
	$StartTimer.start()
	$HUD.update_score(score)
	$HUD.show_message("Get Ready")
	get_tree().call_group("mobs", "queue_free")
	$Music.play()


func _on_start_timer_timeout():
	$MobTimer.start()
	$ScoreTimer.start()
	
func _on_score_timer_timeout():
	score += 1
	$HUD.update_score(score)
	if score == 5 and not special_spawned and special_mob_scene:
		special_spawned = true
		$HUD.show_message("Special Mob!")
		_spawn_mob(special_mob_scene, 250.0, 350.0)
	
func _on_mob_timer_timeout():
	_spawn_mob(mob_scene, 150.0, 250.0)

func _spawn_mob(scene: PackedScene, speed_min: float, speed_max: float) -> void:
	if scene == null:
		return
	# Create a new instance of the Mob scene.
	var mob = scene.instantiate()

	# Choose a random location on Path2D.
	var mob_spawn_location = $MobPath/MobSpawnLocation
	mob_spawn_location.progress_ratio = randf()

	# Set the mob's position to the random location.
	mob.position = mob_spawn_location.position

	# Set the mob's direction perpendicular to the path direction.
	var direction = mob_spawn_location.rotation + PI / 2

	# Add some randomness to the direction.
	direction += randf_range(-PI / 4, PI / 4)
	mob.rotation = direction

	# Choose the velocity for the mob.
	var velocity = Vector2(randf_range(speed_min, speed_max), 0.0)
	mob.linear_velocity = velocity.rotated(direction)

	# Spawn the mob by adding it to the Main scene.
	add_child(mob)
