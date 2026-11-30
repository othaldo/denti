shader_type canvas_item;
// The painted mass around the arena comes alive where it is painted
// (docs/ARENA_THEMES.md): parts are found by colour (hue range in degrees,
// minimum saturation and value) and animated in place. Floor colours are
// grey and never match a key.
//   pulse   - acid pools glow and wobble
//   shine   - a slow glint sweeps over gold or candy stripes
//   sparkle - now and then a small spot flashes (stars, crystal faces)
//   sway    - leaves rustle by a few texture pixels

// Key: x = hue from, y = hue to (degrees, from may be negative to wrap past
// red), z = minimum saturation, w = minimum value.
uniform vec4 pulse_key = vec4(0.0);
uniform float pulse = 0.0;
uniform float wobble = 0.0;
uniform vec4 shine_key = vec4(0.0);
uniform float shine = 0.0;
uniform vec4 sparkle_key = vec4(0.0);
uniform float sparkle = 0.0;
uniform vec4 sway_key = vec4(0.0);
uniform float sway = 0.0;

varying vec2 world;
// In fragment() COLOR already holds texture x modulate; sampling TEXTURE again
// needs the plain vertex colour, or the image is multiplied in twice (too dark).
varying vec4 tint;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	tint = COLOR;
}

vec3 hsv(vec3 c) {
	float high = max(c.r, max(c.g, c.b));
	float low = min(c.r, min(c.g, c.b));
	float span = high - low;
	float hue = 0.0;
	if (span > 0.0001) {
		if (high == c.r) hue = mod((c.g - c.b) / span, 6.0);
		else if (high == c.g) hue = (c.b - c.r) / span + 2.0;
		else hue = (c.r - c.g) / span + 4.0;
	}
	return vec3(hue * 60.0, high > 0.0 ? span / high : 0.0, high);
}

// Soft membership in a key, 0..1, for a colour already converted by hsv().
// Converting once per sample keeps the shader cheap on integrated GPUs.
float key_mask(vec3 c, float alpha, vec4 key) {
	if (key.y <= key.x || alpha < 0.5) return 0.0;
	float hue = c.x;
	if (key.x < 0.0 && hue > 180.0) hue -= 360.0;
	float in_hue = step(key.x, hue) * step(hue, key.y);
	return in_hue * smoothstep(key.z - 0.05, key.z + 0.05, c.y) * smoothstep(key.w - 0.04, key.w + 0.04, c.z);
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	vec4 color = base;
	vec3 base_hsv = hsv(base.rgb);
	vec3 color_hsv = base_hsv;
	// Leaves rustle: inside leaf pixels, show the texture shifted a little.
	if (sway > 0.0) {
		vec2 shift = vec2(sin(TIME * 2.1 + world.y * 0.045 + world.x * 0.013), cos(TIME * 1.7 + world.x * 0.04) * 0.5) * sway;
		vec4 moved = texture(TEXTURE, UV + shift * TEXTURE_PIXEL_SIZE);
		vec3 moved_hsv = hsv(moved.rgb);
		float leaf = max(key_mask(base_hsv, base.a, sway_key), key_mask(moved_hsv, moved.a, sway_key));
		color = mix(base, moved, leaf);
		if (leaf > 0.0) color_hsv = hsv(color.rgb);
	}
	// Pools glow and their surface wobbles.
	if (pulse > 0.0) {
		float pool = key_mask(color_hsv, color.a, pulse_key);
		if (wobble > 0.0 && pool > 0.0) {
			vec2 ripple = vec2(sin(TIME * 1.6 + world.y * 0.08), cos(TIME * 1.3 + world.x * 0.07)) * wobble;
			vec4 rippled = texture(TEXTURE, UV + ripple * TEXTURE_PIXEL_SIZE);
			color = mix(color, rippled, pool * key_mask(hsv(rippled.rgb), rippled.a, pulse_key));
		}
		float beat = 0.5 + 0.5 * sin(TIME * 2.2 + world.x * 0.004 + world.y * 0.006);
		color.rgb *= 1.0 + pulse * pool * beat;
	}
	// A slow diagonal glint sweeps over the key colour.
	if (shine > 0.0) {
		float band = fract((world.x + world.y * 0.6) / 700.0 - TIME * 0.16);
		float glint = smoothstep(0.0, 0.06, band) * (1.0 - smoothstep(0.06, 0.18, band));
		if (glint > 0.0) color.rgb += vec3(shine * glint * key_mask(color_hsv, color.a, shine_key));
	}
	// Small spots flash briefly, each cell on its own rhythm.
	if (sparkle > 0.0) {
		vec2 cell = floor(world / 96.0);
		float seed = hash(cell);
		vec2 centre = (cell + 0.2 + 0.6 * vec2(seed, hash(cell + 7.0))) * 96.0;
		float flash = pow(max(0.0, sin(TIME * (0.8 + seed * 0.9) + seed * 60.0)), 16.0);
		float spot = 1.0 - smoothstep(0.0, 40.0, distance(world, centre));
		if (flash * spot > 0.0) color.rgb += vec3(sparkle * flash * spot * key_mask(color_hsv, color.a, sparkle_key));
	}
	COLOR = color * tint;
}
