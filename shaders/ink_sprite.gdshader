shader_type canvas_item;

// Turns a hand-drawn sketch on a white background into a glowing "neon ink" sprite:
// white paper becomes transparent, the strokes get a tint and a soft outer glow.
// The node's modulate still applies, so damage/shield flashes keep working.

uniform vec4 ink_color : source_color = vec4(0.85, 0.95, 1.0, 1.0);
uniform bool keep_original_hue = false; // true = keep the drawing's own colours (brightened)
uniform vec4 glow_color : source_color = vec4(0.3, 0.75, 1.0, 1.0);
uniform float glow_radius = 4.0;        // In texture pixels.
uniform float glow_strength = 0.85;
uniform float ink_threshold = 0.15;     // How dark a pixel must be to count as ink.

varying vec4 vertex_modulate;

void vertex() {
	vertex_modulate = COLOR;
}

float ink_at(sampler2D tex, vec2 uv) {
	vec3 c = texture(tex, uv).rgb;
	float paper = min(min(c.r, c.g), c.b);   // White paper -> 1, any stroke -> lower.
	return smoothstep(ink_threshold, ink_threshold + 0.45, 1.0 - paper);
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float ink = ink_at(TEXTURE, UV);

	vec3 stroke;
	if (keep_original_hue) {
		vec3 c = tex.rgb;
		float mx = max(max(c.r, c.g), c.b);
		stroke = clamp(c / max(mx, 0.001), 0.0, 1.0) * 0.6 + vec3(0.4);
		stroke = mix(stroke, ink_color.rgb, 0.35);
	} else {
		stroke = ink_color.rgb;
	}

	// Soft glow: sample the ink mask in a ring around the pixel.
	float glow = 0.0;
	vec2 px = TEXTURE_PIXEL_SIZE * glow_radius;
	for (int i = 0; i < 12; i++) {
		float a = float(i) * 0.5236;
		vec2 dir = vec2(cos(a), sin(a));
		glow += ink_at(TEXTURE, UV + dir * px) * 0.6;
		glow += ink_at(TEXTURE, UV + dir * px * 2.0) * 0.4;
	}
	glow = clamp(glow / 12.0, 0.0, 1.0) * glow_strength;

	vec4 outc = mix(vec4(glow_color.rgb, glow), vec4(stroke, 1.0), ink);
	COLOR = outc * vertex_modulate;
}
