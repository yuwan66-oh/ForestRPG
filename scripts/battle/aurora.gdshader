shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;
uniform float strength : hint_range(0.,1.) = 0.;
void fragment() {
    float x = UV.x * 27.0;
    float t = TIME * .42;
    float wave = .48 + .135*sin(x*.63+t) + .044*sin(x*1.78-t*1.15);
    float y = UV.y-wave;
    float ray = .43+.19*sin(36.*x+sin(7.*x+t)*2.+t)+.19*sin(22.*x-t)+.19*sin(67.*x-2.*t);
    float curtain = (1.-smoothstep(-.05,.10,y)) * exp(min(0.,y)*6.)*(.6+ray*.8);
    float arc = exp(-abs(y)*33.)*.36;
    float mask = smoothstep(0.,.12,UV.x)*smoothstep(0.,.12,1.-UV.x);
    ALBEDO = mix(vec3(.04,.95,.76),vec3(.56,.04,1.4),clamp(-y*4.+.23+.19*sin(x+t),0.,1.));
    ALPHA = mask*strength*clamp(curtain+arc,0.,1.);
}
