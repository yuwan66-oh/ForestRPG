shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;
uniform vec3 light_color : source_color = vec3(.9,.53,.12);
uniform float spin = 0.;

void fragment() {
    vec2 p = round((UV - .5) * 208.)/104.;
    float radius = length(p);
    float a = atan(p.y,p.x+.00001);
    float bead = abs(fract((a + spin*.4)*1.90986+.5)-.5);
    float kite = 1.-step(.14,bead+abs(radius-.83)*1.15);
    float rim = abs(radius-.83);
    float line = (1.-smoothstep(.002,.016,rim))*(.8+.2*sin(12.*a+spin));
    float rune = (1.-smoothstep(.002,.018,abs(radius-.64)))*step(.055,bead);
    float pulse = (1.-smoothstep(.026,.18,rim))*(.15+.11*cos(spin*2.));
    ALBEDO = mix(vec3(1.65,.81,.17),light_color*2.,kite);
    ALPHA = min(1.,line+rune*.66+.99*kite+pulse);
    METALLIC = 0.;
    ROUGHNESS = 1.;
    SPECULAR = 0.;
}
