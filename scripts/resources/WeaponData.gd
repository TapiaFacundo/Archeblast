class_name WeaponData
extends Resource

@export var weapon_id: String = ""
@export var weapon_name: String = ""
@export var description: String = ""
@export var scene: PackedScene
@export var max_level: int = 8
@export var upgrade_descriptions: Array[String] = []
@export var icon: Texture2D
@export_enum("melee", "ranged") var weapon_type: String = "melee"
@export var price: int = 0
@export var is_starter: bool = false
@export var archetype_id: String = ""
