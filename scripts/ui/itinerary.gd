extends "res://scripts/ui/cartography.gd"
## Labels and waypoints on the same continuous relief as the field.
const REGIONS=Rect2(78,119,792,478)
const WORLD=Rect2(515,613,116,46)
const DETAIL=Rect2(894,542,302,49)
const EDGES=[Vector2i(0,1),Vector2i(0,2),Vector2i(0,4),Vector2i(1,2),Vector2i(1,5),
    Vector2i(2,3),Vector2i(2,5),Vector2i(3,5),Vector2i(2,4)]
const OFFSET=[-21.,-23.,-20.,-20.,-20.,16.]

func label(i):
    var loc=Geo.HOME[Atlas.OUTDOORS[i]]
    var p=screen(loc+Vector3(0,0,OFFSET[i]/ratio))
    return Rect2(p.round()-Vector2(68,16),Vector2(136,32))

func island_rect(i):
    var points=[screen(world_here())]
    if Journey.pin_id!="":
        var s=Book.location(Journey.pin_place,Journey.pin_id)
        if not s.is_empty():points.append(screen(Geo.location(Journey.pin_place,s[2])))
    var block=label(i)
    for offset in [Vector2.ZERO,Vector2(0,-23),Vector2(0,-54),Vector2(0,30),Vector2(86,0),Vector2(-82,0),Vector2(0,68)]:
        var rect=Rect2(block.position+offset,block.size)
        if not inside.grow(-3.).encloses(rect):continue
        var free=true
        for pt in points:
            if rect.grow(23.).has_point(pt):free=false
        for j in Atlas.OUTDOORS.size():
            if i!=j and label(j).grow(12.).intersects(rect):free=false
        if free:return rect
    return Rect2()

func service_rect(i):
    return Rect2(894,238+i*44,302,39)

func offshore(a,b):
    var queue=[[a,[]]]
    var visited=[a]
    while not queue.is_empty():
        var head=queue.pop_front()
        if head[0]==b:return head[1]
        for edge in EDGES:
            if head[0]!=edge.x and head[0]!=edge.y:continue
            var peer=edge.x+edge.y-head[0]
            if peer not in visited:
                queue.append([peer,head[1]+[edge]])
                visited.append(peer)
    return []

func ports(index,found,colors):
    paper(REGIONS)
    var here=Atlas.OUTDOORS.find(Atlas.home(field.place))
    var region=Atlas.OUTDOORS[index]
    for j in Atlas.OUTDOORS.size():
        var name_id=Atlas.OUTDOORS[j]
        var chosen=index==j
        var tint=colors[j]
        var rect=island_rect(j)
        if not rect.has_area():continue
        var tag=rect.get_center()
        var status="%d%%"%Book.percent(name_id) if found.call(name_id) else "未至"
        if chosen:cut_panel(rect.grow(3.),Color(INK,.63),GOLD,9.)
        cut_panel(rect,Color("553922") if chosen else Color("081922f0"),GOLD if chosen else Color(tint,.79),6.)
        rhomb(tag-Vector2(54.,0.),4.5,GOLD if chosen else tint,not found.call(name_id))
        text(Atlas.NAMES[name_id],tag.x-43,tag.y+6,17,LIGHT if chosen else PAPER,serif)
        text(status,tag.x+59,tag.y+5,14,tint,ui,2)
    if Journey.pin_id!="":
        var s=Book.location(Journey.pin_place,Journey.pin_id)
        if not s.is_empty():
            var pt=screen(Geo.location(Journey.pin_place,s[2]))
            if inside.grow(-17.).has_point(pt):
                pin(pt,"way",false,8.)
                cursor(pt,10.)
    you(10.)
    var plaque=Rect2(432,540,420,39)
    if screen(world_here()).y<plaque.position.y-14. or screen(world_here()).x<plaque.position.x-14.:
        cut_panel(plaque,Color("0a1923de"),Color(RIM,.82),7.)
        rhomb(Vector2(452,560),4.5,Color("8ff2ff"),true)
        text("引路灯  %d / 9"%Roads.count(),466,565,15,LIGHT)
        text("滚轮或 ± 缩放    拖动    %.1f×"%ratio,832,565,15,ASH,ui,2)
    var r=Book.ratio(region)
    text(Atlas.NAMES[region],896,149,24,LIGHT,serif)
    text(Journey.Guide.band(region),1026,148,17,GOLD,num)
    text("%02d / %02d"%[r.x,r.y],1190,148,19,colors[index],num,2)
    bar(Rect2(894,168,301,5),r.x/float(r.y),colors[index])
    var advice="你在这里    ·    选取下方目的地"
    if here!=index:
        var v=Geo.HOME[region]-world_here()
        var heading=["东","东南","南","西南","西","西北","北","东北"][posmod(roundi(atan2(v.z,v.x)*4./PI),8)]
        advice="%s方   ·   直线 %.0f m   ·   %d 段路"%[heading,Vector2(v.x,v.z).length(),offshore(here,index).size()]
    if field.place not in Atlas.OUTDOORS:advice="出门后回到"+Atlas.NAMES[Atlas.OUTDOORS[here]]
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
