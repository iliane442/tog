shader_type canvas_item;
render_mode unshaded;

varying vec2 position_plan;

void vertex() {
	position_plan = VERTEX;
}

vec2 pente_butte(vec2 point, vec2 centre, vec2 rayon, float hauteur) {
	vec2 ecart = (point - centre) / rayon;
	float profil = max(0.0, 1.0 - dot(ecart, ecart));
	return -4.0 * hauteur * profil * ecart / rayon;
}

void fragment() {
	vec2 point = floor(position_plan);
	vec2 pente = pente_butte(point, vec2(586.0, 172.0), vec2(188.0, 96.0), 22.0);
	pente += pente_butte(point, vec2(779.0, 163.0), vec2(151.0, 75.0), 19.0);
	pente += pente_butte(point, vec2(989.0, 258.0), vec2(141.0, 80.0), 22.0);
	pente += pente_butte(point, vec2(228.0, 421.0), vec2(156.0, 76.0), 19.0);
	pente += pente_butte(point, vec2(647.0, 794.0), vec2(201.0, 67.0), 19.0);
	pente += pente_butte(point, vec2(1045.0, 701.0), vec2(125.0, 62.0), 12.0);
	pente += pente_butte(point, vec2(1332.0, 427.0), vec2(172.0, 107.0), 28.0);
	pente += pente_butte(point, vec2(1390.0, 567.0), vec2(168.0, 81.0), 19.0);
	pente += pente_butte(point, vec2(1392.0, 729.0), vec2(185.0, 77.0), 21.0);
	pente += pente_butte(point, vec2(1119.0, 172.0), vec2(128.0, 59.0), 14.0);
	pente += 0.036 * vec2(sin(point.x * 0.073 + point.y * 0.029),
			cos(point.y * 0.12 - point.x * 0.016));

	float lumiere = clamp(dot(pente, vec2(0.66, 0.75)) * 1.2, -0.37, 0.32);
	COLOR.rgb *= 1.0 + lumiere;
	COLOR.rgb += vec3(0.17, 0.11, 0.025) * max(lumiere, 0.0);
}
