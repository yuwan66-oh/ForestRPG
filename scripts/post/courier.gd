extends RefCounted
const Roads=preload("res://scripts/post/roads.gd")
const Story=preload("res://scripts/post/story.gd")
var f
var m:
    get:return Journey.letters
var options:=[]
var choice:=0
var book
var sites
var puzzle
var bindery=preload("res://scripts/post/bindery.gd").new()
var duel
var band
var recital
const Company=preload("res://scripts/post/company.gd")
var voices=preload("res://scripts/post/voices.gd").new()
var subject:=""
var side:=-1

func setup(field):
    f=field
    if f.place=="Archive":
        f.world.populate(f)
        return
    if f.place not in f.Atlas.OUTDOORS:return
    sites=preload("res://scripts/post/outposts.gd").new()
    sites.setup(f)
    for id in Roads.CAST+Roads.SIDES:
        if Roads.zone(id)!=f.place:continue
        f.person(id,Roads.DEST[id][2],1.93)
        f.objects[id].label=Roads.subject(id)
    band=preload("res://scripts/post/troupe.gd").new()
    band.setup(f)
    voices.bind(f)

func available(id)->bool:
    if f.place=="Archive":return f.world.available(id)
    return sites!=null and sites.available(id)

func expects(id)->bool:
    if Journey.quick:return false
    if id in Company.JOBS:return not m.has("part%d"%Company.slot(id))
    if id=="ten_stage":return m.count("part",6)==6 and not m.has("encore")
    var i=Roads.SIDES.find(id)
    if i>=0:return m.next_side(Journey,i)==id
    if id in Roads.WITNESS:return m.phase()==2 and not m.has("seal%d"%Roads.WITNESS.find(id))
    return m.next_main(Journey)==id or (id=="ten_scribe" and bonus())

func bonus()->bool:
    return m.bonus()

func link()->Rect2:
    var left=539 if f.festival and f.festival.can_light() and not f.bells.active else (408 if f.pulse else 261)
    return Rect2(left,659,107,39)

func shortcut():
    var r=link()
    f.cut_panel(r,Color("09151adb"),Color("c9a768ab"),6.)
    f.keycap("L",r.position.x+27,678,f.LIGHT,27)
    f.text("信册",r.position.x+51,684,16,f.PAPER)
    if m.phase()==0 or bonus():f.rhomb(r.end-Vector2(4,34),5,f.GOLD)

func read_book():
    if Journey.quick:
        f.notify("在正式旅程中打开信册   ·   试炼不会写入冒险存档")
        return
    if f.bells and f.bells.active:
        f.notify("按 C 结束风铃连跳后可以阅读信册")
        return
    if not book:
        book=load("res://scripts/ui/letters.gd").new()
        f.add_child(book)
    book.open(self)

func step(dt):
    if sites:voices.step(f,m,dt)
    if sites and f.mode=="free" and sites.subjects:
        for id in sites.subjects:
            if sites.subjects[id].visible!=sites.available(id):sites.refresh_cats()

func interact(id):
    subject=id
    side=Roads.SIDES.find(id)
    if Journey.quick:
        f.notify("试炼不会写入旅程   ·   在冒险中接取委托")
        return
    if id in bindery.INDOORS or id=="ten_folio":bindery.meet(self)
    elif id in Company.JOBS or id=="ten_stage":Company.meet(self,id)
    elif id in Roads.CAST:Story.main(self,id)
    elif side>=0:errand(side)
    else:visit(id)

