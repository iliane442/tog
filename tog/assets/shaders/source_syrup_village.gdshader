shader_type canvas_item;
render_mode unshaded;

uniform bool puits = false;

void fragment() {
	vec3 base = COLOR.rgb;
	float eau = smoothstep(0.025, 0.18, base.b - base.r) * smoothstep(0.03, 0.24, base.g - base.r);
	float t = TIME * 2.7;
	vec2 point = floor(UV * vec2(150.0, 100.0));
	float filet = sin(point.y * 0.65 - t + cos(point.x * 0.43));
	float reflet = sin(point.y * 0.39 + point.x * 0.16 + t * 0.76);
	vec3 courant = base * (0.95 + 0.12 * filet);
	courant = mix(courant, vec3(0.72, 0.99, 0.96), smoothstep(0.8, 1.0, reflet) * 0.36);
	if (puits) {
		vec2 ouverture = (UV - vec2(0.48, 0.654)) / vec2(0.237, 0.044);
		float profondeur = 1.0 - smoothstep(0.23, 0.43, max(base.r, max(base.g, base.b)));
		eau = (1.0 - smoothstep(0.74, 1.0, length(ouverture))) * profondeur;
		courant = base + vec3(0.0, 0.12, 0.16) * smoothstep(0.0, 1.0, reflet);
	}
	COLOR.rgb = mix(base, courant, eau);
}
