@tool
class_name CryptoData
extends MiniGameData

@export_range(0.0, 1.0, 0.01) var hidden_letter_ratio: float = 0.4
@export var phrases: Array[CryptoPhraseData] = []
