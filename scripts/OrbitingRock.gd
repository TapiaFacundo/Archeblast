extends Area2D

var damage: float = 25.0
var damage_multiplier: float = 1.0
var hit_cadence: float = 0.5

var enemies_inside: Array = []
var hit_timers: Dictionary = {}

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func setup(p_damage: float, p_damage_mult: float) -> void:
	damage = p_damage
	damage_multiplier = p_damage_mult

func _physics_process(delta: float) -> void:
	# Reduce los cooldowns de golpe por enemigo
	for enemy in hit_timers.keys():
		hit_timers[enemy] -= delta
	
	# Golpea a los enemigos dentro que no estén en cooldown
	for enemy in enemies_inside:
		if not is_instance_valid(enemy):
			continue
		if not hit_timers.has(enemy) or hit_timers[enemy] <= 0.0:
			hit_enemy(enemy)
			hit_timers[enemy] = hit_cadence

func hit_enemy(enemy: Node2D) -> void:
	if enemy.has_method("take_damage"):
		enemy.take_damage(damage * damage_multiplier)

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		enemies_inside.append(body)

func _on_body_exited(body: Node2D) -> void:
	enemies_inside.erase(body)
	hit_timers.erase(body)
