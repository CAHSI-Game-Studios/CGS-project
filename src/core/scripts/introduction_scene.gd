extends Node2D
signal transition_sequence 
@export var starting_dialogue: Dialogue

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Player.can_move = false
	var tween2: Tween = create_tween()
	tween2.tween_property($"Fade-In/ColorRect", "modulate:a",0.0,2).from(2.0)
	
	await tween2.finished
	$DialogueSystem.open_system()
	$Timer.start()
	$DialogueSystem.set_current_dialogue(starting_dialogue)
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body == $Player:
		transition_sequence.emit()
	
#
#func _on_timer_timeout() -> void:
	#$Player.can_move = true
	#$DialogueSystem.close_system()
	

func _on_transition_sequence() -> void:
	$Player.can_move = false
	get_tree().change_scene_to_file("res://main.tscn")


func _on_dialogue_system_finished_dialogue() -> void:
	$Player.can_move = true
