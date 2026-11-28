shader_type spatial;
render_mode cull_disabled;

// Rykard Blasphemous Magma & Tormented Souls VFX shader (real Elden Ring s84005_a & s44010_a textures)
// Tuned for rich volcanic obsidian crust + glowing crimson-orange magma veins (never blown-out yellow!)
uniform sampler2D surface_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D souls_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 crust_color : source_color = vec3(0.07, 0.02, 0.015);
uniform vec3 magma_color : source_color = vec3(0.92, 0.14, 0.015);
uniform vec3 core_color : source_color = vec3(1.0, 0.42, 0.05);
uniform float flow_speed = 0.85;
uniform float glow_strength = 1.65;
uniform float soul_mix = 0.45;
uniform float fade_top = 0.0;

void fragment() {
	vec2 uv_rock = UV * vec2(1.8, 1.8) + vec2(TIME * flow_speed * 0.18, -TIME * flow_speed * 0.45);
	vec2 uv_soul = UV * vec2(2.0, 1.5) + vec2(sin(TIME * 0.8) * 0.12, -TIME * flow_speed * 0.85);
	vec3 rock = texture(surface_tex, uv_rock).rgb;
	float soul = texture(souls_tex, uv_soul).r;

	float rock_luma = dot(rock, vec3(0.35, 0.45, 0.20));
	// Dark basalt plates with glowing magma fissures and eerie crimson-orange tormented souls
	float fissure = smoothstep(0.42, 0.78, 1.0 - rock_luma);
	float soul_glow = smoothstep(0.35, 0.85, soul) * soul_mix;
	float heat = clamp(fissure * 0.75 + soul_glow, 0.0, 1.0);
	float hot = smoothstep(0.65, 0.96, heat);

	ALBEDO = mix(crust_color * (0.5 + rock * 0.9), magma_color * 0.7, heat * 0.55);
	ROUGHNESS = mix(0.86, 0.28, heat);
	METALLIC = 0.08;
	EMISSION = mix(magma_color, core_color, hot) * heat * glow_strength;

	if (fade_top > 0.5) {
		float v_fade = smoothstep(0.0, 0.18, UV.y) * smoothstep(1.0, 0.45, UV.y);
		float edge_alpha = clamp((0.25 + heat * 0.85) * v_fade, 0.0, 1.0);
		ALPHA = edge_alpha;
	}
}
