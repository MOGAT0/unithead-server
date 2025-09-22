shader_type canvas_item;

render_mode unshaded,blend_mix;

uniform float glow_strenght = 2.0;

void fragment() {
	vec4 text_color = texture(TEXTURE,UV);

	COLOR = text_color * glow_strenght;
}
