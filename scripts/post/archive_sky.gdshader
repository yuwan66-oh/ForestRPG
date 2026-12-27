shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, shadows_disabled;
uniform float pace = 1.0;

float rand2(vec2 p){
    vec3 t = fract(p.xyx * vec3(0.1031,0.11369,0.13787));
    t += dot(t,t.yzx+19.19);
    return fract((t.x+t.y)*t.z);
}

void vertex(){
    POSITION=vec4(VERTEX.xy,0.000012,1.0);
}

void fragment(){
    vec2 q = floor(FRAGCOORD.xy * 0.5) * 2.0 / VIEWPORT_SIZE;
    vec2 px = (q-vec2(0.49,0.57))*vec2(1.7778,1.0);
    float t = TIME*pace;
    float d = length(px);
    float a = atan(px.y,px.x);
    float p = d + 0.052*sin(5.0*a-1.5*d+t*0.12)+0.037*sin(d*22.0-a*4.0+t*0.17);
    vec3 night = mix(vec3(.007,.015,.041),vec3(.021,.14,.177),exp(-12.0*abs(p-.74)));
    night += vec3(.073,.018,.065)*smoothstep(.31,.98,q.y);
    float rings = abs(fract(d*7.3)-0.5);
    float stars = smoothstep(.57,.96,d);
    night += (1.0-smoothstep(.0,.011,rings))*vec3(.36,.29,.13)*stars;
    vec2 sky = floor(q*vec2(640.,360.));
    vec2 cell = floor(sky/11.);
    float luck = rand2(cell);
    vec2 s = abs(mod(sky,11.)-floor(vec2(rand2(cell+36.),rand2(cell-31.))*7.+2.));
    float axis = max(s.x,s.y);
    float star = step(.74,luck)*(1.-step(.49,axis));
    if(luck>.975 && min(s.x,s.y)<.45 && axis<2.4){star+=.68-axis*.15;}
    night += star*(.72+.24*sin(t*2.6+luck*181.0))*mix(vec3(.55,.97,1.),vec3(1.3,.92,.58),luck);
    ALBEDO=night;
    METALLIC=0.0;
    SPECULAR=0.0;
    ROUGHNESS=1.0;
}
