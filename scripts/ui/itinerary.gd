extends "res://scripts/ui/cartography.gd"
## A schematic route map. Island centers use integer coordinates on the original
## 396x239 texture. Roads between them follow the same graph as field arrows.
const PAPER_MAP=preload("res://assets/ui/seven/world.png")
const REGIONS=Rect2(78,119,792,478)
const WORLD=Rect2(515,613,116,46)
const DETAIL=Rect2(894,542,302,49)
const CENTERS=[Vector2(94,128),Vector2(55,46),Vector2(252,137),Vector2(188,46),Vector2(166,200),Vector2(328,48)]
const EDGES={
    Vector2i(0,1):[Vector2(71,104),Vector2(57,89),Vector2(59,62)],
    Vector2i(0,2):[Vector2(144,126),Vector2(164,117),Vector2(199,133)],
    Vector2i(0,4):[Vector2(95,145),Vector2(86,181),Vector2(111,193)],
    Vector2i(1,3):[Vector2(97,45),Vector2(114,36),Vector2(147,46)],
    Vector2i(2,3):[Vector2(219,118),Vector2(199,96),Vector2(195,60)],
    Vector2i(2,5):[Vector2(283,122),Vector2(326,107),Vector2(328,64)]
}

func island_rect(i):
    return Rect2(REGIONS.position+CENTERS[i]*2.-Vector2(98,69),Vector2(196,133))

func service_rect(i):
    return Rect2(894,238+i*44,302,39)

func offshore(a,b):
    var links=[]
    var src=Atlas.OUTDOORS[a]
    var dest=Atlas.OUTDOORS[b]
    for j in 6:
        if src==dest:break
        var nxt=Atlas.next_leg(src,dest)
        if nxt==src:break
        var first=Atlas.OUTDOORS.find(src)
        var last=Atlas.OUTDOORS.find(nxt)
        links.append(Vector2i(mini(first,last),maxi(first,last)))
        src=nxt
    return links

func ports(index,found,colors):
    draw_texture_rect(PAPER_MAP,REGIONS,false)
    draw_rect(REGIONS,RIM,false,1.5)
    var here=Atlas.OUTDOORS.find(Atlas.home(field.place))
    var selected=offshore(here,index)
    for edge in EDGES:
        var points=EDGES[edge]
        var hot=edge in selected
        var steps=11 if edge.y==4 or edge.y==5 else 8
        for j in steps:
            var t=(j+.5)/steps
            var pt=REGIONS.position+2.*points[0].bezier_interpolate(points[1],points[1],points[2],t)
            draw_circle(pt,3,DARK_SEA)
            draw_circle(pt,2.2 if hot else 1.63,LIGHT if hot else Color("b39566"))
    for j in range(11):
        var a=clock*(.37 if Score.motion else 0.)+j*8.7
        var c=Color(PAPER,.33+.28*sin(a*3.))
        var pt=REGIONS.position+Vector2(320+sin(a*.12+j)*302,227+sin(a)*196)
        rhomb(pt,1.86,c)
    var region=Atlas.OUTDOORS[index]
    for j in Atlas.OUTDOORS.size():
        var name_id=Atlas.OUTDOORS[j]
        var chosen=index==j
        var tint=colors[j]
        var tag=REGIONS.position+CENTERS[j]*2.+Vector2(0,44)
        var status="%d%%"%Book.percent(name_id) if found.call(name_id) else "未至"
        var rect=Rect2(tag.x-81,tag.y-18,162,36)
        if chosen:cut_panel(rect.grow(4.),Color(INK,.52),Color(GOLD,.68),10.)
        cut_panel(rect,Color("533924") if chosen else Color("0a1a23ef"),GOLD if chosen else Color(tint,.79),7.)
        if here==j:lantern(tag+Vector2(-63.,2.),.43,GOLD)
        else:rhomb(tag+Vector2(-63.,0.),4.5,tint,not found.call(name_id))
        text(Atlas.NAMES[name_id],tag.x-48,tag.y+6,18,LIGHT if chosen else PAPER,serif)
        text(status,tag.x+69,tag.y+6,15,tint,ui,2)
        if chosen:
            var loc=REGIONS.position+CENTERS[j]*2.+Vector2(-80.,-34.)
            draw_circle(loc,11.,INK)
            rhomb(loc,7.+sin(clock*4.)*.88,GOLD,true)
            rhomb(loc,3.,GOLD)
    var r=Book.ratio(region)
    text(Atlas.NAMES[region],896,149,24,LIGHT,serif)
    text(Journey.Guide.band(region),1026,148,17,GOLD,num)
    text("%02d / %02d"%[r.x,r.y],1190,148,19,colors[index],num,2)
    bar(Rect2(894,168,301,5),r.x/float(r.y),colors[index])
    var advice="已在这里   ·   选择去处，沿箭头前行"
    if here!=index:
        var src=Atlas.OUTDOORS[here]
        var next=Atlas.next_leg(src,region)
        var toward=""
        for link in Atlas.LINKS[src]:
            if link[3]==next:toward=Atlas.heading(link)
        if src=="Main" and next=="ForestTrail":toward="北行"
        if src=="ForestTrail" and next=="Main":toward="南行"
        advice="先%s至%s    ·    %d 段路"%[toward,Atlas.NAMES[next],selected.size()]
    if field.place not in Atlas.OUTDOORS:advice="从南门回到"+Atlas.NAMES[Atlas.OUTDOORS[here]]
    text(advice,896,200,16,PAPER)
    text("追踪目的地",895,228,15,GOLD)
    text("数字键或点击",1191,228,15,ASH,ui,2)
    for i in 4:
        var entry=Book.SERVICES[region][i]
        var picked=Journey.pin_place==region and Journey.pin_id=="@"+str(i)
        var b=service_rect(i)
        var p=b.get_center()
        cut_panel(b,Color("354338") if picked else BOOK,TEAL if picked else Color("3e5457"),7.)
        keycap(str(i+1),917,p.y,LIGHT)
        text(entry[0],945,p.y+6,17,TEAL if picked else PAPER)
        text("取消" if picked else "追踪",1177,p.y+5,15,TEAL if picked else ASH,ui,2)
    rule(896,1190,427,Color(RIM,.68))
    var kit=Journey.kit
    for i in 3:
        var y=454+i*32
        var n=[kit.casts.size(),kit.defeated.size(),int(Journey.unlocked)+int(Journey.relay.frost)][i]
        var maximum=[4,4,2][i]
        var c=GOLD if n>=maximum else ASH
        rhomb(Vector2(903,y-6),4.,c,n<maximum)
        text(["四水来信","季节来客","苍林连战"][i],917,y,16,c,serif)
        var desc=["垂钓水域","巡游兽种","鹿神与古鸮"][i]
        if i==0 and n==4:desc="回港找渔夫" if kit.guild<2 else "已寄信"
        if i==1 and n==4:desc="回镇看告示" if not Journey.has("warden") else "已收赏"
        if i==2 and n==2:desc="标题页已解锁"
        text(desc,1107,y,15,ASH,ui,2)
        text("%d / %d"%[n,maximum],1189,y,16,TEAL if n==maximum else ASH,ui,2)
    cut_panel(DETAIL,Color("473828"),GOLD,8.)
    keycap("E",926,566,LIGHT)
    text("展开地区手记",1059,574,19,PAPER,serif,1)

const DARK_SEA=Color("0c2027")
