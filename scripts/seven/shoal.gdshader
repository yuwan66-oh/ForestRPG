shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform bool ice = false;
uniform float strength = 1.;
void fragment() {
    vec2 p = floor((UV-.5)*96.)/32.;
    float t=TIME;
    vec3 col=vec3(.045,.084,.13);
    float a=0.;
    float r=length(p);
    float hole=max(abs(p.x),abs(p.y))*.37+r*.63+.042*sin(p.x*21.+7.*p.y)+.027*cos(p.y*20.);
    if (ice && hole<1.09) {
        col=hole<.944 ? mix(vec3(.017,.079,.17),vec3(.094,.35,.48),smoothstep(-.56,1.,p.y)) : (hole<1.01 ? vec3(.16,.49,.82) : vec3(.67,.92,1.));
        a=1.;
    }
    for(int i=0;i<3;i++){
        float h=float(i);
        float theta=t*(1.12+h*.11)+h*2.094;
        vec2 q=p-vec2(.58*cos(theta),.48*sin(theta));
        q=vec2(dot(q,vec2(-sin(theta),cos(theta))),dot(q,vec2(cos(theta),sin(theta))));
        q.y+=.044*sin(q.x*9.+t*6.+h);
        if(length(q*vec2(.4,1.))<.096 || (abs(q.y)<(-q.x-.12)*.61 && q.x<-.16 && q.x>-.35)){
            col=vec3(.013,.026,.055);
            a=.91;
            if(q.x>.08 && q.y<.02)col=vec3(.98,.66,.23);
        }
        float f=fract(t*.54+h/3.);
        float rr=abs(r+.019*sin(p.y*12.+t*4.)-.24-f*1.07);
        if(rr<.022 && sin(9.*p.x+4.*h+2.*t)>-.26) {
            col=mix(col,vec3(.87,.97,1.),(1.-f)*.94);
            a=max(a,(1.-f)*.8);
        }
    }
    ALBEDO=col*strength;
    ALPHA=a;
}
