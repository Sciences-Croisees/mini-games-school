class_name CardData
extends Resource

enum Rarity { COMMON, RARE, INSOLITE }

@export var card_id: String
@export var display_name: String
@export_multiline var description: String
@export var rarity: Rarity = Rarity.COMMON
@export var artwork: Texture2D

func rarity_label() -> String:
	match rarity:
		Rarity.RARE:
			return "rare"
		Rarity.INSOLITE:
			return "insolite"
	return "commune"
