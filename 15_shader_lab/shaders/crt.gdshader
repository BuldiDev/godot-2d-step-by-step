// CRT screen: scanlines, a curved picture and dark corners over the whole screen.
// Use it on a ColorRect that covers the screen, above everything else.
shader_type canvas_item;

// What has already been drawn on the screen below this node.
uniform sampler2D screen_texture : hint_screen_texture, filter_linear;
// 0.0 = no effect, 1.0 = full effect.
uniform float strength : hint_range(0.0, 1.0) = 1.0;
// One dark line for every row of game pixels: the viewport is 180 pixels tall.
uniform float scanline_count = 180.0;
uniform float scanline_darkness : hint_range(0.0, 1.0) = 0.2;
uniform float curvature : hint_range(0.0, 0.5) = 0.12;
uniform float vignette : hint_range(0.0, 3.0) = 1.4;

void fragment() {
	// Distance from the center of the screen (the center is 0.5, 0.5).
	vec2 from_center = SCREEN_UV - vec2(0.5);
	// Curvature: pixels far from the center are pulled outward.
	vec2 uv = SCREEN_UV + from_center * dot(from_center, from_center) * curvature * strength;
	vec3 color = texture(screen_texture, uv).rgb;

	// Scanlines: sin() goes from -1 to 1, we bring it between 0 and 1.
	float line = sin(uv.y * scanline_count * 3.14159) * 0.5 + 0.5;
	color *= 1.0 - scanline_darkness * line * strength;

	// Vignette: darker as we move away from the center.
	float distance_from_center = length(from_center);
	color *= 1.0 - vignette * distance_from_center * distance_from_center * strength;

	// Outside the curved picture, draw black.
	if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) {
		color = vec3(0.0);
	}
	COLOR = vec4(color, 1.0);
}
