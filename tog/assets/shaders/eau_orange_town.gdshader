shader_type canvas_item;
render_mode unshaded;

uniform sampler2D mer : source_color, filter_nearest, repeat_enable;
uniform vec2 dimensions;
uniform vec2 origine;

void fragment() {
	vec2 point = floor((UV * dimensions - origine) / 2.5);
	float temps = TIME;
	float houle = sin(point.y * 0.066 + point.x * 0.022 - temps * 1.2);
	vec2 flux = vec2(point.x * 0.71 - point.y * 0.23, point.y * 0.77 + point.x * 0.19);
	flux += vec2(temps * 4.1 + houle * 2.5, temps * 1.8);
	vec3 couleur = texture(mer, (floor(flux) + 0.5) / 128.0).rgb;
	float profondeur = sin(point.x * 0.021 - point.y * 0.027 + temps * 0.32)
			* cos(point.y * 0.036 + point.x * 0.014 - temps * 0.41);
	float crete = sin(point.y * 0.42 + point.x * 0.12 + houle * 1.8 - temps * 2.2);
	float bouts = cos(point.x * 0.145 - point.y * 0.072 + temps * 0.72);
	float eclat = smoothstep(0.75, 0.97, crete) * smoothstep(0.15, 0.95, bouts);
	couleur = couleur * (0.91 + 0.10 * profondeur) + vec3(0.10, 0.30, 0.31) * eclat * 0.72;
	COLOR = vec4(couleur, 1.0);
}
