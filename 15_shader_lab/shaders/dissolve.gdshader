// Dissolve: the sprite disappears following the pattern of a noise texture.
shader_type canvas_item;

// A NoiseTexture2D created in the Inspector, read without blending its pixels.
uniform sampler2D noise_texture : filter_nearest;
// 0.0 = the whole sprite is visible, 1.0 = the sprite is gone.
uniform float progress : hint_range(0.0, 1.0) = 0.0;
// Width of the colored edge that "burns" before a pixel disappears.
uniform float edge_width : hint_range(0.0, 0.3) = 0.1;
uniform vec4 edge_color : source_color = vec4(0.94, 0.36, 0.36, 1.0);

void fragment() {
	vec4 color = texture(TEXTURE, UV);
	// The noise value of this pixel, between 0.0 and 1.0.
	float noise = texture(noise_texture, UV).r;

	// The cut grows a little faster than progress, so that at 1.0
	// even the brightest noise pixel and its edge are gone.
	float cut = progress * (1.0 + edge_width);

	if (noise < cut) {
		// Below the cut: the pixel is gone.
		color.a = 0.0;
	} else if (noise < cut + edge_width && progress > 0.0) {
		// Just above the cut: the burning edge.
		color.rgb = edge_color.rgb;
	}
	COLOR = color;
}
