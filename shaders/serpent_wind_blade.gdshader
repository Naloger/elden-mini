shader_type spatial;
render_mode blend_add, depth_draw_opaque, cull_disabled, unshaded;

// Serpent-Hunter Great Serpent Hunt spectral wind-lance shader (driven by real Elden Ring s34060_a / s34041_a textures)
uniform sampler2D wind_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 core_color : source_color = vec3(1.0, 0.98, 0.85);
uniform vec3 wind_color : source_color = vec3(0.95, 0.84, 0.42);
uniform float scroll_speed = 3.8;
uniform float intensity = 3.2;
uniform float alpha_boost = 0.88;

void fragment() {
	vec2 uv1 = UV * vec2(1.5, 2.2) + vec2(0.0, -TIME * scroll_speed);
	vec2 uv2 = UV * vec2(2.4, 1.3) + vec2(TIME * scroll_speed * 0.45, -TIME * scroll_speed * 1.35);
	float w1 = texture(wind_tex, uv1).r;
	float w2 = texture(wind_tex, uv2).r;
	float swirl = clamp(w1 * 0.6 + w2 * 0.65, 0.0, 1.0);

	// Bright grazing-angle spectral wind rim + intense white-gold core
	float ndv = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float fresnel = pow(1.0 - ndv, 1.8);
	float core = smoothstep(0.25, 0.9, swirl);

	vec3 col = mix(wind_color, core_color, clamp(core * 0.75 + (1.0 - fresnel) * 0.35, 0.0, 1.0));
	ALBEDO = col * intensity * (0.45 + swirl * 0.85 + fresnel * 0.6);
	ALPHA = clamp((0.28 + swirl * 0.72 + fresnel * 0.35) * alpha_boost, 0.0, 1.0);
}
