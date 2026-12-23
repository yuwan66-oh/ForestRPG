shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;
uniform float strength = 0.0;
uniform bool hazard = false;
void fragment() {
    vec2 p=abs(floor((UV-0.5)*40.0+0.5))/20.0;
    float mark=step(0.74,length(p))*step(length(p),0.88)*step(min(p.x,p.y),0.39);
    float tip=step(abs(max(p.x,p.y)-0.535)+min(p.x,p.y),0.125);
    ALBEDO=hazard ? vec3(2.1,.19,.04) : vec3(1.62,1.02,.33);
    ROUGHNESS=1.0;
    SPECULAR=0.0;
    METALLIC=0.0;
    ALPHA=max(mark,tip)*strength;
}
