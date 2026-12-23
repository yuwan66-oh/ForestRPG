shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never;
uniform bool creek = true;
uniform float age;
float hash(vec2 p) {
    vec3 x = fract(vec3(p.xyx)*vec3(.1031,.1099,.11369));
    x += dot(x,x.yzx+19.19);
    return fract((x.x+x.y)*x.z);
}
void fragment() {
    // Quantised highlights slide over the painted bed. Preserve all shore rocks.
    if (creek) {
        vec2 p=floor(UV*vec2(1024.,128.))/vec2(1024.,128.);
        float t=floor(age*16.)/16.;
        float lane=floor(p.y*91.);
        float offset=hash(vec2(lane, 0.));
        float x=p.x*28.-t*(.40+.29*offset)+offset*22.;
        float wave=sin(25.*p.y+t*1.42+x*.83);
        float deep=sin(p.y*42.+sin(x*.47+t*.49)+.67*t);
        float flicker=hash(vec2(floor(x), lane+7.));
        float spark=step(.818,flicker)*step(fract(x), .10+.108*wave);
        float shore=smoothstep(.31,.5,abs(p.y-.5));
        float glint=step(.36,offset)*step(fract(x+wave*.04),.26)*shore;
        float mask=smoothstep(.008,.066,min(p.y,1.-p.y));
        ALBEDO=mix(vec3(.017,.137,.23),vec3(.041,.49,.52),.49+.36*deep);
        ALBEDO+=vec3(.19,.78,.85)*(spark+.56*glint);
        ALPHA=mask*(.145+.096*wave+spark*.47+glint*.29);
    } else {
        vec2 v=floor((UV-.5)*80.)/80.;
        float d=length(v);
        float a=atan(v.y,v.x);
        float pattern=sin(108.*d-10.*age+sin(a*9.+age));
        float small=smoothstep(.92,1.,pattern)*step(.15,sin(a*4.+d*19.+age*2.));
        float splashes=smoothstep(.96,1.,cos(8.*a))*(1.-smoothstep(.012,.085,abs(d-.41)));
        ALBEDO=vec3(.21,.82,1.)+small*vec3(.4,.47,.45);
        ALPHA=(.54*small+.23*splashes)*(1.-smoothstep(.45,.495,d))*smoothstep(.1,.15,d);
    }
}
