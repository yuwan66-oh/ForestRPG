shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, fog_disabled;
uniform sampler2D depth_map : hint_depth_texture, filter_nearest;
uniform sampler2D art : source_color, filter_nearest, repeat_disable;
uniform bool flipped;
uniform float soft_cover = 0.0;
void fragment() {
    // Forward+ uses reversed depth. Draw only where an opaque object is nearer.
    // A fading leaf card belongs to the transparent pass and no longer writes depth.
    float cover = texture(depth_map, SCREEN_UV).r > FRAGCOORD.z + 0.00012 ? 1.0 : soft_cover;
    if (cover < 0.002) discard;
    vec2 p = vec2(flipped ? 1.0-UV.x : UV.x,UV.y);
    float center = texture(art,p).a;
    float rim = 0.0;
    for(int i=-1;i<=1;i++){
        for(int j=-1;j<=1;j++){
            rim = max(rim,texture(art,p+vec2(float(i),float(j))/72.0).a);
        }
    }
    ALBEDO = vec3(1.8,0.89,0.17);
    ALPHA = cover * rim * (1.0-0.85*center);
}
