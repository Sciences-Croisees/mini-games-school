class_name CardData
extends Resource

const ART_PERIODIC_TABLE := 0
const ART_DNA := 1
const ART_ATOM := 2
const ART_WATER := 3
const ART_LEAF := 4
const ART_PLANET := 5
const ART_MAGNET := 6
const ART_HEART := 7
const ART_FORCES := 8
const ART_FORMULA := 9
const RARITY_COMMON := "commune"
const RARITY_RARE := "rare"
const RARITY_INSOLITE := "insolite"

@export var card_id: String = ""
@export var display_name: String = ""
@export var description: String = ""
@export var rarity: String = RARITY_COMMON
@export var art_kind: int = ART_PERIODIC_TABLE
@export var art_texture_path: String = ""
