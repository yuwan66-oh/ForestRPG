extends Sprite3D
## Small paper actors with hand-keyed poses. Idle frames share one boot anchor.
const Roads=preload("res://scripts/post/roads.gd")
static var NAMES={"elder":"村长 · 榛伯","baker":"面包师 · 麦穗","host":"旅店老板 · 榆娘","bard":"吟游诗人 · 洛笛","spirit":"萤孢灵","seven_fisher":"老渔夫 · 苇叔","seven_trader":"旅商 · 艾露"}.merged(Roads.PEOPLE)
const TIMING=[[.49,.23,.31,.27,.36,.085],[.44,.21,.31,.35,.08,.46],[.42,.31,.08,.26,.35,.31],[.24,.21,.23,.08,.24,.34]]
const PlayerScript=preload("res://scripts/player.gd")
var actor:=""
var times=[]
var age:=0.
var elapsed:=0.
var shadow:MeshInstance3D
var paused:=false

func configure(kind:String):
    actor=kind
    texture=load("res://assets/characters/folk/"+kind+".png")
    texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
    pixel_size=.03125 if kind!="spirit" else .022
    hframes=6
    offset=Vector2(0,28)
    billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
    alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
    cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    times=TIMING[NAMES.keys().find(kind)%TIMING.size()] if kind!="spirit" else [.13,.135,.145,.125,.16,.17]
    modulate=Color(1.11,1.09,1.08) if kind!="spirit" else Color(1.27,1.34,1.39)
    return self

func _ready():
    shadow=PlayerScript.shadow(self,.93 if actor!="spirit" else .73)
    if actor=="spirit":
        var lamp=OmniLight3D.new()
        lamp.position.y=.75
        lamp.light_energy=1.42
        lamp.light_color=Color("4df7ec")
        lamp.light_specular=0
        lamp.omni_range=2.48
        add_child(lamp)

func _process(delta):
    if paused:return
    elapsed+=delta
    age+=delta
    if elapsed>=times[frame]:
        elapsed-=times[frame]
        frame=(frame+1)%6
    if actor=="spirit":
        shadow.scale=Vector3.ONE*(.95+.17*cos(age*TAU/.86))
