shader_type canvas_item;
// Cosmetic weapon finishes from lifetime kill ranks. Only the held weapon is
// tinted; projectiles and hit effects keep their combat colors.
// mode: 1 Politur, 2 Perlmutt, 3 Goldkrone, 4 Heiligenschein.

uniform int mode = 1;
uniform float strength : hint_range(0.0, 1.0) = 1.0;
// In fragment() COLOR already holds texture x modulate; sampling TEXTURE again
// needs the plain vertex colour, or the image is multiplied in twice (too dark).
varying vec4 vertex_color;

void vertex() {
	vertex_color = COLOR;
}

float luminance(vec3 color) {
	return dot(color, vec3(0.299, 0.587, 0.114));
}

// A narrow diagonal highlight that crosses the weapon every few seconds.
float sweep(vec2 uv, float period, float width) {
	float phase = fract(TIME / period) * 2.6 - 0.8;
	float d = abs((uv.x + uv.y) * 0.5 - phase);
	return smoothstep(width, 0.0, d);
}

vec3 gold_map(float lum) {
	vec3 deep = vec3(0.42, 0.22, 0.06);
	vec3 mid = vec3(0.96, 0.70, 0.18);
	vec3 light = vec3(1.0, 0.95, 0.66);
	return lum < 0.55 ? mix(deep, mid, lum / 0.55) : mix(mid, light, (lum - 0.55) / 0.45);
}

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	vec3 color = base.rgb;
	float lum = luminance(color);
	if (mode == 1) {
		color += vec3(1.0, 0.98, 0.92) * sweep(UV, 2.8, 0.06) * 0.55 * base.a;
		color = mix(color, color * 1.06 + 0.03, 0.6);
	} else if (mode == 2) {
		float hue = UV.x * 2.2 + UV.y * 1.4 + TIME * 0.25;
		vec3 sheen = 0.62 + 0.38 * cos(6.2831 * (hue + vec3(0.0, 0.33, 0.67)));
		color = mix(color, color * sheen * 1.12 + 0.04, 0.32 + 0.22 * lum);
		color += vec3(1.0) * sweep(UV, 3.4, 0.05) * 0.35 * base.a;
	} else if (mode == 3) {
		color = mix(color, gold_map(lum), 0.72);
		color += vec3(1.0, 0.92, 0.6) * sweep(UV, 2.4, 0.07) * 0.6 * base.a;
	}
	if (mode == 4) {
		// Radiant ivory-white light instead of a second gold: pale and bright.
		vec3 holy = mix(vec3(0.78, 0.64, 0.4), vec3(1.0, 0.98, 0.9), smoothstep(0.15, 0.85, lum));
		color = mix(base.rgb, holy, 0.68) + 0.05;
		color += vec3(1.0, 0.95, 0.75) * sweep(UV, 2.0, 0.08) * 0.5 * base.a;
		// Pulsing inner rim: weapon textures are tightly cropped, so the glow
		// sits just inside the silhouette.
		float inner = 1.0;
		for (int i = 0; i < 8; i++) {
			float angle = float(i) * 0.785398;
			inner = min(inner, texture(TEXTURE, UV + vec2(cos(angle), sin(angle)) * 0.03).a);
		}
		float pulse = 0.6 + 0.4 * sin(TIME * 2.4);
		color = mix(color, vec3(1.0, 0.9, 0.5), clamp(base.a - inner, 0.0, 1.0) * pulse * 0.85);
		// Tiny twinkles that drift across the weapon.
		vec2 cell = floor(UV * 7.0);
		float seed = fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453);
		float twinkle = pow(max(sin(TIME * 3.0 + seed * 40.0), 0.0), 16.0) * step(0.7, seed);
		color += vec3(1.0, 0.97, 0.85) * twinkle * 0.8 * base.a;
	}
	vec4 result = vec4(mix(base.rgb, color, strength), base.a);
	COLOR = result * vertex_color;
}
