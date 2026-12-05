shader_type canvas_item;
render_mode unshaded;

uniform sampler2D texture_mer : source_color, filter_nearest, repeat_enable;
// Le canal rouge délimite l'eau et le bleu dessine le ressac.
uniform sampler2D masque_eau : filter_nearest, repeat_disable;
uniform sampler2D profil_marin : filter_linear, repeat_disable;
uniform vec2 origine_profondeur;
uniform vec2 taille_profondeur = vec2(1.0);
uniform vec2 centre_bassin;
uniform vec2 rayon_bassin = vec2(1.0);
uniform bool fond_marin = false;

varying vec2 position_monde;

void vertex() {
	position_monde = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec4 sol = fond_marin ? vec4(1.0) : texture(TEXTURE, UV);
	vec3 masque = fond_marin ? vec3(1.0, 0.0, 0.0) : texture(masque_eau, UV).rgb;
	vec2 point = floor(position_monde / 2.0) * 2.0;
	float t = TIME;
	float houle = sin(dot(point, vec2(0.021, 0.039)) - t * 1.8);
	vec2 courant = point + vec2(t * 15.0 + houle * 6.0, -t * 10.0 + houle * 3.0);
	vec3 mer = texture(texture_mer, courant / 162.0).rgb;
	float rides = sin(dot(point, vec2(0.045, 0.074)) - t * 2.5);
	float reflet = smoothstep(0.72, 0.985, rides) *
			smoothstep(-0.15, 0.81, sin(dot(point, vec2(0.012, -0.025)) + houle + t * 0.8));
	mer = mer * (0.96 + 0.09 * houle) + vec3(0.09, 0.22, 0.22) * reflet;
	vec3 turquoise = mer * 0.72 + vec3(0.06, 0.30, 0.28);

	vec2 fond_uv = (position_monde - origine_profondeur) / taille_profondeur;
	float profondeur = texture(profil_marin, fond_uv).r;
	float relief = sin(dot(position_monde, vec2(0.012, -0.009))) * 0.038
			+ cos(dot(position_monde, vec2(0.017, 0.021))) * 0.023;
	float hauts_fonds = 1.0 - smoothstep(0.07, 0.92, profondeur + relief);
	float bassin = 1.0 - smoothstep(0.78, 1.40, length((position_monde - centre_bassin) / rayon_bassin));
	hauts_fonds = mix(hauts_fonds, 0.96, bassin * 0.72);
	vec3 eau = mix(mer, turquoise, hauts_fonds);

	float front = 0.62 + sin(t * 1.75 + dot(point, vec2(0.019, 0.011))) * 0.19;
	float ecume = (1.0 - smoothstep(0.035, 0.19, abs(masque.b - front))) *
			smoothstep(-0.65, 0.75, sin(point.x * 0.042 - point.y * 0.026 + t));
	eau = mix(eau, vec3(0.88, 0.99, 0.93), ecume * 0.8);
	COLOR = vec4(mix(sol.rgb, eau, masque.r), sol.a);
}
