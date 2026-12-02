shader_type canvas_item;

// Flash de daño (blanco en el jugador).
uniform vec4 flash_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float flash_modifier : hint_range(0.0, 1.0) = 0.0;

// Efecto de muerte: 0 = color normal, 1 = completamente gris.
uniform float desaturate : hint_range(0.0, 1.0) = 0.0;
uniform float death_darkness : hint_range(0.0, 1.0) = 0.35;

void fragment() {
	// COLOR ya incluye la textura y el modulate del nodo,
	// así que el fade con modulate:a sigue funcionando.
	vec4 color = COLOR;

	float gray = dot(color.rgb, vec3(0.299, 0.587, 0.114));
	vec3 dead_rgb = vec3(gray) * (1.0 - death_darkness);
	color.rgb = mix(color.rgb, dead_rgb, desaturate);

	color.rgb = mix(color.rgb, flash_color.rgb, flash_modifier);

	COLOR = color;
}
