class_name OrbitPivot
extends Node3D

@export_group("Réglages")
## Vitesse de rotation autour de l'île, en degrés par seconde.
@export var degrees_per_second := 6.0


func _process(delta: float) -> void:
	rotate_y(deg_to_rad(degrees_per_second) * delta)
