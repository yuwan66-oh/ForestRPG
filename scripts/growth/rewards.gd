extends RefCounted
## Receipts are immutable for the lifetime of the animation. Closing the panel
## early cannot cancel the reward or repeat it after a reload.
const Growth=preload("res://scripts/growth/progression.gd")
const HERO=preload("res://assets/characters/hero/walk_S_01.png")
const PEARL=Color("fff3ce")
const GILT=Color("ffcd73")
const CYAN=Color("8aeaca")
const INK=Color("0a151df9")
const EDGE=Color("a48756")
var receipt:={}
var age:=0.
var sounded:=false

static func roll(entry:Dictionary,t:float)->Dictionary:
    var p=smoothstep(.1,1.08,t) if Score.motion else 1.
    return Growth.meter(roundi(lerpf(entry.start,entry.end,p)))

static func victory(h):
    var a=Journey.result
    var m=roll(a,h.result_age)
    var lv=m.lv-a.before.rank
    var lit=lv>0
    var t=h.result_age if Score.motion else 1.
    var center=Vector2(640,150)
    h.plate(Rect2(249,113,782,501),INK,GILT,24)
    h.plate(Rect2(256,120,768,487),Color.TRANSPARENT,Color(EDGE,.52),20)
    var accent=GILT if lit else CYAN
    for j in 18:
        var k=1.-j/18.
        var hue=Color(accent,.015*k)
        h.draw_circle(center,50+6*j,hue)
    for side in [-1,1]:
        for i in 13:
            var v=Vector2.from_angle((i-6)*.075)
            v.x*=side
            var r=34+(i%2)*14+6.*sin(t*3.1+.72*i)
            var p=Vector2(640+side*173,172)
            h.line(p+v*8,p+v*r,Color(accent,.55),1.15)
            if i%3==0:h.diamond(p+v*(r+8),2.2,accent)
    h.diamond(center-Vector2(0,42),26,INK)
    h.diamond(center-Vector2(0,42),26,accent,false)
    h.diamond(center-Vector2(0,42),10,accent)
    if lit and Score.motion:
        for i in 43:
            var q=fposmod(.618*i+t*(.3+.05*(i%5)),1.)
            var pt=Vector2(298+(i*113)%694,314-q*251)
            h.diamond(pt,1+i%3,Color(GILT,sin(PI*q)*.8))
    h.label("LEVEL UP!" if lit else "VICTORY",640,186,46,accent,h.number,1)
    var small=h.rules.enemy+"   ·   "+str(h.rules.turn)+" 回合"
    if h.rules.ray:
        small="折夜    ·    %d 回合    ·    卸下 %d 枚邮印"%[h.rules.turn,h.rules.seals]
        if h.rules.seals>=3:small+="    ·    获得旅伴「小夜航」"
    h.label(small,640,219,18,h.PAPER,h.display,1)
    var dock=Vector2(373,325)
    h.draw_circle(dock,65,Color("183039"))
    h.draw_arc(dock,65.,0,TAU,64,EDGE,1.5,true)
    h.draw_arc(dock,71.,0,TAU,64,Color(EDGE,.42),1.,true)
    h.draw_texture_rect(HERO,Rect2(dock-Vector2(64,67+round(2*sin(t*3.))),Vector2(128,128)),false)
    for side in [-1,1]:h.diamond(dock+Vector2(side*71,0),4,GILT)
    var x=487
    h.label("Lv. %d"%m.lv,x,263,28,PEARL,h.number)
    h.label("EXP   +%d"%a.gain,708,261,21,GILT,h.number,1)
    h.label(m.label,960,261,20,h.PAPER,h.number,2)
    h.bar(x,277,473,11,m.ratio,GILT)
    if 0<m.ratio and m.ratio<1:h.diamond(Vector2(x+473*m.ratio,282),6.,PEARL)
    for i in 6:
        var p=x+167*(i%3)
        var y=329+44*int(i/3.)
        var id=Growth.ATTR[i]
        var diff=a.after[id]-a.before[id]
        h.label(Growth.LABELS[i],p,y,16,h.MUTE)
        h.label(str(a.after[id] if lit else a.before[id]),p+88,y,21,h.PAPER,h.number,2)
        if lit:h.label("+%d"%diff,p+99,y,17,CYAN,h.number)
    var detail="星辉天赋点 +%d     ·     HP / MP 已回满"%a.levels if lit else ("等级已满   ·   继续收集素材" if m.lv==Growth.CAP else "距离下一级还需 %d EXP"%(m.cap-m.value))
    h.label(detail,723,414,18,CYAN if lit else h.MUTE,h.font,1)
    h.line(Vector2(303,436),Vector2(977,436),Color(EDGE,.7))
    for side in [-1,1]:h.diamond(Vector2(640+337*side,436),3,EDGE)
    var extra="     ·     "+a.pocket if a.has("pocket") else ""
    h.label("林币 +%d     ·     星辉 +%d"%[a.coins,a.stars]+extra,640,469,19,GILT,h.font,1)
    h.label(Journey.hero.loot_line(a.items),640,502,18,PEARL,h.font,1)

