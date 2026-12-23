shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled;
uniform float beat;
uniform vec3 glow : source_color = vec3(1.0,.77,.31);
void fragment() {
    vec2 p=round((UV-vec2(.5))*68.)/34.;
    float dist=length(p);
    float band=step(.74,dist)*step(dist,.82);
    float shine=step(.89,dist)*step(dist,.92)*step(.0,cos(atan(p.y,p.x)*8.+beat));
    float head=step(abs(p.y-abs(p.x)*.9+.2),.08)*step(abs(p.x),.36);
    ALBEDO=glow*1.68;
    ALPHA=(.65+.19*sin(beat*1.6))*max(head,max(band,shine));
}
