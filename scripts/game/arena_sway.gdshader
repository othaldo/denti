shader_type canvas_item;
// Arena boundary objects (docs/ARENA_THEMES.md): above the knee the object
// bends sideways in the wind, the part below stays put. One shared material
// per flexibility level keeps the bodies batched; the phase comes from the
// object's world position, so neighbours never move in lockstep.

// Sideways shift of the top edge in texture pixels.
uniform float amount = 16.0;
// Radians per second.
uniform float speed = 1.8;
// Rigid share of the height, measured from the foot.
uniform float knee = 0.5;
// Painted cell height in texture pixels.
uniform float height = 512.0;
// Scenery mute: share of grey mixed in, then a multiplicative tint.
uniform float desaturate = 0.0;
uniform vec4 tint : source_color = vec4(1.0);
// In fragment() COLOR already holds texture x modulate; sampling TEXTURE again
// needs the plain vertex colour, or the image is multiplied in twice (too dark).
varying vec4 vertex_color;

void vertex() {
	vertex_color = COLOR;
	// Bodies are pivoted at their foot: higher vertices have more negative y.
	float rise = clamp(-VERTEX.y / height, 0.0, 1.0);
	float bend = clamp((rise - knee) / (1.0 - knee), 0.0, 1.0);
	vec2 origin = MODEL_MATRIX[3].xy;
	float phase = origin.x * 0.013 + origin.y * 0.007;
	float wind = sin(TIME * speed + phase) + 0.35 * sin(TIME * speed * 2.3 + phase * 1.7);
	VERTEX.x += wind * amount * bend;
}

void fragment() {
	vec4 color = texture(TEXTURE, UV) * vertex_color;
	float grey = dot(color.rgb, vec3(0.299, 0.587, 0.114));
	color.rgb = mix(color.rgb, vec3(grey), desaturate) * tint.rgb;
	COLOR = color;
}