func visit(id):
    if not sites.available(id):return
    if id in sites.letters:
        var j=sites.letters[id][0]
        if not m.grant(Journey,"mail%d"%j,32,18,{},1):return
        var note=Roads.STAMPS[j]
        var lines=Array(note[1].split("\n"))
        var total=m.count("mail",12)
        var receipt="已收录  ·  漂流信笺  %d / 12。"%total
        for ink in Roads.INKS:
            if total==ink[2]:receipt+=" 解锁「"+ink[0]+"」。按 L，在印记页加盖。"
        lines.append(note[2]+"。"+receipt)
        if total==3:lines.append("书页里亮起一张门票。按 L 再按 B，查阅无址书库的线索。")
        say(lines,[],note[0])
    elif id in sites.SOOT:
        var n=sites.SOOT.find(id)
        if not m.grant(Journey,"soot%d"%n):return
        say([sites.NOTES[n]],[],"黑猫 · 煤球")
    elif id=="ten_tail":
        if not m.grant(Journey,"flight",72,32,{"iron":1}):return
        say(["尾穗抖了一下，钻出一颗灰扑扑的小脑袋。麻雀也跟着风筝学会了飞。","把羽毛带回给阿朔吧。他在风车道南边等你。"],[],"秘境  ·  云笺渡")
    elif id=="ten_kite":
        say(["四只浮舟由低到高，停在北方的半空。靠近第一艘，按住 Shift 助跑，用空格跳上去。"],[],"云笺渡")
        return
    elif id in ["ten_lyre","ten_lens"]:
        open_secret()
        return
    elif id=="ten_wing":
        night_flight()
        return
    else:return
    Score.cue("find",-8.)
    Journey.checkpoint()
    if id not in sites.SOOT:sites.refresh()

func open_secret():
    if not puzzle:
        puzzle=load("res://scripts/ui/chamber.gd").new()
        f.add_child(puzzle)
    puzzle.open(self,subject)

func night_flight():
    if not m.has("bell"):
        say(["灯芯里藏着一缕银白色的风。守钟人说，那是夜航鳐留下的呼吸。","有人把笺禾的名字刻在了灯座上。她是森荫镇的邮差。"],[],"夜航灯台")
        return
    var first="槐音留下的三枚印正在发光。折夜绕着灯台盘旋，像是还在等一个人喊它的名字。"
    if m.has("wing"):first="折夜从云海中探出头来。最快归航用了 %d 回合。可以重温，首胜奖励只发放一次。"%m.best
    say([first,"先用光芒，再敲击，最后用火焰。每回合只认一枚邮印，盖印当回合受伤减半。","三印齐，余盾尽碎，还能取回 1 BP。带着这三枚印归来，会有一尾小夜航在信册里等你。"],
        [[("再次起航" if m.has("wing") else "举灯，呼唤折夜")+"   ·   建议 Lv.12","wing"],["先准备一下","back"]],"夜航灯台  ·  雪岭上空")

func errand(i:int):
    if not m.has("start%d"%i):
        say(Story.GREETING[i],[["帮忙 · "+Roads.TALES[i],"take"],["先听听别人的故事","back"]])
    elif m.has("done%d"%i):
        var lines=[Story.AFTER[i]]
        if m.has("end"):
            lines.append(["她读到那碗粥时，全镇最会起哄的孩子也安静了下来。","笺禾在码头订了六桶粥。要亲自送到六地去呢。","那天广场的声音，够我听一辈子。","明年要在邮筒上放一百个风筝！","笺禾把信举得很高，我在井底也能看见。","镇上最大的病，是想家。那封信倒是一剂好药。"][i] if m.has("public") else "笺禾现在会笑着和我打招呼了。信里写了什么，我不问。")
        say(lines,[[("再来一局邮路棋" if m.has("won%d"%i) else "坐下来，下盘邮路棋"),"duel"],["下次再会","back"]])
    elif m.next_side(Journey,i)!=subject:
        var tip=progress(i)
        say([tip],[["记下地点","track_side"],["待会儿见","back"]])
    elif i==1:
        var a=[]
        var fish=m.ingredient(Journey.kit)
        if fish>=0:a.append(["交出 "+Journey.Ledger.FISH[fish][0]+" ×1","fish"])
        if Journey.bag.bread>=2:a.append(["交出 暖麦面包 ×2","bread"])
        a.append(["再等等","back"])
        say(["你想让他们到岸时闻见什么味道？"],a)
    elif i==5:
        var ready=m.has("fox")
        say(["我把针线都准备好了。小家伙们正往窝里衔干草呢。"],
            [[("告诉她霜狐已被赶跑" if ready else "交出 霜狐绒毛 ×2"),"tended" if ready else "fur"],["稍后再来","back"]])
    else:say([["好一阵没听到铃铛响了。你找到它了？","","是雨水！快让我听一听！","哎，你看这尾穗上有根小羽毛。","那是一轮完整的月亮吗？"][i]],
            [["交付 · "+Roads.TALES[i],"turn_in"],["稍等一下","back"]])

