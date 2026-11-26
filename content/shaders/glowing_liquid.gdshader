shader_type spatial;
render_mode blend_mix, cull_back, depth_draw_opaque, specular_schlick_ggx;

uniform vec3 liquid_color : source_color = vec3(0.45, 0.15, 0.7);
uniform vec3 highlight_color : source_color = vec3(0.95, 0.6, 0.95);
uniform float opacity = 0.8;
uniform float glow = 0.6;
uniform float wobble_amount = 0.0;
uniform float swirl_speed = 0.6;

varying vec3 world_position;

void vertex() {
	float wave = sin(VERTEX.x * 4.0 + TIME * 1.7) * cos(VERTEX.z * 3.5 + TIME * 1.3);
	VERTEX += NORMAL * wave * wobble_amount;
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float swirl = sin(world_position.y * 9.0 - TIME * swirl_speed * 3.0 + sin(world_position.x * 6.0 + TIME * swirl_speed) * 1.5) * 0.5 + 0.5;
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = mix(liquid_color, highlight_color, swirl * 0.3 + fresnel * 0.6);
	ROUGHNESS = 0.1;
	SPECULAR = 0.75;
	EMISSION = mix(liquid_color, highlight_color, swirl) * glow * (0.55 + swirl * 0.45);
	ALPHA = mix(opacity, 1.0, fresnel);
}
