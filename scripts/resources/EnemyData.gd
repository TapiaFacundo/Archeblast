class_name EnemyData
extends Resource

@export var enemy_name: String = ""
@export var max_health: float = 100.0
@export var speed: float = 100.0
@export var texture: Texture2D
@export var xp_gem_data: XpGemData
@export var animation_speed: float = 1.0
@export var shoot_texture: Texture2D
@export var knockback_resistance: float = 0.0
@export var body_width: float = 20.0
@export var body_height: float = 30.0
@export var can_drop_health: bool = true
@export var spawn_group_size: int = 1