func progress(i:int)->String:
    if m.has("done%d"%i):return Story.AFTER[i]
    if not m.has("start%d"%i):return Story.GREETING[i][0]
    if m.next_side(Journey,i)==Roads.SIDES[i]:return "回到"+Roads.subject(Roads.SIDES[i])+"身边，亲口告诉对方这个好消息。"
    match i:
        0:return ["镇上面包坊的墙根有几枚黑脚印。","煤球往西南跑了。镇南桥北边，木栅栏旁，听听有没有铃声。","它绕过了旅店，正往更西边的废邮袋去。"][m.count("soot",3)]
        1:return "备一条普通鱼，或两块暖麦面包。海盐不收珍稀鱼。"
        2:return "去林道南岸的雨铃庭。对准旧铃按 G，再用 E 听雨。"
        3:return "向北逐层跳上三只浮舟和最上方的邮船。" if m.has("mooring") else "去高地西南的云笺渡。用 G 唤出藏在风里的浮舟。"
        4:return "秘谷北岸有座镜厅。靠近按 G，转动镜片引光入池。"
    return "在霜星雪岭战胜一次霜狐，或交给北枝两份霜狐绒毛。"

func say(lines:Array,replies:=[],title:=""):
    options=replies
    choice=0
    var art=subject if subject in Roads.PEOPLE else ("ten_cat" if subject.begins_with("ten_soot") else "")
    f.talk(subject,Roads.PEOPLE.get(subject,"旧邮路") if title=="" else title,lines,.72,art)

func choosing()->bool:
    return f.mode=="talk" and not options.is_empty() and f.page==f.pages.size()-1 and f.chars>=f.pages[f.page].length()

func rect(i:int)->Rect2:
    return Rect2(812,502-(options.size()-i)*49,372,43)

func responses():
    for i in options.size():
        var r=rect(i)
        var selected=i==choice
        var c=f.LIGHT if selected else f.ASH
        f.cut_panel(r,Color("41301df9") if selected else Color("091a25f7"),f.GOLD if selected else f.RIM,8.)
        f.keycap(str(i+1),r.position.x+27,r.get_center().y,c,25)
        f.text(options[i][0],r.position.x+55,r.position.y+28,17,c)
        if selected:f.rhomb(r.end-Vector2(22,21),5,f.GOLD)

func respond(e,pressed,ok):
    if f.waiting>0:return
    if pressed:
        match e.keycode:
            KEY_W,KEY_UP,KEY_S,KEY_DOWN:
                choice=posmod(choice+(-1 if e.keycode in [KEY_W,KEY_UP] else 1),options.size())
                Score.cue("page",-14.)
                return
            KEY_1,KEY_2,KEY_3:
                if e.keycode-KEY_1>=options.size():return
                choice=e.keycode-KEY_1
            KEY_ESCAPE:
                f.end_talk()
                return
            _:
                if not ok:return
    else:
        var item=-1
        for i in options.size():
            if rect(i).has_point(e.position):item=i
        if item==-1:return
        choice=item
    var action=options[choice][1]
    options=[]
    resolve(action)

func track(id:String):
    sites.refresh()
    m.pin(Journey,id)
    f.end_talk()
    Journey.checkpoint()
    f.notify("已追踪    ·    "+f.Atlas.NAMES[Roads.zone(id)]+"    "+Roads.subject(id)+"    ·    L 信册")

func listen(live:bool=false,track_id:int=-1):
    if not recital:
        recital=load("res://scripts/ui/recital.gd").new()
        f.add_child(recital)
    recital.open(self,live,track_id)

