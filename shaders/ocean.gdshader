shader_type canvas_item;

uniform float wave_speed : hint_range(0.1, 5.0) = 1.0;
uniform float wave_height : hint_range(0.0, 0.1) = 0.02;
uniform vec4 deep_color : source_color = vec4(0.05, 0.15, 0.35, 1.0);
uniform vec4 shallow_color : source_color = vec4(0.1, 0.3, 0.5, 1.0);
uniform float foam_threshold : hint_range(0.0, 1.0) = 0.75;
uniform vec4 foam_color : source_color = vec4(0.9, 0.95, 1.0, 0.6);

void fragment() {
	// Two overlapping waves for a natural look
	float wave1 = sin(UV.x * 10.0 + TIME * wave_speed) * wave_height;
	float wave2 = sin(UV.x * 6.0 - TIME * wave_speed * 0.7) * wave_height;
	float wave3 = sin(UV.x * 15.0 + TIME * wave_speed * 1.3) * (wave_height * 0.5);

	float depth = UV.y + wave1 + wave2 + wave3;

	// Base ocean color blend
	vec4 ocean = mix(shallow_color, deep_color, depth);

	// Foam highlights near wave peaks
	float foam = smoothstep(foam_threshold, foam_threshold + 0.05, depth);
	ocean = mix(ocean, foam_color, foam * 0.4);

	COLOR = ocean;
}
