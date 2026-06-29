extends Control

const WEAPON_SHOP_CARD = preload("res://scenes/ui/WeaponShopCard.tscn")
const SKIN_SHOP_CARD = preload("res://scenes/ui/SkinShopCard.tscn")

var weapon_cards: Array = []
var skin_cards: Array = []

func _ready() -> void:
	$BackButton.pressed.connect(_on_back_pressed)
	update_currency_display()
	populate_weapons()
	populate_skins()

func update_currency_display() -> void:
	$CurrencyDisplay/HBoxContainer/ArtefactosLabel.text = str(SaveManager.get_artefactos())
	$CurrencyDisplay/HBoxContainer/CronoCristalesLabel.text = str(SaveManager.get_crono_cristales())

func populate_weapons() -> void:
	var shop_weapons = preload("res://data/weapons/shop_weapons.tres")
	var container = $MainScroll/VBoxContainer/WeaponsScroll/HBoxContainer
	
	for weapon in shop_weapons.weapons:
		var card = WEAPON_SHOP_CARD.instantiate()
		container.add_child(card)
		card.setup(weapon)
		card.buy_pressed.connect(_on_weapon_buy_pressed)
		card.card_clicked.connect(_on_card_clicked)
		weapon_cards.append(card)

func _on_card_clicked(clicked_card) -> void:
	# Oculta el botón de todos los paneles excepto el clickeado
	for card in weapon_cards:
		if card == clicked_card:
			# Alterna el botón del clickeado
			if card.get_node("VBoxContainer/BuyButton").visible:
				card.hide_buy_button()
			else:
				card.show_buy_button()
		else:
			card.hide_buy_button()

func _on_weapon_buy_pressed(weapon_data: WeaponData) -> void:
	if SaveManager.spend_artefactos(weapon_data.price):
		SaveManager.unlock_weapon(weapon_data.weapon_id)
		check_archetype_unlock(weapon_data.archetype_id)
		update_currency_display()
		refresh_weapon_cards()

func populate_skins() -> void:
	var shop_skins = preload("res://data/characters/skins/shop_skins.tres")
	var container = $MainScroll/VBoxContainer/SkinsScroll/HBoxContainer
	
	for skin in shop_skins.characters:
		var card = SKIN_SHOP_CARD.instantiate()
		container.add_child(card)
		card.setup(skin)
		card.buy_pressed.connect(_on_skin_buy_pressed)
		card.card_clicked.connect(_on_skin_card_clicked)
		skin_cards.append(card)

func refresh_weapon_cards() -> void:
	for card in weapon_cards:
		card.update_state()
		card.hide_buy_button()

func _on_skin_card_clicked(clicked_card) -> void:
	for card in skin_cards:
		if card == clicked_card:
			if card.is_buy_visible():
				card.hide_buy_button()
			else:
				card.show_buy_button()
		else:
			card.hide_buy_button()

func _on_skin_buy_pressed(skin_data: CharacterData) -> void:
	if SaveManager.spend_crono_cristales(skin_data.price):
		SaveManager.unlock_skin(skin_data.skin_id)
		update_currency_display()
		refresh_skin_cards()

func refresh_skin_cards() -> void:
	for card in skin_cards:
		card.update_state()
		card.hide_buy_button()

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")

func check_archetype_unlock(archetype_id: String) -> void:
	var all_weapons = preload("res://data/weapons/all_weapons.tres")
	
	# Junta todas las armas de ese arquetipo
	for weapon in all_weapons.weapons:
		if weapon.archetype_id == archetype_id:
			# Si alguna arma del arquetipo NO está disponible (ni inicial ni comprada), no está completo
			if not weapon.is_starter and not SaveManager.is_weapon_unlocked(weapon.weapon_id):
				return
	
	# Si llegó acá, todas las armas del arquetipo están disponibles
	AchievementManager.unlock_achievement("unlock_" + archetype_id)
