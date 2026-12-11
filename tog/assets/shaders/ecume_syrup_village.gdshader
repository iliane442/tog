shader_type canvas_item;
render_mode unshaded;

void fragment() {
	vec2 pixel = floor(UV * vec2(0.65, 26.0)) / vec2(0.65, 26.0);
	float phase = TIME * 1.35;
	float variation = sin(pixel.x * 0.099 - phase) * 0.067;
	float retour = 0.36 + sin(phase + pixel.x * 0.018) * 0.15 + variation;
	float ligne = 1.0 - smoothstep(0.014, 0.083, abs(pixel.y - retour));
	float ressac = 1.0 - smoothstep(0.01, 0.10, abs(pixel.y - 0.14 - variation));
	float frange = 1.0 - smoothstep(0.027, 0.10, abs(pixel.y - retour - 0.14));
	float rupture = smoothstep(-0.88, 0.48, sin(pixel.x * 0.24 + phase) + sin(pixel.x * 0.67) * 0.36);
	vec3 turquoise = vec3(0.16, 0.78, 0.75);
	vec3 mousse = vec3(0.88, 0.98, 0.94);
	float blanc = max(ligne * rupture, ressac * 0.46);
	COLOR = vec4(mix(turquoise, mousse, blanc),
			max(0.32 * (1.0 - pixel.y), max(blanc * 0.88, frange * rupture * 0.26)));
}
