shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

uniform float age;
varying vec2 lake;
void vertex() {
    lake = (MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}

vec2 hull(vec2 offset, float angle, float size, float t) {
    float a=radians(angle);
    vec2 local=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*offset/size;
    float r=length(local*vec2(.38,1.15));
    float shade=1.-smoothstep(.72,1.39,r);
    float ripples=smoothstep(.84,.97,cos(23.*r-t*3.+sin(local.x*2.)*.58))*
        (1.-smoothstep(1.,1.94,r))*smoothstep(.95,1.14,r);
    return vec2(shade,ripples);
}

float noise(vec2 p) {
    vec3 v=fract(vec3(p.xyx)*vec3(0.1097,0.1039,0.0973));
    v+=dot(v,v.yzx+31.73);
    return fract((v.x+v.y)*v.z);
}
void fragment(){
    // A reflection broken into two-pixel ripples, projected along the bay.
    vec2 p=floor(UV*vec2(2600.,197.));
    float row=p.y;
    float x=(p.x-1300.)*.1;
    float t=age*.73;
    float band=sin(row*.51+t)+sin(row*1.47-t*.75)+cos(x*1.31-.79*t+row*.77);
    float shimmer=noise(vec2(floor((p.x+4.*sin(row*1.61+t))/7.),row));
    float swell=.5+.5*sin(2.6*t+row*.986+floor(x*.56)*.74);
    float path=abs(sin((x-4.8+band*1.06)*.16));
    float distance_to_sun=clamp(path+shimmer*.17,0.,1.);
    vec3 deep=mix(vec3(.024,.105,.197),vec3(.131,.076,.162),.5+.5*sin(x*.33+t*.14));
    vec3 copper=vec3(.82,.265,.117);
    vec3 pool=mix(deep,copper,.52*pow(1.-distance_to_sun,1.5)+.17*swell);
    pool+=vec3(.124,.103,.109)*(shimmer-.42);
    float foam=smoothstep(.884,.963,shimmer*.65+.35*swell);
    float glint=smoothstep(.61,.83,shimmer*.6+swell*.4+.43*(1.-distance_to_sun));
    float sun=pow(max(1.-distance_to_sun,0.),2.34);
    pool+=vec3(1.21,.55,.113)*sun*(.28+1.17*glint);
    pool+=vec3(1.11,.69,.18)*foam;
    vec2 q=floor(lake*14.)/14.;
    vec2 waves=hull(q-vec2(-4.7,10.7),18.,1.02,t)+hull(q-vec2(4.75,10.),-27.,.79,t);
    waves+=hull(q-vec2(-13.7,14.6),-28.,.87,t)+hull(q-vec2(11.,16.),15.,.93,t);
    waves+=hull(q-vec2(29.9,11.),-7.,.89,t)+hull(q-vec2(-35.,10.6),4.,1.26,t);
    pool=mix(pool,vec3(.039,.037,.081),.87*waves.x);
    pool+=vec3(.84,.68,.46)*waves.y*(shimmer*.48+.23);
    float edge=min(UV.y,1.-UV.y)*197.;
    pool=mix(pool,vec3(.96,.65,.32),.76*(1.-smoothstep(.3,max(.44,1.45+sin(x*2.+t)+band*.48),edge)));
    ALBEDO=pool;
    ROUGHNESS=1.;
    METALLIC=0.;
    SPECULAR=0.;
}
