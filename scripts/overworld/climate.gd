extends RefCounted
## One exposure pipeline. Every source contributes on both sides of the pass,
## including its own directional sunlight, light shafts and distance haze.
const Geo=preload("res://scripts/overworld/geography.gd")
const HAZE={"Main":[.00086,"ffffc9"],"ForestTrail":[.00105,"5179a2"],
    "Windward":[.00087,"fce7b1"],"Tidevault":[.00182,"735b94"],
    "Harbor":[.00119,"ffab6a"],"Ridge":[.00131,"788fde"]}
const SKY=["ambient_light_color","ambient_light_energy","background_color","tonemap_exposure",
    "fog_light_color","fog_density","fog_sun_scatter","glow_intensity","glow_strength",
    "glow_hdr_threshold","volumetric_fog_albedo","volumetric_fog_density"]
var palette={}
var env:Environment
var sky:ProceduralSkyMaterial
var sun:DirectionalLight3D
var weights:Dictionary={}
var last_position=Vector3.INF
var last_lanterns:=-1.
var last_view:=-1.
var last_quality:=-1

func register(zone):
    var id=String(zone.name)
    var base=zone.get_node("WorldEnvironment").environment
    var lamp=zone.get_node("Sun")
    var p={"angle":lamp.rotation_degrees,"sun":lamp.light_color,"strength":lamp.light_energy}
    for k in SKY:p[k]=base[k]
    p.volumetric_fog_density=HAZE[id][0]
    p.volumetric_fog_albedo=Color(HAZE[id][1])
    palette[id]=p
    if id=="Harbor":
        var dark=p.duplicate()
        dark.merge({"ambient_light_color":Color("79a0f3"),"ambient_light_energy":.62,
            "background_color":Color("282d68"),"fog_light_color":Color("43377c"),"fog_density":.0081,
            "volumetric_fog_albedo":Color("6c63e2"),"sun":Color("798ce2"),"strength":.48,
            "glow_intensity":.41},true)
        palette["Festival"]=dark

func bind(root):
    var node=root.get_node("WorldEnvironment")
    node.environment=node.environment.duplicate()
    env=node.environment
    # The ambient source is explicit. No realtime reflections are needed to
    # recolour the sky dome over matte, pixel-painted surfaces.
    sky=ProceduralSkyMaterial.new()
    sky.sky_curve=.24
    sky.ground_curve=.25
    sky.sun_angle_max=5.
    env.sky=Sky.new()
    env.sky.sky_material=sky
    env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
    env.background_mode=Environment.BG_SKY
    env.volumetric_fog_length=44.
    env.volumetric_fog_detail_spread=2.
    env.volumetric_fog_ambient_inject=.13
    sun=root.get_node("Sun")
    sun.light_volumetric_fog_energy=1.34

func update(root,force=false):
    var p=root.player.position
    var festival=root.fields.get("Harbor")
    var night=smoothstep(0.,1.,festival.festival.shade) if festival else 0.
    var wide=root.cam.panorama
    if not force and p==last_position and night==last_lanterns and absf(wide-last_view)<.0001 and last_quality==Score.quality:return
    last_position=p
    last_quality=Score.quality
    last_lanterns=night
    last_view=wide
    weights=Geo.weights(p)
    var mix=weights.duplicate()
    mix["Festival"]=night*mix.Harbor
    mix.Harbor*=1.-night
    var out={}
    for id in mix:
        if mix[id]<=.000001:continue
        for k in palette[id]:
            var value=palette[id][k]*mix[id]
            out[k]=out[k]+value if out.has(k) else value
    for k in SKY:
        if k=="fog_density" or k=="volumetric_fog_density":
            env[k]=out[k]*(1.-wide*.7)
        else:env[k]=out[k]
    sky.sky_top_color=out.background_color.darkened(.23)
    sky.sky_horizon_color=out.background_color.lerp(out.fog_light_color,.62)
    sky.ground_horizon_color=sky.sky_horizon_color
    sky.ground_bottom_color=out.ambient_light_color.darkened(.51)
    env.volumetric_fog_enabled=Score.quality==2
    sun.rotation_degrees=out.angle
    sun.light_color=out.sun
    sun.light_energy=out.strength
    root.light_mix=Vector3(mix.Tidevault,mix.Festival,mix.ForestTrail)
