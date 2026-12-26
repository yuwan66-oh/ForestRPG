shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
uniform vec3 light_color=vec3(1.21,.63,.07);
uniform float aureole : hint_range(0.0,1.0)=0.0;
uniform float swing=0.;
void fragment() {
    float r = length(UV-.5)*2.;
    float spark=exp(-r*4.75)*.49+exp(-r*r*67.)*.44;
    vec2 p=UV-.5;
    float filigree=0.;
    if (aureole>0.) {
        float a=atan(p.y,p.x+.0001);
        float halo=1.-smoothstep(.006,.027,abs(r-.47-.028*sin(2.*swing)));
        float flares=pow(abs(cos(a*4.+swing*.79)),18.);
        float star=(1.-smoothstep(.01,.044,abs(r-.58)))*flares;
        filigree=(.36*halo+.88*star+.085)*aureole;
    }
    ROUGHNESS=1.0;
    SPECULAR=0.0;
    METALLIC=0.0;
    ALBEDO=light_color;
    ALPHA=(spark+filigree)*(1.-smoothstep(.55,1.,r));
}
