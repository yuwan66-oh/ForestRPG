shader_type spatial;
render_mode unshaded;
varying vec2 coast;
void vertex(){
    coast=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
void fragment(){
    vec2 p=floor(coast*12.)/12.;
    float t=floor(TIME*14.)/14.;
    float far_swell=sin(p.y*2.3+p.x*.47+t*.61);
    float a=sin(p.y*15.+cos(p.x*3.7+t)+t*1.33);
    float b=cos(p.x*4.3+p.y*3.7+t);
    float crest=step(1.62,a+b+.23*far_swell);
    float glow=pow(.5+.5*sin(.7*p.x+1.8*far_swell),6.);
    float sunset=smoothstep(37.,90.,p.y);
    vec3 water=mix(vec3(.026,.114,.175),vec3(.057,.261,.32),.45+.32*far_swell+.12*a);
    water=mix(water,vec3(.27,.105,.116)+glow*vec3(.47,.13,.03),sunset*.93);
    ALBEDO=water+crest*mix(vec3(.18,.46,.39),vec3(.94,.48,.14),sunset);
    ROUGHNESS=1.;
    METALLIC=0.;
    SPECULAR=0.;
}
