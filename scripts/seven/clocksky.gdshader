shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
uniform float midnight=0.;
uniform float motion=1.;
float lights(vec2 st) {
    vec2 f=fract(st*vec2(.1031,.11369));
    f+=dot(f,f.yx+19.19);
    return fract((f.x+f.y)*f.x);
}
void fragment(){
    vec2 p=floor((UV-.5)*vec2(1350.,625.))/625.;
    float t=TIME*.34*motion;
    vec3 top=mix(vec3(.021,.037,.13),vec3(.067,.019,.129),midnight);
    vec3 horizon=mix(vec3(.13,.32,.58),vec3(.35,.156,.646),midnight);
    vec3 bg=mix(top,horizon,smoothstep(-.24,.37,p.y));
    float fleck=lights(floor(UV*vec2(800.,363.)));
    if(fleck>.995)bg+=vec3(.58,.84,1.)*(.68+.39*sin(t*4.1+fleck*973.));
    for(int i=0;i<3;i++){
        float n=float(i);
        float h=p.y-.17+.116*sin(8.71*p.x+n+t*.5)+.035*cos(p.x*31.+1.28*n-t);
        float wave=sin(178.*p.x+2.*cos(34.*p.x+t)+n);
        float k=exp(-abs(h)*18.)*(.49+.25*wave+.16*sin(p.x*971.+t*2.+n*13.));
        k*=1.-smoothstep(.0,.065,h);
        vec3 c=mix(vec3(.03,.65,.73),vec3(.74,.09,.96),midnight);
        bg+=mix(c,vec3(.18,.43,.97),.24*n)*k*.52;
    }
    ALBEDO=bg;
}
