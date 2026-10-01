shader_type canvas_item;

uniform float spd = 5.0;
uniform float time;

void fragment() {
	vec2 uv = UV;
	uv.x += time * spd;
	COLOR = texture(TEXTURE, uv) * COLOR;
}
