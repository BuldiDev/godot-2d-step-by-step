// Wavy water: moves every column of pixels up and down with a sine wave.
shader_type canvas_item;

// How far the pixels move, as a fraction of the texture height.
uniform float amplitude : hint_range(0.0, 0.2) = 0.06;
// How many waves fit across the texture (in radians: 6.28 is one wave).
uniform float frequency : hint_range(0.0, 100.0) = 25.0;
// How fast the waves travel.
uniform float speed : hint_range(0.0, 10.0) = 2.0;

void fragment() {
	// The left edge of the texture pixel this fragment belongs to.
	float column = floor(UV.x / TEXTURE_PIXEL_SIZE.x) * TEXTURE_PIXEL_SIZE.x;
	// Up and down: the shift depends on the column and on the time.
	float shift = sin(column * frequency + TIME * speed) * amplitude;
	// Round the shift to whole texture pixels, so the pixel art stays crisp.
	shift = round(shift / TEXTURE_PIXEL_SIZE.y) * TEXTURE_PIXEL_SIZE.y;
	COLOR = texture(TEXTURE, UV + vec2(0.0, shift));
}
