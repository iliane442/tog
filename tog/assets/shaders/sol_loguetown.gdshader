shader_type canvas_item;
render_mode unshaded;

uniform sampler2D donnees : filter_nearest, repeat_disable;
uniform sampler2D mer : source_color, filter_nearest, repeat_enable;
uniform sampler2D roche : source_color, filter_nearest, repeat_enable;
uniform sampler2D paves : source_color, filter_nearest, repeat_enable;
uniform sampler2D dalles : source_color, filter_nearest, repeat_enable;
uniform sampler2D place : source_color, filter_nearest, repeat_enable;
uniform sampler2D parc : source_color, filter_nearest, repeat_enable;
uniform sampler2D bois : source_color, filter_nearest, repeat_enable;
uniform vec2 origine;
varying vec2 position_sol;

void vertex() {
	position_sol = VERTEX;
}

int terrain(vec2 point) {
	ivec2 cellule = ivec2(floor(point));
	ivec2 taille = textureSize(donnees, 0);
	if (any(lessThan(cellule, ivec2(0))) || any(greaterThanEqual(cellule, taille))) {
		return 0;
	}
	return int(round(texelFetch(donnees, cellule, 0).r * 8.0));
}

bool terre(vec2 p) {
	int type = terrain(p);
	return type > 0 && type != 8;
}

bool rive(vec2 p, float rayon) {
	return terre(p + vec2(rayon, 0.0)) || terre(p - vec2(rayon, 0.0))
		|| terre(p + vec2(0.0, rayon)) || terre(p - vec2(0.0, rayon));
}

void fragment() {
	vec2 p = (floor(position_sol / 2.0) * 2.0 - origine) / 64.0;
	int type = terrain(p);
	float variation = sin(p.x * 0.34 + p.y * 0.21) * sin(p.y * 0.28 - p.x * 0.23);
	vec3 couleur;
	if (type == 0) {
		float phase = floor(TIME * 8.0) / 8.0;
		vec2 vague = vec2(p.x, p.y) * 0.53 + vec2(0.028, 0.015) * phase;
		couleur = texture(mer, vague).rgb * vec3(0.76, 0.95, 1.02);
		vec2 bord = p + 0.10 * vec2(sin(p.y * 13.0), sin(p.x * 11.0));
		if (rive(bord, 1.05)) {
			couleur = mix(couleur, vec3(0.17, 0.58, 0.61), 0.32 + variation * 0.12);
		}
		if (rive(bord, 0.14)) {
			float ecume = 0.26 + 0.24 * sin((p.x + p.y) * 18.0 - phase * 3.2);
			couleur = mix(couleur, vec3(0.72, 0.87, 0.80), ecume);
		}
		int face = terrain(p - vec2(0.39, 0.39));
		if (face == 6) {
			float assise = 0.90 + 0.10 * step(0.18, fract((p.x + p.y) * 5.5));
			couleur = texture(dalles, p / 1.8).rgb * vec3(0.58, 0.56, 0.54) * assise;
		} else if (face == 8) {
			couleur = texture(bois, p * 0.55).rgb * vec3(0.49, 0.36, 0.24);
		}
	} else if (type == 1) {
		couleur = texture(roche, p * 0.45).rgb * vec3(0.73, 0.78, 0.85);
		if (!terre(p + vec2(0.16, 0.16))) {
			couleur *= 0.66;
		}
	} else if (type == 2) {
		couleur = texture(paves, p / 4.3).rgb * vec3(0.91, 0.88, 0.85);
		vec2 coin = fract(p);
		if ((coin.x < 0.10 && terrain(p - vec2(0.12, 0.0)) == 3)
				|| (coin.y < 0.10 && terrain(p - vec2(0.0, 0.12)) == 3)) {
			couleur *= 0.81;
		}
	} else if (type == 4) {
		couleur = texture(place, p * 0.52).rgb * vec3(0.97, 0.94, 0.87);
	} else if (type == 7) {
		couleur = texture(parc, p * 0.73).rgb * vec3(0.82, 0.88, 0.72);
	} else if (type == 8) {
		couleur = texture(bois, p * 0.55).rgb * vec3(0.92, 0.78, 0.61);
	} else {
		couleur = texture(dalles, p / 2.45).rgb;
		if (type == 5) {
			couleur *= vec3(0.80, 0.77, 0.72);
		} else if (type == 6) {
			couleur *= vec3(0.91, 0.91, 0.89);
		}
	}
	float ombre = 0.0;
	if (type >= 2 && type < 8) {
		vec2 taille = vec2(textureSize(donnees, 0));
		ombre = texture(donnees, (p - vec2(0.31, 0.09)) / taille).g * 0.13
			+ texture(donnees, (p - vec2(0.13, 0.04)) / taille).g * 0.10;
	}
	COLOR = vec4(couleur * (1.0 + 0.068 * variation - ombre), 1.0);
}
