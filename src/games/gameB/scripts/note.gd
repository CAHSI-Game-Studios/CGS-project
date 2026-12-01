extends Node2D

const LANE_TO_FRAME: Array[int] = [
	0, # lane 0 (S) -> frame 0
	2, # lane 1 (D) -> frame 2
	1, # lane 2 (J) -> frame 1
	3, # lane 3 (K) -> frame 3
]

@onready var note_sprite: Sprite2D = $NoteArea/NoteSprite
#determines how fast it will move
var velocity = 0
var type = "s,d,j,k"
#Sends a signal to indicate that note has despawned


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position.x += velocity*delta


func set_note_data(new_lane_index: int, _new_key_letter: String, new_velocity: float) -> void:
	velocity = new_velocity
	if note_sprite and new_lane_index >= 0 and new_lane_index < LANE_TO_FRAME.size():
		var total_frames := note_sprite.hframes * note_sprite.vframes
		if total_frames > 0:
			note_sprite.frame = LANE_TO_FRAME[new_lane_index] % total_frames
	
