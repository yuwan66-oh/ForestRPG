shader_type canvas_item;
void fragment(){
    vec2 p=(SCREEN_UV-.5)*vec2(1.778,1.);
    float beam=pow(max(0.,1.-abs(p.x)*7.),5.);
    float rim=pow(min(1.,length(p)*1.1),1.7);
    COLOR=vec4(mix(vec3(.99,.61,.14),vec3(1.,.96,.79),beam),COLOR.a*(.19+.48*rim+.3*beam));
}
