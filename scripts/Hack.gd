class_name Hack
extends Node2D

@onready var aura_area = $AuraArea
@onready var aura_visual = $AuraVisual
@onready var timer = $Timer

var weapon_data: WeaponData = null
var current_level: int = 1
var player: Node2D = null
var damage: float = 10.0
var radius: float = 70.0
var enemies_inside: Array = []
var damage_multiplier: float = 1.0
var attack_speed: float = 1.0
var base_wait_time: float = 0.0

var is_evolved: bool = false
var kill_count: int = 0
var kills_required: int = 300
var damage_per_threshold: float = 5.0
var max_damage: float = 100.0
var range_evolved: bool = false
var range_per_threshold: float = 10.0
var max_evolved_radius: float = 220.0

func setup(p_player: Node2D) -> void:
	player = p_player
	base_wait_time = timer.wait_time
	timer.timeout.connect(_on_timer_timeout)
	aura_area.body_entered.connect(_on_body_entered)
	aura_area.body_exited.connect(_on_body_exited)
	update_radius()
	timer.start()

func apply_damage_multiplier(mult: float) -> void:
	damage_multiplier = mult

func apply_attack_speed(speed: float) -> void:
	attack_speed = speed
	update_timer()

func update_timer() -> void:
	timer.wait_time = base_wait_time / attack_speed

func update_radius() -> void:
	var shape = aura_area.get_node("CollisionShape2D").shape
	if shape is CircleShape2D:
		shape.radius = radius
	aura_visual.update_radius(radius)

func _on_timer_timeout() -> void:
	for enemy in enemies_inside:
		if is_instance_valid(enemy) and enemy.has_method("take_damage"):
			enemy.take_damage(damage * damage_multiplier)
			if is_evolved and is_instance_valid(enemy) and enemy.is_dying:
				register_kill()

func register_kill() -> void:
	var damage_capped = damage >= max_damage
	var range_capped = (not range_evolved) or radius >= max_evolved_radius
	
	if damage_capped and range_capped:
		return
	
	kill_count += 1
	if kill_count >= kills_required:
		kill_count -= kills_required
		if not damage_capped:
			damage = min(damage + damage_per_threshold, max_damage)
		if range_evolved and radius < max_evolved_radius:
			radius = min(radius + range_per_threshold, max_evolved_radius)
			update_radius()
		aura_visual.flash()

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		enemies_inside.append(body)

func _on_body_exited(body: Node2D) -> void:
	enemies_inside.erase(body)

func upgrade() -> void:
	current_level += 1
	match current_level:
		2:
			damage += 5
		3:
			radius += 15
			update_radius()
		4:
			damage += 10
		5:
			is_evolved = true
		6:
			radius += 20
			update_radius()
			range_evolved = true
		7:
			damage_per_threshold = 10.0
			damage += 10
		8:
			damage += 15
			radius += 25
			update_radius()
			kills_required = 150
