// Outline: draws a colored border around the visible part of a sprite.
shader_type canvas_item;

uniform vec4 outline_color : source_color = vec4(0.94, 0.36, 0.36, 1.0);
// Thickness of the border, in pixels of the texture.
uniform float thickness : hint_range(0.0, 4.0, 1.0) = 1.0;

void fragment() {
	vec4 color = texture(TEXTURE, UV);
	// The size of one texture pixel in UV units, times the thickness.
	vec2 step_uv = TEXTURE_PIXEL_SIZE * thickness;

	// Look at the 8 neighbors around this pixel and keep the largest alpha.
	float neighbors = 0.0;
	neighbors = max(neighbors, texture(TEXTURE, UV + vec2(step_uv.x, 0.0)).a);
	neighbors = max(neighbors, texture(TEXTURE, UV + vec2(-step_uv.x, 0.0)).a);
	neighbors = max(neighbors, texture(TEXTURE, UV + vec2(0.0, step_uv.y)).a);
	neighbors = max(neighbors, texture(TEXTURE, UV + vec2(0.0, -step_uv.y)).a);
	neighbors = max(neighbors, texture(TEXTURE, UV + step_uv).a);
	neighbors = max(neighbors, texture(TEXTURE, UV - step_uv).a);
	neighbors = max(neighbors, texture(TEXTURE, UV + vec2(step_uv.x, -step_uv.y)).a);
	neighbors = max(neighbors, texture(TEXTURE, UV + vec2(-step_uv.x, step_uv.y)).a);

	// A border pixel is transparent itself but has a visible neighbor.
	float border = neighbors * (1.0 - color.a);
	COLOR = mix(color, outline_color, border);
}
