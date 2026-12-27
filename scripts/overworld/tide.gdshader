shader_type spatial;
render_mode unshaded;
varying vec2 coast;
void vertex(){
    coast=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
void fragment(){
    vec2 p=floor(coast*12.)/12.;
    float t=floor(TIME*14.)/14.;
    // Keep horizontal broken highlights in the far view. At the tower a
    // whole wave can fit into one pixel, so retire the small ripples early.
    float distance_mix=smoothstep(.085,.31,length(fwidth(coast)));
    float swell=sin(p.y*1.12+sin(p.x*.42-t*.22)+t*.61);
    float drift=sin(p.x*.49+p.y*.52+swell+cos(.11*p.x+t*.15));
    float stroke=sin(p.y*4.18+drift+swell+t*.97);
    float small=sin(p.y*13.2+cos(p.x*2.1+t)+t*1.33);
    float crest=step(.91,stroke)*smoothstep(.1,.87,drift+.33*swell);
    crest+=step(1.53,small+drift)*(1.-distance_mix)*.7;
    float sun=pow(.5+.5*sin(.183*p.x+swell*.47+drift*.3),5.);
    float sunset=smoothstep(28.,81.,p.y);
    float shade=.42+.12*swell+.14*drift+.09*stroke+.065*small*(1.-distance_mix);
    vec3 water=mix(vec3(.026,.114,.175),vec3(.057,.261,.32),shade);
    water=mix(water,vec3(.057,.075,.124)+shade*vec3(.124,.11,.134)+sun*vec3(.37,.13,.032),sunset);
    vec3 glint=mix(vec3(.137,.32,.37),vec3(.82,.37,.093),sunset);
    ALBEDO=water+crest*glint*(.51+.49*sun)*(1.-distance_mix*.51);
    ROUGHNESS=1.;
    METALLIC=0.;
    SPECULAR=0.;
}
