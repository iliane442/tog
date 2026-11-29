uniform bool marche_active = false;
uniform int profil_marche = 0;
uniform vec4 silhouette_marche = vec4(0.0);
uniform vec2 direction_marche = vec2(0.0, 1.0);
uniform float phase_marche = 0.0;

const float MARGE_MARCHE = 12.0;

vec2 decalage_marche(vec2 pixel) {
	vec2 dans_silhouette = (pixel - silhouette_marche.xy) / silhouette_marche.zw;
	float x = dans_silhouette.x - 0.5;
	float y = dans_silhouette.y;
	float cote = smoothstep(-0.12, 0.12, x) * 2.0 - 1.0;
	float oscillation = sin(phase_marche);
	float pas = cote * oscillation;
	float hauteur = silhouette_marche.w;
	vec2 decalage = vec2(0.0);
	// Les profils correspondent aux valeurs de Profil dans animation_marche_ennemi.gd.
	if (profil_marche == 1) {
		// Les pieds se lèvent à tour de rôle et les bras balancent en sens inverse.
		float jambes = smoothstep(0.59, 0.94, y);
		float bras = smoothstep(0.20, 0.46, abs(x)) * smoothstep(0.28, 0.50, y)
				* (1.0 - smoothstep(0.67, 0.88, y));
		decalage.x = jambes * pas * (2.0 + direction_marche.x * 3.0)
				- bras * pas * (2.0 + abs(direction_marche.x) * 2.0);
		decalage.y = -jambes * max(0.0, pas) * min(6.0, hauteur * 0.083)
				- abs(oscillation) * 2.0 + bras * pas * 2.0;
	} else if (profil_marche == 2) {
		float pattes = smoothstep(0.63, 0.96, y);
		float cadence = mix(pas, -pas, smoothstep(0.68, 0.85, y));
		decalage.x = pattes * cadence * 5.0 + oscillation * (1.0 - pattes) * 1.5;
		decalage.y = -pattes * max(0.0, cadence) * 5.0 - abs(oscillation) * 2.0;
	} else if (profil_marche == 3) {
		float pattes = smoothstep(0.52, 0.90, y) * smoothstep(0.12, 0.45, abs(x));
		float pinces = smoothstep(0.16, 0.43, abs(x)) * (1.0 - smoothstep(0.39, 0.64, y));
		decalage.x = pattes * oscillation * 5.0;
		decalage.y = -pattes * max(0.0, pas) * 5.0 - pinces * pas * 4.0 - abs(oscillation);
	} else if (profil_marche == 4) {
		float ailes = smoothstep(0.12, 0.53, abs(x));
		decalage.x = cote * ailes * cos(phase_marche) * 3.0;
		decalage.y = ailes * oscillation * 9.0 - 3.0 - cos(phase_marche) * 2.0;
	} else if (profil_marche == 5) {
		float hauteur_bond = (1.0 - cos(phase_marche)) * 0.5;
		decalage.x = -x * hauteur_bond * 4.0 + (1.0 - y) * direction_marche.x * oscillation * 3.0;
		decalage.y = -hauteur_bond * 7.0 + (0.55 - y) * oscillation * 3.0;
	} else if (profil_marche == 6) {
		decalage.x = sin(phase_marche + y * 5.0) * mix(5.5, 2.5, smoothstep(0.2, 0.9, y));
		decalage.y = sin(phase_marche + x * 6.0) * 2.0;
	}
	return round(decalage);
}

float masque_sprite(vec2 uv, bool verifier_bords) {
	bool hors_texture = any(lessThan(uv, vec2(0.0))) || any(greaterThanEqual(uv, vec2(1.0)));
	return verifier_bords && hors_texture ? 0.0 : 1.0;
}
