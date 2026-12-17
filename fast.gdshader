shader_type spatial;
render_mode unshaded, fog_disabled;
uniform vec3 base_color : source_color;
varying vec3 shaded;
// The course is static. Compute sunlight and distant haze once per vertex.
void vertex() {
	vec3 normal = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	float direct = max(dot(normal, vec3(0.443,0.694,0.567)),0.0);
	vec3 lit = base_color*(vec3(0.52,0.60,0.67)+vec3(0.68,0.60,0.48)*direct);
	float haze = smoothstep(45.0, 235.0, length(VERTEX.xz)) * 0.55;
	shaded = mix(lit,vec3(0.72,0.86,0.94),haze);
}
void fragment() {
	ALBEDO = shaded;
}
