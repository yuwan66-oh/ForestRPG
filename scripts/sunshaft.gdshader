shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled;
uniform vec3 color : source_color = vec3(1.,.91,.59);
uniform float age;
uniform float intensity=.073;
void fragment() {
    float y=1.-UV.y;
    float width=.94-.45*y;
    float x=(UV.x-.5)/width + .019*sin(age*.27);
    float mask=(1.-smoothstep(.19,.55,abs(x)))*smoothstep(0.,.24,y)*(1.-smoothstep(.75,1.,y));
    float rays=.63+.15*sin(x*38.+.22*age)+.19*cos(19.*x-.32*age)+.07*cos(x*91.+.12*age);
    ALBEDO=color;
    ALPHA=mask*rays*intensity;
}
