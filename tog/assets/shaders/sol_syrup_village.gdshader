shader_type canvas_item;
render_mode unshaded;

uniform sampler2D herbe : source_color, filter_nearest, repeat_enable;
uniform sampler2D terre : source_color, filter_nearest, repeat_enable;
uniform sampler2D paves : source_color, filter_nearest, repeat_enable;
uniform sampler2D transitions : filter_linear, repeat_disable;
uniform vec2 format_plan;

void fragment() {
	vec2 plan = UV * format_plan;
	vec2 axes_iso = vec2(plan.y + plan.x * 0.5, plan.y - plan.x * 0.5);
	vec3 poids = texture(transitions, UV).rgb;
	vec3 pelouse = texture(herbe, axes_iso / 49.0).rgb;
	vec3 sentier = texture(terre, axes_iso / 65.0).rgb;
	vec3 dallage = texture(paves, axes_iso / 77.0).rgb;
	float relief = sin(plan.x * 0.025 + cos(plan.y * 0.018)) * cos(plan.y * 0.030);
	pelouse *= 1.0 + relief * 0.075;
	vec3 sol = mix(pelouse, sentier, poids.r);
	sol = mix(sol, dallage, poids.g);
	sol = mix(sol, sentier * vec3(1.11, 1.10, 1.03), poids.b);
	COLOR.rgb *= sol;
}
