shader_type canvas_item;
// The arena floor with its light/dark variation and light in one pass. The
// overlay is baked once per layout (DentiArena._overlay_image) with
// premultiplied colour, so it equals the two blended layers it replaces
// without shading every floor pixel three times.

uniform sampler2D overlay : filter_linear, repeat_disable;
// Floor UV of the overlay's top-left corner and the UV span it covers.
uniform vec2 overlay_origin = vec2(0.0);
uniform vec2 overlay_span = vec2(1.0);

// Vertex colour without the texture: COLOR in fragment() already holds both.
varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec4 floor_color = texture(TEXTURE, UV);
	vec4 light = texture(overlay, (UV - overlay_origin) / overlay_span);
	COLOR = vec4(floor_color.rgb * (1.0 - light.a) + light.rgb, floor_color.a) * tint;
}
