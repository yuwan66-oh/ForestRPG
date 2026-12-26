shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled;
uniform float age = 0.;
uniform float intensity = 1.;

void fragment() {
    vec2 p=round((UV-.5)*340.)/170.;
    float r=length(p);
    float a=atan(p.y,p.x+.000023);
    float radius=1.-pow(max(1.-age,0.),2.23);
    float width=abs(r-radius);
    float arc=(1.-smoothstep(.007,.018,width))*1.62 + .54*exp(-47.*width);
    float echo=(1.-smoothstep(.002,.011,abs(r-radius+.085)))*(.53+.47*sin(9.*a+age*4.));
    float ray=pow(abs(sin(12.*a)),21.)*(1.-smoothstep(.004,.12,width));
    float glow=.15*exp(-5.*width)*step(r,radius);
    float fade=smoothstep(0.,.05,age)*(1.-smoothstep(.51,1.,age));
    ALBEDO=vec3(1.44,.69,.122)*intensity;
    ALPHA=min(1.,(arc+echo+ray+glow)*fade);
    ROUGHNESS=1.;
    METALLIC=0.;
    SPECULAR=0.;
}
