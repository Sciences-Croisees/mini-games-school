@tool
class_name FloatingLabMaterials
extends RefCounted

const CRYSTAL_SHADER: Shader = preload("res://content/shaders/crystal_iridescent.gdshader")
const LIQUID_SHADER: Shader = preload("res://content/shaders/glowing_liquid.gdshader")

const GLASS_RENDER_PRIORITY := 1


static func clay_vertex_colored() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = 0.85
	material.metallic_specular = 0.3
	material.rim_enabled = true
	material.rim = 0.15
	material.rim_tint = 0.6
	return material


static func velvet_grass() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = 1.0
	material.metallic_specular = 0.2
	material.rim_enabled = true
	material.rim = 0.55
	material.rim_tint = 0.7
	return material


static func matte(color: Color, roughness: float = 0.9) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic_specular = 0.3
	return material


static func velvet(color: Color) -> StandardMaterial3D:
	var material := matte(color, 1.0)
	material.rim_enabled = true
	material.rim = 0.5
	material.rim_tint = 0.65
	return material


static func satin(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.38
	material.metallic_specular = 0.6
	material.clearcoat_enabled = true
	material.clearcoat = 0.35
	material.clearcoat_roughness = 0.25
	material.rim_enabled = true
	material.rim = 0.2
	material.rim_tint = 0.5
	return material


static func glossy(color: Color, metallic: float = 0.0) -> StandardMaterial3D:
	var material := satin(color)
	material.roughness = 0.18
	material.metallic = metallic
	material.clearcoat = 0.8
	material.clearcoat_roughness = 0.05
	return material


static func waxy(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.5
	material.metallic_specular = 0.45
	material.subsurf_scatter_enabled = true
	material.subsurf_scatter_strength = 0.35
	material.rim_enabled = true
	material.rim = 0.35
	material.rim_tint = 0.4
	return material


static func glass(tint: Color, opacity: float = 0.14) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(tint.r, tint.g, tint.b, opacity)
	material.roughness = 0.02
	material.metallic_specular = 1.0
	material.clearcoat_enabled = true
	material.clearcoat = 1.0
	material.clearcoat_roughness = 0.0
	material.rim_enabled = true
	material.rim = 0.4
	material.rim_tint = 0.2
	material.render_priority = GLASS_RENDER_PRIORITY
	return material


static func emissive(color: Color, energy: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = energy
	material.roughness = 0.3
	return material


static func crystal(hue_shift: float) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = CRYSTAL_SHADER
	material.set_shader_parameter("hue_shift", hue_shift)
	return material


static func liquid(color: Color, highlight: Color, opacity: float, glow: float, wobble: float = 0.0) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = LIQUID_SHADER
	material.set_shader_parameter("liquid_color", color)
	material.set_shader_parameter("highlight_color", highlight)
	material.set_shader_parameter("opacity", opacity)
	material.set_shader_parameter("glow", glow)
	material.set_shader_parameter("wobble_amount", wobble)
	return material
