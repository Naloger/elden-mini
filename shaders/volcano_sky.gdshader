shader_type sky;

// Volcano Manor / Mt. Gelmir Caldera Skybox Shader (Mobile-friendly procedural volcanic ash & magma horizon glow)
uniform vec3 zenith_color : source_color = vec3(0.045, 0.014, 0.012);
uniform vec3 mid_smoke_color : source_color = vec3(0.16, 0.045, 0.025);
uniform vec3 horizon_glow_color : source_color = vec3(0.72, 0.21, 0.045);
uniform vec3 ember_core_color : source_color = vec3(1.0, 0.44, 0.09);
uniform float cloud_speed = 0.015;
uniform float smoke_density = 0.65;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float noise2d(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
	// Mobile-fast 2-octave volcanic cloud noise (2x fewer ALU ops per sky pixel!)
	float v = 0.62 * noise2d(p);
	v += 0.38 * noise2d(p * 2.07 + vec2(13.1, 7.7));
	return v;
}

void sky() {
	vec3 dir = normalize(EYEDIR);
	float y = dir.y;

	// Cylindrical / spherical projection for swirling volcanic ash clouds
	float az = atan(dir.x, dir.z);
	vec2 uv_cloud = vec2(az * 1.6, clamp(y, -0.3, 1.0) * 3.2);
	float t = TIME * cloud_speed;
	float n1 = fbm(uv_cloud + vec2(t * 0.7, -t * 0.45));
	float n2 = fbm(uv_cloud * 2.1 - vec2(t * 0.4, t * 0.8) + n1 * 0.65);
	float ash = clamp(n1 * 0.6 + n2 * 0.4, 0.0, 1.0);

	// Base vertical caldera gradient: blazing magma horizon -> murky ash mid -> dark volcanic zenith
	float h_band = exp(-abs(y - 0.03) * 4.2);
	float upper_t = clamp(y * 1.35, 0.0, 1.0);
	vec3 col = mix(mid_smoke_color, zenith_color, pow(upper_t, 0.8));

	// Add dramatic billowing smoky caldera clouds lit from below by the lava lake
	float cloud_mask = smoothstep(0.28, 0.78, ash);
	float underlit = cloud_mask * smoothstep(0.95, -0.05, y);
	vec3 cloud_lit = mix(vec3(0.45, 0.11, 0.03), ember_core_color * 0.9, smoothstep(0.55, 0.88, ash));
	col = mix(col, cloud_lit, underlit * smoke_density * 0.85);
	// Dark volcanic ash silhouettes for rich sky depth
	float dark_billow = smoothstep(0.52, 0.85, n2) * smoothstep(0.05, 0.45, y);
	col *= (1.0 - dark_billow * 0.45);

	// Fiery magma glow band hugging the horizon & caldera rift behind Rykard (-Z)
	float boss_azimuth = pow(max(0.0, dot(normalize(vec2(dir.x, dir.z)), vec2(0.0, -1.0))), 2.2);
	float lava_horizon = h_band * (0.75 + 0.55 * ash + 0.65 * boss_azimuth);
	col += horizon_glow_color * lava_horizon * 1.05;
	col += ember_core_color * exp(-abs(y + 0.01) * 11.0) * (0.5 + 0.65 * boss_azimuth) * 0.75;

	// Subtle drifting glowing ash flecks high in the cavern air
	vec2 spark_uv = vec2(az * 14.0, y * 18.0 - TIME * 0.12);
	float spark = smoothstep(0.955, 0.992, noise2d(spark_uv)) * smoothstep(0.0, 0.25, y) * smoothstep(0.75, 0.25, y);
	col += ember_core_color * spark * 1.1;

	// Below horizon: deep basalt lava reflection
	if (y < 0.0) {
		col = mix(col, vec3(0.22, 0.05, 0.015), smoothstep(0.0, -0.35, y));
	}

	COLOR = col;
}
