shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
void fragment() {
    float r = length(UV-.5)*2.;
    float spark=exp(-r*4.75)*.49+exp(-r*r*67.)*.44;
    ALBEDO=vec3(1.21,.63,.07);
    ALPHA=spark*(1.-smoothstep(.55,1.,r));
}
