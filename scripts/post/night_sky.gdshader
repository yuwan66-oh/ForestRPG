shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
uniform float dawn=0.0;
uniform float motion=1.0;
uniform float front=1.0;

float scatter(vec2 p) {
    vec2 u=fract(p*vec2(.23461,.17421));
    u+=dot(u,u.yx+23.11);
    return fract((u.x+u.y)*u.y);
}

void fragment() {
    vec2 q=floor((UV-.5)*vec2(800.0,528.0))/528.0;
    float t=TIME*.24*motion;
    float day=smoothstep(-.23,.34,q.y);
    vec3 dark=mix(vec3(.007,.014,.079),vec3(.050,.010,.102),dawn);
    vec3 pale=mix(vec3(.078,.43,.50),vec3(1.00,.25,.124),dawn);
    vec3 sky=mix(dark,pale,day*day);
    float dust=scatter(floor(q*383.0));
    float blink=sin(dust*5200.+t*5.)*.25+.73;
    if(dust>.986)sky+=vec3(.55,.76,.98)*blink*(1.-day*.83);
    float h=q.y-.085+.063*sin(q.x*11.7+t)+.032*cos(23.7*q.x+t);
    sky+=mix(vec3(.016,.23,.26),vec3(.30,.071,.126),dawn)*exp(-abs(h)*14.)*(.62+.1*sin(281.*q.x+t));
    if(front>.5) {
        vec2 p=q-vec2(.098,.112);
        float r=length(p);
        vec3 moon=mix(vec3(.7,1.,1.14),vec3(1.35,.85,.48),dawn);
        sky+=moon*(.46*exp(-r*15.)+.093*exp(-r*5.));
        if(r<.062)sky=moon;
        if(r>.078&&r<.0795)sky+=moon*.51;
        if(r>.092&&r<.094)sky+=moon*.25;
    }
    for(int i=0;i<4;i++){
        float n=float(i);
        float drift=t*(.11+.019*n);
        float x=q.x*12.+drift+n*1.47;
        float bank=q.y-.163-n*.043+.013*sin(x)+.014*sin(2.*x)+.009*cos(4.78*x);
        float k=step(0.,bank)*(1.-smoothstep(.022,.106,bank));
        vec3 color=mix(vec3(.096,.26,.49),vec3(.616,.14,.207),dawn)*(.93-.137*n);
        sky=mix(sky,color,k);
        if(bank>=0. && bank<.003)sky+=mix(vec3(.15,.19,.35),vec3(.50,.198,.12),dawn);
    }
    ALBEDO=sky;
}
