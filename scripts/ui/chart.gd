extends "res://scripts/ui/cartography.gd"
## Drawn from world coordinates. The inn shares the town's exterior chart.
const NOTES=[
    ["oath","灯起森荫","村长说，喷泉里有两个月亮。"],
    ["host","炉边薄荷","热茶的香气一直跟着我走出镇口。"],
    ["camp","两簇火苗","我把提灯挪近篝火，听它们叙旧。"],
    ["spirit","孢子微光","原来漂浮的小灯也会认得朋友。"],
    ["verse","散落的旧歌","第三段旋律，是唱给迷路的鹿神的。"],
    ["guardian","守灯人","今夜的灯，换他们来点。"]
]
func _ready():
    super()
    field=get_parent().field

func _draw():
    if not field:return
    cut_panel(Rect2(141,165,492,410),Color("11242c"),RIM,9.)
    var region=Atlas.home(field.place)
    plot(region,Rect2(150,179,474,322),"",true)
    var p=field.player.position
    text("%s  ·  %d%%     X %+.1f    Z %+.1f    高 %.1f m"%[Atlas.NAMES[region],Book.percent(region),p.x,p.z,p.y],159,527,16,LIGHT)
    keycap("M",174,552,GOLD)
    text("大地图与路标传送",200,558,16,TEAL)
    text("已收集灯芯   %d / 8"%Book.shards(),609,558,15,GOLD,ui,2)
    var total=0
    for entry in NOTES:
        if Journey.has(entry[0]):total+=1
    text("沿途拾忆",674,194,24,LIGHT,serif)
    text("%02d    /    %02d"%[total,NOTES.size()],1118,193,19,GOLD,num,2)
    rule(674,1116,207)
    for i in NOTES.size():
        var note=NOTES[i]
        var y=242+56*i
        var unlocked=Journey.has(note[0])
        rhomb(Vector2(683,y-7),5,GOLD if unlocked else FAINT,not unlocked)
        text(note[1],708,y,18,GOLD if unlocked else ASH,serif)
        if unlocked:text(note[2],708,y+22,16,PAPER)
        else:rule(824,1108,y-6,Color(FAINT,.41))
    text("◎  所在位置     ◇  沿途去处",1120,574,15,ASH,ui,2)
