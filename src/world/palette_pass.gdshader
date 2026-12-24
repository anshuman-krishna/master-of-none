shader_type canvas_item;
// lights, weather and fades mix freely in the world viewport. this puts every pixel back on the
// closed palette, dithering between the two nearest colours. the pattern moves with the camera,
// otherwise it would crawl over the ground.
// see tools/art/lookup.gd for how the table is made.

uniform sampler2D lookup : filter_nearest, repeat_disable;
uniform vec2 view_size = vec2(480.0, 270.0);
uniform vec2 pattern_offset = vec2(0.0);

float bayer(ivec2 p) {
	p &= 3;
	const int order[16] = int[16](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return (float(order[p.y * 4 + p.x]) + 0.5) / 16.0;
}

vec3 on_palette(vec3 lit, ivec2 cell) {
	ivec3 at = ivec3(clamp(lit, 0.0, 1.0) * 31.0 + 0.5);
	ivec2 slot = ivec2(at.b * 32 + at.r, at.g);
	float share = texelFetch(lookup, slot + ivec2(0, 64), 0).r;
	bool second = bayer(cell + ivec2(floor(pattern_offset))) < share;
	return texelFetch(lookup, slot + ivec2(0, second ? 32 : 0), 0).rgb;
}

void fragment() {
	// whole pixels stay sharp at any window size: only the thin seam between two cells blends.
	vec2 at = UV * view_size - 0.5;
	vec2 corner = floor(at);
	vec2 screen_pixel = max(fwidth(UV * view_size), vec2(0.0001));
	vec2 mix_by = clamp((at - corner - 0.5) / screen_pixel + 0.5, 0.0, 1.0);
	vec2 to_texel = vec2(textureSize(TEXTURE, 0)) / view_size;
	vec3 found[4];
	for (int i = 0; i < 4; i++) {
		ivec2 cell = clamp(ivec2(corner) + ivec2(i & 1, i >> 1), ivec2(0), ivec2(view_size) - 1);
		found[i] = on_palette(texelFetch(TEXTURE, ivec2((vec2(cell) + 0.5) * to_texel), 0).rgb, cell);
	}
	COLOR = vec4(mix(mix(found[0], found[1], mix_by.x), mix(found[2], found[3], mix_by.x), mix_by.y), 1.0);
}
