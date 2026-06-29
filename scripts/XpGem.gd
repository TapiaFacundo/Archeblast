class_name XpGem
extends Area2D

@onready var attraction_area = $AttractionArea 

const PICKUP_SOUND = preload("res://assets/audio/sfx/XP.mp3")

var xp_value: int = 1
var attraction_radius: float = 100.0
var player: Node2D = null
var moving_to_player: bool = false
var move_speed: float = 150.0

func setup(data: XpGemData) -> void:
	xp_value = data.xp_value
	attraction_radius = data.attraction_radius
	
	$Sprite2D.texture = data.texture
	
	var attraction_shape = $AttractionArea.get_node("CollisionShape2D")
	var circle = CircleShape2D.new()
	circle.radius = attraction_radius
	attraction_shape.shape = circle

func _ready() -> void:
	add_to_group("xp_gems")
	body_entered.connect(_on_body_entered)
	attraction_area.body_entered.connect(_on_attraction_area_body_entered)

func _physics_process(delta: float) -> void:
	if moving_to_player and player != null:
		var direction = (player.global_position - global_position).normalized()
		position += direction * move_speed * delta

func _on_attraction_area_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		player = body
		moving_to_player = true

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		if body.has_node("LevelComponent"):
			body.get_node("LevelComponent").add_xp(xp_value)
		AudioManager.play_sfx(PICKUP_SOUND, -15.0)
		queue_free()

func add_value(amount: int) -> void:
	xp_value += amount

func attract_to_player(p_player: Node2D) -> void:
	player = p_player
	moving_to_player = true
