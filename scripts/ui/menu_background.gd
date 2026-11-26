class_name MenuBackground
extends SubViewportContainer

@export var environment: WorldEnvironment

@export_group("Réglages")
## Couleur du haut du ciel : accueil, puis Primaire, Secondaire, Supérieur.
@export var sky_top_colors: Array[Color] = [Color(0.56, 0.62, 0.92), Color(0.5, 0.72, 0.9), Color(0.56, 0.62, 0.92), Color(0.66, 0.56, 0.9)]
## Durée du changement de couleur du ciel, en secondes.
@export var sky_transition_duration := 0.6


func set_study_level(study_level_index: int) -> void:
	var sky := environment.environment.sky.sky_material as ProceduralSkyMaterial
	var tween := create_tween()
	tween.tween_property(sky, "sky_top_color", sky_top_colors[study_level_index + 1], sky_transition_duration)
