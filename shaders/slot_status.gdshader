shader_type canvas_item;

// Full-slot status effects, drawn over the slot (and over a card placed in it).
//   mode 0 = BURNED   : flames rise from the bottom and lick along the whole frame.
//   mode 1 = POWERED  : electric arcs crawl around the frame, with flickering glow.
//   mode 2 = DISABLED : the slot is shut: dark glass with hazard stripes along the edge.
// The ColorRect is bigger than the slot by `margin` px on every side so effects can
// spill out of the frame.

uniform int mode = 0;
uniform vec2 rect_size = vec2(208.0, 256.0);   // Slot size in px.
uniform float margin = 26.0;
uniform float radius = 14.0;
uniform float strength = 1.0;                 // e.g. bigger fire for more burn stacks.

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
			   mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * noise(p);
		p *= 2.03;
		a *= 0.5;
	}
	return v;
}

// Signed distance to the rounded slot rectangle (negative inside).
float sd_rrect(vec2 p, vec2 half_size, float r) {
	vec2 q = abs(p) - half_size + r;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

void fragment() {
	vec2 full = rect_size + 2.0 * margin;
	vec2 p = UV * full - full * 0.5;           // px, origin at the slot centre
	vec2 half_size = rect_size * 0.5;
	float d = sd_rrect(p, half_size, radius);
	float t = TIME;
	vec4 col = vec4(0.0);

	if (mode == 0) {
		// ── Fire ──
		float h = clamp((half_size.y - p.y) / rect_size.y, -0.2, 1.2);   // 0 = bottom edge, 1 = top
		vec2 q = vec2(p.x * 0.035, p.y * 0.03 + t * 1.9);
		float n = fbm(q) * 0.7 + fbm(q * 2.3 + vec2(3.1, t * 0.7)) * 0.45;
		// Tall flames at the bottom, a burning band all around the frame.
		float bottom = 1.0 - smoothstep(0.0, 0.3 * strength, h);
		float frame = exp(-abs(d) / 12.0) * 0.9;
		float outside = d > 0.0 ? exp(-d / (10.0 + 10.0 * (1.0 - clamp(h, 0.0, 1.0)))) : 1.0;
		float heat = max(bottom, frame) * outside;
		float f = clamp((n * 1.35 - (1.0 - heat) * 0.95) * 1.7, 0.0, 1.0);
		vec3 c = mix(vec3(0.9, 0.12, 0.02), vec3(1.0, 0.55, 0.08), smoothstep(0.15, 0.55, f));
		c = mix(c, vec3(1.0, 0.92, 0.55), smoothstep(0.65, 1.0, f));
		float a = smoothstep(0.05, 0.45, f) * 0.85;
		// Deep inside the slot (over the card) the flames are see-through so the text stays readable.
		a *= mix(1.0, 0.45, smoothstep(10.0, 30.0, -d));
		// Warm tint over the whole inside so the slot reads as "on fire".
		a = max(a, d < 0.0 ? 0.08 + 0.04 * sin(t * 7.0 + p.y * 0.05) : 0.0);
		col = vec4(c, a);
	} else if (mode == 1) {
		// ── Electricity ──
		float ang = atan(p.y, p.x);
		float flick = floor(t * 14.0);
		float jitter = (noise(vec2(ang * 9.0, flick)) - 0.5) * 14.0
				+ (noise(vec2(ang * 31.0, flick * 1.7)) - 0.5) * 6.0;
		float arc = exp(-abs(d - 2.0 + jitter) / 1.3);
		float arc2 = exp(-abs(d + 7.0 - jitter * 0.6) / 1.0) * step(0.55, noise(vec2(ang * 5.0, flick + 9.0)));
		float glow = exp(-abs(d) / 9.0) * (0.45 + 0.25 * sin(t * 20.0));
		vec3 c = mix(vec3(0.55, 0.3, 1.0), vec3(0.85, 0.95, 1.0), clamp(arc + arc2, 0.0, 1.0));
		float a = clamp(arc * 0.95 + arc2 * 0.8 + glow * 0.5, 0.0, 1.0);
		// Faint violet charge inside.
		a = max(a, d < 0.0 ? 0.07 + 0.04 * step(0.5, noise(vec2(flick, 2.0))) : 0.0);
		col = vec4(c, a);
	} else {
		// ── Locked ──
		if (d < 0.0) {
			float band = 1.0 - smoothstep(10.0, 13.0, -d);
			float stripe = step(0.5, fract((p.x + p.y) / 22.0));
			vec3 hazard = mix(vec3(0.05, 0.05, 0.06), vec3(1.0, 0.78, 0.15), stripe);
			vec3 c = mix(vec3(0.03, 0.03, 0.06), hazard, band);
			col = vec4(c, mix(0.72, 0.9, band));
		}
		float rim = exp(-abs(d) / 2.5);
		col = mix(col, vec4(1.0, 0.3, 0.3, 1.0), rim * 0.6);
	}
	COLOR = col;
}
