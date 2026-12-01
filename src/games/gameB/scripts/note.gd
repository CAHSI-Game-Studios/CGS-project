extends Node2D

const LANE_TO_FRAME: Array[int] = [0, 2, 1, 3]

@onready var note_sprite: Sprite2D = $NoteArea/NoteSprite

var velocity = 0
var type = "s,d,j,k"
var lane_index := 0

func _ready() -> void:
	_apply_frame()

func _process(delta: float) -> void:
	position.x += velocity * delta

func set_note_data(new_lane_index: int, _new_key_letter: String, new_velocity: float) -> void:
	velocity = new_velocity
	lane_index = new_lane_index
	if is_node_ready():  # in case it's called after add_child
		_apply_frame()

func _apply_frame() -> void:
	if note_sprite == null or lane_index < 0 or lane_index >= LANE_TO_FRAME.size():
		return
	var total_frames := note_sprite.hframes * note_sprite.vframes
	if total_frames > 0:
		note_sprite.frame = LANE_TO_FRAME[lane_index] % total_frames