func resolve(action:String):
    if action.begins_with("band_"):
        Company.resolve(self,action,Journey,Score)
        return
    if action.begins_with("arc_"):
        bindery.answer(self,action)
        return
    if action=="duel":
        f.end_talk()
        if not duel:
            duel=load("res://scripts/ui/lamps.gd").new()
            f.add_child(duel)
        duel.open(self,side)
        return
    if action=="wing":
        f.end_talk()
        Journey.checkpoint()
        Journey.encounter="ray"
        Journey.respawn=f.here()
        f.mode="travel"
        f.lock(true)
        Travel.change(Travel.ARENA)
        return
    if action=="back":
        f.end_talk()
        return
    if action in ["letter","promise","track"]:
        if action!="track":
            m.grant(Journey,"letter",20,12)
            if action=="promise":m.grant(Journey,"promise")
        track(m.next_main(Journey))
        return
    if action.begins_with("boat"):
        m.grant(Journey,"boat",40,35)
        track(m.next_main(Journey,int(action.right(1))))
        return
    if action.begins_with("ask") or action.begins_with("seal"):
        var i=int(action.right(1))
        if action.begins_with("ask"):m.grant(Journey,action)
        else:m.grant(Journey,action,80,38,{"iron":1},1)
        track(m.next_main(Journey,i))
        return
    if action=="bell":
        m.grant(Journey,"bell",90,45,{"bell":1},2)
        track("ten_wing")
        return
    if action in ["public","private"]:
        var message="我记得你答应过替我保密。可如果由我亲自来读，我想，娘也会愿意的。" if m.has("promise") else "我想让大家也听一听，这十年里，每个人的窗台上都为我们亮过灯。"
        say([message if action=="public" else "那我们就这样坐一会儿吧。我把信叠好，你帮我牵住灯。"],[[("确定 · 念给全镇听" if action=="public" else "确定 · 两人的秘密"),"end_"+action],["再想一想","back"]])
        return
    if action.begins_with("end_"):
        if m.grant(Journey,"end",250,180,{"prism":2},7):
            if action=="end_public":m.grant(Journey,"public")
            Journey.rest()
            Score.cue("rest",-5.)
        Journey.checkpoint()
        say(["一只纸鸟飞过喷泉。有人跟着她读，有人在偷偷抹眼睛。书信在钟声里翻飞，像一场迟到了十年的雪。" if m.has("public") else "笺禾把信折成小小一方，放进贴着胸口的口袋里。邮筒底下，亮起一盏只照见两双靴子的灯。",
            "第七封信，已送达。邮筒里还有一封给你的回信。" if m.bonus() else "第七封信，已送达。走完六处委托，找齐十二封漂流信，再回到这里吧。"],[],"终章  ·  "+("六地同灯" if m.has("public") else "只给你听"))
        return
    if action=="postlude":
        m.grant(Journey,"postlude",120,360,{"prism":3},12)
        Journey.checkpoint()
        say(["「致一位总把别人的地址记得很清楚的朋友。」","「你不必留下寄信的地址。下雨时，来听雨。饿了，来码头。起风时，花坡上有人等你放风筝。」","「再晚一点，就回家。门边的钥匙已经挂低了一格。」","信纸背面，十二个人的名字挤在一起。空白的地方，还有一枚黑色的爪印。"],[],"尾声  ·  旅人的地址")
        return
    if action in ["take","track_side"]:
        m.grant(Journey,"start%d"%side)
        track(m.next_side(Journey,side))
        return
    if action in ["fish","bread","fur","tended","turn_in"]:
        finish_side(action)
        return

func finish_side(action:String):
    if side<0 or m.next_side(Journey,side)!=subject or not m.has("start%d"%side):
        f.end_talk()
        return
    if side==1:
        var fish=m.ingredient(Journey.kit)
        if action=="fish" and fish>=0:Journey.kit.basket[fish]-=1
        elif action=="bread" and Journey.bag.bread>=2:
            Journey.bag.bread-=2
            m.grant(Journey,"shelter")
        else:
            f.end_talk()
            return
        Journey.kit.meals=mini(9,Journey.kit.meals+2)
    if side==5 and not m.has("fox"):
        if Journey.hero.stock.get("fur",0)<2:
            f.end_talk()
            return
        Journey.hero.stock.fur-=2
        m.grant(Journey,"fleece")
    m.grant(Journey,"done%d"%side,75+side*12,60+side*6,{"iron":1},2)
    if side==0:m.companion=1
    if side==3:m.companion=2
    sites.refresh()
    if Journey.pin_id==subject:m.pin(Journey,"")
    Journey.checkpoint()
    var lines=Story.REPLIES[side].duplicate()
    if side==1:lines.push_front("把面包撕开，撒上香草。今晚整条街都是麦香。" if m.has("shelter") else "鱼入锅时，第一声汽笛正好响起来。")
    lines.append("委托完成 · "+Roads.BOONS[side]+"。"+Roads.AWARDS[side]+"。")
    lines.append("得闲了再来，咱们下一局邮路棋。漂流信上印的邮票，我全都认得。")
    say(lines)
