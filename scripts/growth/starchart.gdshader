shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, fog_disabled;
uniform float clock = 0.;
uniform float settled = 0.;
uniform bool full = false;
uniform float weight = 1.;
uniform vec3 hue : source_color = vec3(.65, .28, .98);

float speck(vec2 p){
    vec3 q=fract(p.xyx*vec3(.1237,.1341,.1384));
    q+=dot(q,q.zyx+37.);
    return fract((q.y+q.z)*q.x);
}

void fragment(){
    vec2 p=round((UV-.5)*220.)/110.;
    float r=length(p);
    float a=atan(p.x,p.y+.0001);
    float phi=a+clock*.21;
    float z=fract(phi*1.27324)-.5;
    float jewel=abs(z)+abs(r-.74)*2.;
    float rim=abs(r-.86);
    float dash=1.-smoothstep(.004,.012,rim);
    float band=1.-smoothstep(.003,.017,abs(r-.62));
    float hand=abs(sin(phi*2.+clock*.36));
    float axis=(1.-smoothstep(.004,.024,hand*r))*smoothstep(.05,.45,r)*(1.-smoothstep(.71,.9,r));
    float etch=step(.88,cos(40.*phi))*step(abs(r-.8),.04);
    float aura=(1.-smoothstep(.004,.08,rim));
    float gem=step(jewel,.117);
    float dot_index=floor(fract((a+3.14159265)/6.2831853)*5.);
    float angle=(dot_index+.5)*1.2566370614-3.14159265;
    vec2 point=vec2(sin(angle),cos(angle))*.36;
    vec2 star=abs(point-p);
    float spark=step(star.x+star.y,.064);
    float core=1.-smoothstep(.01,.12,length(p));
    float dust=step(.9967,speck(p*113.))*(.55+.43*cos(clock*3.+a*19.));
    vec3 color=vec3(.022,.013,.072)+hue*.29*pow(abs(sin(3.*a+8.*r+clock*.83)),4.)+vec3(.033,.069,.19)*(1.-r);
    float opacity=0.;
    if(full) {
        float lit=1.-step(settled,dot_index);
        color+=spark*mix(vec3(.095,.13,.22),vec3(1.86,1.15,.32),lit);
        color+=.56*lit*hue*exp(-17.*length(star));
        color+=core*(settled==5.?2.3:.47)*hue;
        color+=vec3(.062,.12,.24)*step(abs(r-.36),.008);
        color+=dust*hue*1.2;
        opacity=.985;
    } else {
        color=vec3(.015,.036,.14)+hue*.07;
        opacity=weight*(.08+.16*step(.63,r));
    }
    float glyph=dash+.57*etch+.7*band+gem*.95+axis*.56;
    color+=glyph*mix(vec3(1.23,.71,.2),hue*1.4,gem)+hue*aura*.61;
    ALBEDO=color;
    ALPHA=clamp(opacity+weight*(glyph+.69*aura),0.,1.)*(1.-smoothstep(.935,.949,r));
    ROUGHNESS=1.;
    METALLIC=0.;
    SPECULAR=0.;
}
