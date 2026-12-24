shader_type canvas_item;
render_mode unshaded;
// the lake with its far bank and the sky over it, in whole pixels. it brings its own light, so the
// room's air does not tint it a second time.

uniform vec2 size = vec2(480.0, 138.0);
uniform float scroll = 0.0;
uniform float horizon = 34.0;
uniform float motion = 1.0;
uniform vec3 sky_top : source_color;
uniform vec3 sky_low : source_color;
uniform vec3 bank : source_color;
uniform vec3 far_water : source_color;
uniform vec3 near_water : source_color;
uniform vec3 shine : source_color;
uniform vec3 sun_color : source_color;
uniform vec3 sun = vec3(300.0, 20.0, 7.0);
uniform float glow = 0.0;
uniform float clouds = 0.3;
uniform float stars = 0.0;
uniform float rain = 0.0;

const float FAR = 0.12;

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

float treeline(float x, float period, float low, float high) {
	return low + high * (noise(vec2(x / period, 1.0)) * 0.7 + noise(vec2(x / (period * 0.23), 5.0)) * 0.3);
}

vec3 sky(vec2 p, float time) {
	float down = clamp(p.y / horizon, 0.0, 1.0);
	vec3 c = mix(sky_top, sky_low, down * down * 0.6 + down * 0.4);
	float streak = noise(vec2((p.x + time * 0.8) / 46.0, p.y / 3.2));
	c = mix(c, mix(shine, sun_color, 0.5), clouds * smoothstep(0.58, 0.72, streak) * (0.3 + 0.7 * down));
	c = mix(c, sun_color, glow * exp(-length((p - sun.xy) * vec2(0.55, 1.4)) / 34.0));
	float star = hash(p + 7.0);
	c = mix(c, shine, stars * step(0.9965, star) * (0.55 + 0.45 * sin(time * 1.3 + star * 6000.0)));
	return length(p - sun.xy) < sun.z ? sun_color : c;
}

void fragment() {
	vec2 p = floor(UV * size);
	float time = floor(TIME * 8.0) / 8.0 * motion;
	// the far side hardly moves when the player walks. the water in front of his feet moves with him.
	float near = max(0.0, (p.y - horizon) / (size.y - horizon));
	float far_x = p.x + floor(scroll * FAR);
	float world_x = p.x + floor(scroll * mix(FAR, 1.0, near));
	float hills = horizon - treeline(far_x * 0.5 + 40.0, 70.0, 1.0, 13.0);
	float trees = horizon - treeline(far_x, 26.0, 1.0, 7.0);
	vec3 c;
	if (p.y < horizon) {
		c = sky(p, time);
		if (p.y >= hills) {
			c = mix(bank, sky_low, 0.42);
		}
		if (p.y >= trees) {
			c = bank;
		}
	} else {
		c = mix(far_water, near_water, smoothstep(0.0, 0.8, near));
		// the trees again, upside down and broken up
		float under = (p.y - horizon) * 0.8;
		if (under < horizon - trees + 1.0) {
			c = mix(c, bank, 0.62 - 0.3 * step(0.6, noise(vec2(world_x / 9.0 + time * 0.4, p.y * 1.7))));
		}
		float row = p.y * 1.618;
		float way = hash(vec2(p.y, 3.0)) < 0.5 ? 1.0 : -1.0;
		float dash = noise(vec2((world_x + way * time * (1.5 + near * 4.0)) / mix(5.0, 17.0, near) + hash(vec2(p.y, 9.0)) * 90.0, row));
		c = mix(c, shine, 0.34 * smoothstep(0.72, 0.8, dash));
		c = mix(c, near_water * 0.72, 0.5 * smoothstep(0.24, 0.16, dash));
		float path = abs(p.x - sun.x + (noise(vec2(time * 0.9, row)) - 0.5) * (4.0 + near * 16.0));
		float wide = (sun.z * 0.6 + near * 22.0) * noise(vec2(p.y * 0.9, time * 0.7 + 4.0));
		c = mix(c, sun_color, step(path, wide) * step(0.42, dash) * min(1.0, glow * 1.6));
		if (rain > 0.0) {
			vec2 drop = floor(vec2(p.x / 6.0, p.y / 4.0));
			float when = floor(time * 2.0 + hash(drop) * 4.0);
			vec2 at = drop * vec2(6.0, 4.0) + floor(vec2(hash(drop + when), hash(drop - when)) * vec2(4.0, 3.0));
			c = mix(c, shine, rain * step(hash(drop * 1.3 + when), 0.22) * step(abs(p.x - at.x), 1.0) * step(abs(p.y - at.y), 0.0));
		}
	}
	COLOR = vec4(c, 1.0);
}
