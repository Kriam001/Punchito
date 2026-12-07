shader_type canvas_item;

// Procedural arena backdrop: dusky "scrapyard lab" wall above the horizon,
// a perspective grid floor below it and a soft vignette around the edges.

uniform vec4 sky_top : source_color = vec4(0.055, 0.065, 0.11, 1.0);
uniform vec4 sky_bottom : source_color = vec4(0.13, 0.15, 0.24, 1.0);
uniform vec4 floor_near : source_color = vec4(0.035, 0.04, 0.07, 1.0);
uniform vec4 floor_far : source_color = vec4(0.09, 0.10, 0.17, 1.0);
uniform vec4 grid_color : source_color = vec4(0.35, 0.55, 1.0, 1.0);
uniform vec4 horizon_glow : source_color = vec4(1.0, 0.55, 0.2, 1.0);
uniform float horizon = 0.38;          // Horizon height (0 = top, 1 = bottom).
uniform float grid_strength = 0.18;
uniform float aspect = 1.7778;         // Width / height of the rect.
uniform float scroll_speed = 0.04;     // Gentle forward scroll of the floor grid.
uniform float vignette = 0.55;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 uv = UV;
	vec3 col;

	if (uv.y < horizon) {
		// Wall: vertical gradient with faint panel seams and rivets.
		float t = uv.y / horizon;
		col = mix(sky_top.rgb, sky_bottom.rgb, smoothstep(0.0, 1.0, t));

		vec2 panel_uv = vec2(uv.x * aspect, uv.y) * vec2(5.0, 5.0);
		vec2 cell = fract(panel_uv);
		float seam = step(cell.x, 0.012) + step(cell.y, 0.02);
		col += vec3(0.02, 0.025, 0.04) * clamp(seam, 0.0, 1.0);
		float rivet = 1.0 - smoothstep(0.0, 0.02, length(cell - vec2(0.06, 0.1)));
		col += vec3(0.05, 0.06, 0.09) * rivet;

		// Small blinking indicator lights on the wall panels.
		vec2 lp = vec2(uv.x * aspect, uv.y) * 40.0;
		vec2 g = floor(lp);
		float h = hash(g);
		float dot_mask = 1.0 - smoothstep(0.04, 0.09, length(fract(lp) - 0.5));
		float tw = 0.5 + 0.5 * sin(TIME * (1.0 + h * 3.0) + h * 20.0);
		vec3 light_col = mix(vec3(0.4, 0.8, 1.0), vec3(1.0, 0.6, 0.25), step(0.5, fract(h * 7.0)));
		col += light_col * step(0.985, h) * dot_mask * tw * 0.8;
	} else {
		// Floor: perspective grid that converges toward the horizon.
		float d = (uv.y - horizon) / (1.0 - horizon);   // 0 at horizon, 1 at bottom
		col = mix(floor_far.rgb, floor_near.rgb, smoothstep(0.0, 1.0, d));

		float depth = 1.0 / max(d, 0.02);
		float gx = (uv.x - 0.5) * aspect * depth * 1.4;
		float gz = depth * 0.9 + TIME * scroll_speed * 10.0;
		vec2 grid = abs(fract(vec2(gx, gz)) - 0.5);
		vec2 fw = fwidth(vec2(gx, gz));
		// grid is 0.5 exactly on a grid line; antialias with the screen-space derivative.
		float line_x = 1.0 - smoothstep(0.0, fw.x * 1.5, 0.5 - grid.x);
		float line_z = 1.0 - smoothstep(0.0, fw.y * 1.5, 0.5 - grid.y);
		float lines = max(line_x, line_z);
		float fade = smoothstep(0.0, 0.25, d) * (1.0 - smoothstep(0.6, 1.0, d) * 0.6);
		col += grid_color.rgb * lines * grid_strength * fade;
	}

	// Warm glow line along the horizon where the fighters stand.
	float hd = abs(uv.y - horizon);
	col += horizon_glow.rgb * (exp(-hd * 140.0) * 0.35 + exp(-hd * 18.0) * 0.06);

	// Vignette.
	vec2 v = uv - 0.5;
	v.x *= aspect * 0.6;
	col *= 1.0 - vignette * smoothstep(0.35, 0.95, length(v));

	COLOR = vec4(col, 1.0);
}
