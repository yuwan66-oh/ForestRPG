shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;
uniform vec4 tint : source_color = vec4(0.0,0.02,0.04,0.72);
void fragment() {
    vec2 p = UV * 2.0 - 1.0;
    float mask = max(0.0,1.0-dot(p,p));
    ALBEDO = tint.rgb;
    ALPHA = tint.a * smoothstep(0.0,0.86,mask);
}
