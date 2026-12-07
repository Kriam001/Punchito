shader_type canvas_item;

// Placeholder card illustration: glowing backdrop in the card's colour with a
// faint circuit grid and an emblem that depends on the card subtype.
//   emblem 0 = ATTACK  (spiky burst)
//   emblem 1 = ABILITY (shield)
//   emblem 2 = ENHANCEMENT (gear)
//   emblem -1 = none (cards draw their own illustration on top with CardArtIcon)

uniform vec4 main_color : source_color = vec4(1.0, 0.6, 0.1, 1.0);
uniform int emblem = 0;
uniform float aspect = 1.95;   // Width / height of the art box.
uniform float seed = 0.0;      // Desynchronises the animation between cards.

float sd_circle(vec2 p, float r) { return length(p) - r; }

float sd_star(vec2 p, float r, float spikes, float depth) {
	float a = atan(p.y, p.x);
	float k = r * (1.0 - depth * (0.5 + 0.5 * cos(a * spikes)));
	return length(p) - k;
}

float sd_shield(vec2 p) {
	p.y += 0.05;
	vec2 q = vec2(abs(p.x), p.y);
	float top = q.y + 0.28;                                // Flat top edge.
	float side = q.x - 0.26 + max(q.y, 0.0) * 0.15;        // Slightly narrowing sides.
	float tip = (q.x * 0.9 + q.y) - 0.33;                  // Pointed bottom.
	return max(max(-top, side), tip);
}

float sd_gear(vec2 p) {
	float a = atan(p.y, p.x);
	float teeth = smoothstep(-0.2, 0.2, cos(a * 8.0)) * 0.06;
	return max(length(p) - (0.24 + teeth), -(length(p) - 0.09));
}

void fragment() {
	vec2 p = UV - 0.5;
	p.x *= aspect;
	float t = TIME + seed * 10.0;

	vec3 base = main_color.rgb;
	vec3 dark = base * 0.18;

	// Radial glow background.
	float r = length(p);
	vec3 col = mix(base * 0.55, dark, smoothstep(0.0, 0.75, r));

	// Faint circuit grid.
	vec2 g = abs(fract(UV * vec2(aspect, 1.0) * 6.0) - 0.5);
	float grid = 1.0 - smoothstep(0.0, 0.03, min(g.x, g.y));
	col += base * grid * 0.08;

	// Slow scanline sweep.
	float sweep = exp(-pow((UV.y - fract(t * 0.15)) * 12.0, 2.0));
	col += base * sweep * 0.12;

	// Emblem (none when emblem < 0: a soft spotlight sits behind the drawn illustration).
	float d = 10.0;
	if (emblem < 0) {
		col += base * exp(-r * r * 9.0) * 0.25;
	} else if (emblem == 0) {
		d = sd_star(p, 0.36, 8.0, 0.45 + 0.03 * sin(t * 2.0));
	} else if (emblem == 1) {
		d = sd_shield(p);
	} else {
		vec2 rp = p;
		float ang = t * 0.4;
		rp = vec2(rp.x * cos(ang) - rp.y * sin(ang), rp.x * sin(ang) + rp.y * cos(ang));
		d = sd_gear(rp);
	}
	float fill = 1.0 - smoothstep(0.0, 0.01, d);
	float edge = 1.0 - smoothstep(0.0, 0.012, abs(d) - 0.008);
	float halo = exp(-max(d, 0.0) * 18.0);
	col += base * halo * 0.35;
	col = mix(col, base * 0.35 + vec3(0.05), fill * 0.85);
	col += mix(base, vec3(1.0), 0.55) * edge;

	COLOR = vec4(col, 1.0) * COLOR;
}
