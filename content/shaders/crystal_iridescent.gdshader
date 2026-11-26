shader_type spatial;
render_mode blend_mix, cull_back, specular_schlick_ggx;

uniform vec3 base_tint : source_color = vec3(0.96, 0.94, 1.0);
uniform float iridescence = 0.75;
uniform float hue_shift = 0.0;
uniform float glow = 0.45;
uniform float refraction_strength = 0.035;
uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;

varying vec3 world_normal;

vec3 pastel_rainbow(float phase) {
	return 0.72 + 0.28 * cos(6.28318 * (vec3(0.0, 0.33, 0.67) + phase));
}

void vertex() {
	world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float fresnel = pow(1.0 - facing, 2.2);
	float phase = facing * 0.8 + dot(world_normal, vec3(0.35, 0.55, 0.25)) * 0.7 + hue_shift + TIME * 0.025;
	vec3 sheen = mix(vec3(1.0), pastel_rainbow(phase), iridescence);
	vec2 refracted_uv = SCREEN_UV + NORMAL.xy * refraction_strength;
	vec3 behind = textureLod(screen_texture, refracted_uv, 1.5).rgb;
	vec3 body = mix(behind * base_tint * sheen, base_tint * sheen, 0.45 + fresnel * 0.4);
	ALBEDO = body;
	ROUGHNESS = 0.05;
	METALLIC = 0.0;
	SPECULAR = 0.9;
	EMISSION = sheen * glow * (0.35 + fresnel * 1.2);
	ALPHA = 1.0;
}
