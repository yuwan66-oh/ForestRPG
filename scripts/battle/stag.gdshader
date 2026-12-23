shader_type spatial;
render_mode unshaded, cull_disabled, depth_prepass_alpha;

// The poses share a hoof origin even though idle and action canvases differ.
uniform sampler2D pose_tex : source_color, filter_nearest, repeat_disable;
uniform sampler2D wind_mask : filter_nearest, repeat_disable;
uniform int pose_id = 0;
uniform vec2 offset_pixels = vec2(0.0,273.5);
uniform float clock_s = 0.0;
uniform float motion = 1.0;
uniform float recoil = 0.0;
uniform float lean = 0.0;
uniform float lift = 0.0;
uniform float glow = 0.0;
uniform float flash = 0.0;
uniform float opacity = 1.0;
const vec2 PAD = vec2(1.34, 1.14);

void vertex() {
    // Preserve the fixed-Y billboard in orbit shots. Expand the mesh *about
    // the feet*, then undo the padding in UVs so no antler tip gets cropped.
    vec3 front = normalize(vec3(INV_VIEW_MATRIX[2].x, 0.0, INV_VIEW_MATRIX[2].z));
    vec3 up = vec3(0.0, 1.0, 0.0);
    MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(cross(up,front),0.),vec4(up,0.),
                                           vec4(front,0.),MODEL_MATRIX[3]);
    VERTEX.xy *= PAD;
}

vec2 lookup_uv(vec2 p, vec2 extent) {
    return vec2(0.5) + (p-offset_pixels)*vec2(1.0,-1.0)/extent;
}

void fragment() {
    vec2 extent = vec2(textureSize(pose_tex,0));
    vec2 p = ((UV-vec2(0.5))*extent*vec2(1.0,-1.0)+offset_pixels)*PAD;
    bool idle = pose_id == 0;
    bool down = pose_id == 4;
    bool low = down || pose_id == 1;
    float t = clock_s;
    float flex = smoothstep(45.,410.,p.y);
    float upper = smoothstep(265.,520.,p.y);
    // Signed spring response. Positive recoil tips the head left, away from
    // the hit. All displacements reach exactly zero in the lower hoof band.
    p.x += flex*(recoil*31.0 - lean*19.0 - lift*16.0);
    p.y += flex*(lift*58.0 + lean*9.0 + recoil*7.0);
    vec2 leaf_point = p;
    float breath = sin(2.27*t) + 0.14*sin(4.54*t-0.6);
    vec2 chest = p-vec2(idle ? 0. : 55.,low ? 173. : 226.);
    float ribs = 1.0 - smoothstep(0.25,1.0,length(chest/vec2(160.,141.)));
    float inhale = breath*motion*(down ? 0.36 : 1.0);
    p.x -= chest.x*0.039*ribs*inhale;
    p.y -= (3.25*ribs+1.35*flex)*inhale;
    float boughs = upper*motion*(down ? 0.38 : 1.0);
    p.x -= (4.2*sin(t*1.56-0.5)+1.8*sin(t*2.27))*boughs;
    p.y -= (p.x*0.012*sin(t*1.56+0.36)+sin(t*2.27-0.7))*boughs;
    if (down) {
        float tremor = sin(t*35.)*0.84+sin(t*18.)*0.62;
        p.x += motion*flex*tremor;
        p.y += motion*flex*(sin(t*26.)+1.3*breath);
    }
    vec2 ref = lookup_uv(p,extent);
    vec4 ink = texture(pose_tex,ref);
    if (idle) {
        // Re-sample only disconnected leaves and motes on an independent
        // breeze. Keeping an explicit mask prevents duplicates at old UVs.
        if (texture(wind_mask,ref).r>0.5) { ink=vec4(0.0); }
        float phase = leaf_point.x*0.018+leaf_point.y*0.009;
        leaf_point += motion*vec2(5.6*sin(t*1.79+phase),7.5*cos(t*2.08+phase));
        vec2 leaf_uv = lookup_uv(leaf_point,extent);
        if (texture(wind_mask,leaf_uv).r>0.5) { ink=texture(pose_tex,leaf_uv); }
    }
    if (ink.a < 0.05 || opacity < 0.001) { discard; }
    // Linear sample space. Cyan grooves receive light, yellow leaves and
    // moss retain their original pigment. BREAK extinguishes the grooves.
    float rune = smoothstep(.055,.35,min(ink.g,ink.b)-ink.r*.85);
    float crown = smoothstep(305.,416.,p.y);
    float accent = pose_id==2 ? (0.35+1.25*crown) : 1.;
    if (pose_id==3) { accent += 0.48*sin(t*8.4-p.y*0.021); }
    vec3 albedo = ink.rgb*1.28;
    if (down) { albedo *= 0.82-0.57*rune; }
    ALBEDO = mix(albedo, vec3(1.9,1.79,1.51),flash);
    EMISSION = vec3(0.12,1.0,.84)*glow*rune*accent*(1.-flash);
    ROUGHNESS = 1.0;
    METALLIC = 0.0;
    SPECULAR = 0.0;
    ALPHA = ink.a*opacity;
}
