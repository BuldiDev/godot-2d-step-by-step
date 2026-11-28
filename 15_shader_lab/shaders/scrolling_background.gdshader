// Scrolling background: slides the texture forever.
// The node needs Texture > Repeat set to Enabled.
shader_type canvas_item;

// Speed in texture sizes per second: x to the right, y downward.
uniform vec2 scroll_speed = vec2(0.05, 0.0);

void fragment() {
	// Move the coordinates a little more every second.
	vec2 uv = UV + scroll_speed * TIME;
	COLOR = texture(TEXTURE, uv);
}
