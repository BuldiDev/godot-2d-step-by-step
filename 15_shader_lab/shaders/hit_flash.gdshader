// Hit flash: blends the whole sprite towards one color.
shader_type canvas_item;

// The color of the flash (white by default).
uniform vec4 flash_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
// 0.0 = normal sprite, 1.0 = completely flash_color.
uniform float flash_amount : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	// Read the original color of this pixel from the texture.
	vec4 color = texture(TEXTURE, UV);
	// Move the color towards flash_color; the transparency stays the same.
	color.rgb = mix(color.rgb, flash_color.rgb, flash_amount);
	COLOR = color;
}
