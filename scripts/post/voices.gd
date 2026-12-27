extends RefCounted
## Short, non-blocking street conversations. Avoid the upper status bars,
## any interact prompt and the player's head. Give each speaker a rest.
const Roads=preload("res://scripts/post/roads.gd")
const Company=preload("res://scripts/post/company.gd")
const STREET={
    "ten_scribe":["信封里的水还没干。","那一封，会是给谁的呢？","折夜又飞过我家啦。"],
    "ten_boat":["当心脚下，桨油滑！","一把旧桨，六个名字。","谁要搭下一班船？"],
    "ten_scout":["来，踩踩新换的木板。","又有人捎来一块木料。","往后过桥都别怕。"],
    "ten_pilot":["风筝线今天半价。","风正往雪岭吹呢。","那孩子收到信了吧？"],
    "ten_diver":["听，贝壳里有船声。","水底今天很亮啊。","海上的灯又亮了。"],
    "ten_warden":["敲钟要等风停。","好熟悉的脚步声。","十年来头一回睡过头。"],
    "ten_paws":["煤球！小毛贼！","尾巴还是耳朵？","给它捎团红线吧。"],
    "ten_cook":["末班船还没到呢。","先把水烧开。","给你留了个碗！"],
    "ten_reed":["嘘，听听那边。","雨停了，铃还响。","今天收集笑声。"],
    "ten_flock":["谁看见我的风筝了？","有麻雀搭便车吗？","把线放长一点！"],
    "ten_glass":["镜子照得见自己吗？","井底有没有月亮？","一面镜子，两片夜空。"],
    "ten_nurse":["我好像少了只手套。","小脚印，一窝！","多穿点，旅人。"],
    "elder":["桥北那盏灯又灭了。","别忘了回来歇歇。","把邮筒也漆一遍吧。"],
    "baker":["新面包出炉！","小心点，烫手！","今天的粥不收钱。"],
    "bard":["一首换一个故事。","旧邮路，慢慢走。","想听新曲子吗？"],
    "seven_fisher":["今天水浅，鱼都醒了。","嘘，浮标动了。","鱼也会等信么？"],
    "seven_trader":["收鱼，也收旧故事。","打听到矿脉了吗？","好久不见，老朋友！"]
}
var wait:=1.03
var chosen:=""
var phrase:=""
var age:=0.
var past={}
var local_ids=[]

func bind(f):
    for key in Company.JOBS:
        if key in f.objects:local_ids.append(key)
    for id in STREET:
        if id in f.objects:local_ids.append(id)

func step(f,m,delta):
    if f.mode!="free" or f.cam.scenic or f.ttl>0. or f.homecoming>=0 or f.nearby!="" or Travel.busy or (f.bells and f.bells.active):
        chosen=""
        wait=maxf(wait,.57)
        return
    if chosen!="":
        age+=delta
        if age>2.95 or f.here().distance_squared_to(f.objects[chosen].pos)>65.:
            chosen=""
            wait=3.8
        return
    wait-=delta
    if wait>0.:return
    wait=.2
    if f.player.airborne or f.player.recovering:return
    var best=34.
    var point=f.here()
    for id in local_ids:
        if f.age<past.get(id,0.):continue
        var obj=f.objects[id]
        var d=point.distance_squared_to(obj.pos)
        if d<5.42 or d>best:continue
        var p=f.point(obj)
        if p.x<138 or p.x>1142 or p.y<181 or p.y>580 or (absf(p.x-640.)<115 and p.y>274 and p.y<474):continue
        best=d
        chosen=id
    if chosen=="":return
    var i=Roads.SIDES.find(chosen)
    var index=int(m.has("letter"))+int(m.has("end"))
    if i>=0:index=int(m.has("start%d"%i))+int(m.has("done%d"%i))
    phrase=Company.SPEECH[Company.slot(chosen)] if chosen in Company.JOBS else STREET[chosen][index]
    if i>=0 and m.has("won%d"%i):phrase=["再来盘邮路棋吧！","这回我可有新招了。"][i%2]
    if m.companion==1 and chosen=="ten_paws":phrase="煤球，常回来吃饭呀！"
    if chosen=="ten_scribe" and m.bonus():phrase="有你的信，旅人！"
    if chosen=="ten_scribe" and m.phase()==5:phrase="你们回来了！"
    age=0.
    past[chosen]=f.age+28.

func speech(f,key:String,p:Vector2)->bool:
    if key!=chosen or f.nearby!="" or p.x<124 or p.x>1156 or p.y<164 or p.y>567:return false
    if absf(p.x-640.)<119 and p.y>261 and p.y<470:return false
    var alpha=smoothstep(0.,.18,age)*(1.-smoothstep(2.51,2.94,age))
    var size=f.ui.get_string_size(phrase,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+32
    var y=roundf(p.y-27.+4.*(1.-alpha))
    var x=p.x
    for other in local_ids:
        if other==key:continue
        var head=f.project(f.objects[other].pos+Vector3.UP*1.33)
        if absf(head.y-y)<52. and absf(head.x-x)<size*.5+33.:
            x=p.x+signf(p.x-head.x)*(size*.5-17.)
            x=clampf(x,17.+size*.5,1263.-size*.5)
    f.cut_panel(Rect2(round(x-size*.5),y-17,size,34),Color(.065,.119,.16,.94*alpha),Color(f.GOLD,.86*alpha),7.)
    f.text(phrase,x,y+6,16,Color(f.PAPER,alpha),f.ui,1,0)
    f.rhomb(Vector2(p.x,y+21),3.,Color(f.GOLD,alpha))
    return true
