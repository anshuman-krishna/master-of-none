shader_type canvas_item;
render_mode unshaded;
// the lake on a floor. the floor is uneven, so the water finds the low places first.

uniform sampler2D floor_height : filter_linear, repeat_disable;
uniform vec2 size = vec2(480.0, 178.0);
uniform float level = 0.1;
uniform float motion = 1.0;
uniform vec3 shallow : source_color = vec3(0.37, 0.53, 0.65);
uniform vec3 deep : source_color = vec3(0.11, 0.21, 0.34);
uniform vec3 shine : source_color = vec3(0.86, 0.89, 0.91);

float hash(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1130));
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.y * 7.31);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 p = floor(UV * size);
	float time = floor(TIME * 8.0) / 8.0 * motion;
	float depth = level + 0.005 * sin(time * 0.9) - texture(floor_height, (p + 0.5) / size).r;
	if (depth < -0.03) {
		discard;
	}
	if (depth < 0.0) {
		COLOR = vec4(deep * 0.4, 0.4);
	} else {
		float dash = noise(vec2((p.x + time * (hash(vec2(p.y, 1.0)) - 0.5) * 9.0) / 13.0 + hash(vec2(p.y, 2.0)) * 60.0, p.y * 1.618));
		vec3 c = mix(shallow, deep, clamp(depth * 4.5, 0.0, 1.0));
		c = mix(c, shine, 0.4 * smoothstep(0.74, 0.82, dash));
		c = depth < 0.007 ? mix(c, shine, 0.75) : c;
		COLOR = vec4(c, clamp(0.55 + depth * 2.2, 0.0, 0.93));
	}
}
