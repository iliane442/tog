shader_type canvas_item;

#include "res://assets/shaders/marche_ennemi.gdshaderinc"

uniform bool surligne = false;
uniform vec4 couleur : source_color = vec4(1.0, 0.85, 0.2, 1.0);
uniform float epaisseur : hint_range(1.0, 8.0) = 2.0;

void vertex() {
	if (marche_active && profil_marche > 0) {
		vec2 bord = UV * 2.0 - 1.0;
		VERTEX += bord * MARGE_MARCHE;
		UV += bord * MARGE_MARCHE * TEXTURE_PIXEL_SIZE;
	}
}

void fragment() {
	bool marche = marche_active && profil_marche > 0;
	vec2 uv = UV;
	if (marche) {
		uv -= decalage_marche(uv / TEXTURE_PIXEL_SIZE) * TEXTURE_PIXEL_SIZE;
	}
	vec4 couleur_pixel = texture(TEXTURE, uv) * masque_sprite(uv, marche);
	if (surligne) {
		vec2 pas = TEXTURE_PIXEL_SIZE * epaisseur;
		vec2 droite = uv + vec2(pas.x, 0.0);
		vec2 gauche = uv - vec2(pas.x, 0.0);
		vec2 bas = uv + vec2(0.0, pas.y);
		vec2 haut = uv - vec2(0.0, pas.y);
		float entourage = texture(TEXTURE, droite).a * masque_sprite(droite, marche)
				+ texture(TEXTURE, gauche).a * masque_sprite(gauche, marche)
				+ texture(TEXTURE, bas).a * masque_sprite(bas, marche)
				+ texture(TEXTURE, haut).a * masque_sprite(haut, marche);
		// pixel transparent accolé au sprite : on le remplace par le contour
		if (couleur_pixel.a < 0.5 && entourage > 0.0) {
			couleur_pixel = couleur;
			couleur_pixel.a = 1.0;
		}
	}
	COLOR = couleur_pixel;
}