func field_progress()->Dictionary:
    # Combat can finish before the field had time to show a discovery.
    # Display the authoritative level even then. Only animate the bar for
    # the latest gain, never replay a lower rank over a newer character.
    var current=Growth.meter(Journey.hero.xp)
    if not receipt.is_empty() and receipt.end==Journey.hero.xp and current.lv<Growth.CAP:
        var m=roll(receipt,age)
        current.ratio=m.ratio if m.lv==current.lv else 0.
    return current

func step(field,dt):
    if Travel.busy or field.mode!="free" or field.cam.scenic or field.homecoming>=0:return
    if field.show_chimes():return
    if receipt.is_empty():
        if Journey.gains.is_empty():return
        receipt=Journey.gains.pop_front()
        sounded=false
        age=0.
    age+=dt
    if not sounded and receipt.levels>0 and receipt.end==Journey.hero.xp and roll(receipt,age).lv>receipt.before.rank:
        Score.cue("eight_rise",-6.)
        sounded=true
    if age>(3.65 if receipt.levels>0 and receipt.end==Journey.hero.xp else 2.2):receipt={}

func field_meter(f):
    if f.homecoming>=0 or f.show_chimes():return
    var active=not receipt.is_empty()
    var m=field_progress()
    var earlier=active and receipt.end<Journey.hero.xp
    var up=active and not earlier and receipt.levels>0 and sounded
    var tall=up and age<3.48
    var h=175 if tall else (84 if active else 52)
    f.cut_panel(Rect2(22,21,271,h),Color("081720e6") if active else Color("09151acb"),GILT if up else Color("c9a768ab"),8.)
    f.text("Lv. %d"%m.lv,40,48,19,PEARL,f.num)
    var points=Journey.hero.points()
    f.text("T  "+str(points),124,47,15,GILT if points else f.ASH,f.num,1)
    f.text("EXP   "+m.label,275,47,15,f.GOLD,f.num,2)
    f.bar(Rect2(40,57,232,5),m.ratio,GILT)
    if not active:return
    if tall:
        f.text("LEVEL UP!",40,93,23,GILT,f.num)
        f.text("天赋点 +%d"%receipt.levels,275,93,16,CYAN,f.ui,2)
        for i in 6:
            var key=Growth.ATTR[i]
            var x=40+i%3*82
            var y=124+26*int(i/3.)
            f.text(Growth.LABELS[i],x,y,15,f.ASH)
            f.text("+%d"%(receipt.after[key]-receipt.before[key]),x+37,y,16,CYAN,f.num)
        var status="体力与魔力已回满" if Journey.hp==Journey.HP and Journey.mp==Journey.MP else "可按 T 点亮天赋"
        f.text("经验 +%d    ·    "%receipt.gain+status,40,179,15,PEARL)
    else:
        var detail="+%d EXP"%receipt.gain if receipt.gain>0 else "MAX"
        f.text("探索 +%d EXP"%receipt.gain if earlier else detail,40,91,15 if earlier else 17,CYAN,f.ui if earlier else f.num)
        f.text(Journey.hero.loot_line(receipt.items) if receipt.items.size()==1 else "旅途收获",273,91,15,f.PAPER,f.ui,2)
