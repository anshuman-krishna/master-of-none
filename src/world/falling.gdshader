shader_type canvas_item;
// rain in slanted streaks, or snow in loose dots, two layers deep.

uniform vec2 size = vec2(480.0, 270.0);
uniform vec2 scroll = vec2(0.0);
uniform vec4 tint : source_color = vec4(0.69, 0.74, 0.78, 0.55);
uniform float snow = 0.0;
uniform float motion = 1.0;

float hash(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1130));
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.y * 7.31);
}

float layer(vec2 p, float depth, float time) {
	vec2 cell = mix(vec2(11.0, 38.0), vec2(26.0, 24.0), snow) / depth;
	float fall = mix(330.0, 22.0, snow) * depth;
	p.x += mix(p.y * 0.16, sin(time * 0.7 + floor(p.y / cell.y) * 1.3) * 5.0, snow);
	float column = floor(p.x / cell.x);
	p.y -= time * fall * (0.8 + 0.4 * hash(vec2(column, depth)));
	vec2 slot = vec2(column, floor(p.y / cell.y));
	vec2 at = vec2(p.x - slot.x * cell.x, p.y - slot.y * cell.y);
	vec2 start = floor(vec2(hash(slot + depth), hash(slot.yx + depth * 3.0)) * (cell - vec2(1.0, 12.0)));
	float tall = mix(9.0 * depth, 1.0, snow);
	return step(hash(slot * 1.7), 0.55) * step(start.x, at.x) * step(at.x, start.x + 0.99) * step(start.y, at.y) * step(at.y, start.y + tall);
}

void fragment() {
	vec2 p = floor(UV * size) + scroll;
	float time = floor(TIME * 24.0) / 24.0 * motion;
	float there = max(layer(p, 1.0, time), layer(p + 91.0, 0.62, time) * 0.6);
	COLOR = vec4(tint.rgb, tint.a * there);
}
