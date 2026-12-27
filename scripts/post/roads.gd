extends RefCounted
## Authoring coordinates, always relative to a district. The journal, compass,
## continent map and conversations use the same destinations.
const PEOPLE={
    "ten_scribe":"新任邮差 · 笺禾","ten_boat":"修船匠 · 芦婆","ten_scout":"看桥人 · 砚青",
    "ten_pilot":"风筝师 · 栖风","ten_diver":"采珠人 · 澈","ten_warden":"守钟人 · 冬弦",
    "ten_paws":"毛线铺 · 小桃","ten_cook":"夜摊掌勺 · 海盐","ten_reed":"采音师 · 青栎",
    "ten_flock":"追风童子 · 阿朔","ten_glass":"磨镜师 · 昙","ten_nurse":"巡山医师 · 北枝",
    "ten_binder":"装订师 · 岚页","ten_cat":"煤球",
    "ten_song0":"短琴手 · 木扣","ten_song1":"吹笛人 · 蒲苗","ten_song2":"竖琴师 · 弦月",
    "ten_song3":"弦琴师 · 苍叔","ten_song4":"鼓手 · 焰","ten_song5":"摇铃人 · 铃莓"
}
const CAST=["ten_scribe","ten_boat","ten_scout","ten_pilot","ten_diver","ten_warden"]
const SIDES=["ten_paws","ten_cook","ten_reed","ten_flock","ten_glass","ten_nurse"]
const WITNESS=["ten_scout","ten_pilot","ten_diver"]
const TALES=["替谁守夜","给末班船的汤","雨声收藏家","风筝上的乘客","一盏灯的去处","不肯冬眠的病人"]
const BOONS=["煤球同行","热汤开席","雨铃回响","纸鸢随风","透镜寻邮","随身药囊"]
const AWARDS=["可在信册里呼唤黑猫煤球","得到烤鱼，营地疗养后多一份便当","战斗首次破防时回魔 5 点","奔跑时有纸鸢相伴，可关闭","落邮线索会在地图上显现","战斗中首次用面包额外回复 30 生命"]
const STAMPS=[
    ["窗台上的爪印","门闩太高，记得给我留一扇小窗。\n还有，明天别再把我的碗收进柜子。","一张沾满煤灰的订餐单"],
    ["不肯卖的麦子","用今年最大的一粒种子，种出一片田。\n等我拔节时，娘会知道我长多高了。","写给来年春天的麦穗"],
    ["回音","走到桥的另一头，再喊一声我的名字。\n我学会了像林子那样回答你。","稚拙的字。背面是一座桥"],
    ["松针脚印","请顺着这行脚印往前走。\n到没有脚印的地方，抬起头来。","信封里夹着一片树屋的瓦"],
    ["直上云端","高地的风筝店卖线，也替人剪线。\n剪线那一天，不收钱。","一张旧风筝店的名片"],
    ["归鸟","画一只鸟，纸就飞了。\n我还没画它的第二只翅膀呢。","邮戳盖在了缺翅的地方"],
    ["月光欠条","今夜借月光三两，照路。\n待潮水涨满，连星星一起还。","潮痕恰好漫过了落款"],
    ["海底的小窗","你问我海底能看见天空吗？\n我带上这面镜子，就能。","一封从水下寄来的明信片"],
    ["熄灯之后","小船都进港了。我想再亮一会儿。\n还有个散步的人，喜欢在人少时回家。","老灯塔的值夜记录"],
    ["一张船票","去时我独自上船，回来带了一只狗。\n它没有票，倒比我更懂得听汽笛。","票根上有一排小小的牙印"],
    ["钟声慢半拍","我在这边敲，你在山下听。\n只要敲得够久，总有一声会赶上你。","两种笔迹写在同一行上"],
    ["第一场雪","今年的第一场雪落在我的信上。\n等你拆开，兴许只剩下一个小圆圈。","右下角有一圈浅浅的水渍"]
]
const INKS=[
    ["晨邮","战斗开始时额外获得一格 BP",3],
    ["月航","使用非治疗的法术后回复 3 MP",6],
    ["返照","攻击处于破防状态的敌人，伤害增加 15%",9],
    ["归巢","每场战斗首次低于半血时回复 25% 生命",12]
]
const DEST={
    "ten_song0":["Main","短琴手木扣",Vector3(-22.52,0,-7.53)],
    "ten_song1":["ForestTrail","吹笛人蒲苗",Vector3(19,0,0)],
    "ten_song2":["Windward","竖琴师弦月",Vector3(4,0,7)],
    "ten_song3":["Tidevault","弦琴师苍叔",Vector3(-22,0,9)],
    "ten_song4":["Harbor","鼓手焰",Vector3(-17,0,3)],
    "ten_song5":["Ridge","摇铃人铃莓",Vector3(15,0,24)],
    "ten_air0":["Main","麦浪",Vector3(20.81,0,-4)],
    "ten_air1":["ForestTrail","桥下水声",Vector3(0,0,9.7)],
    "ten_air2":["Windward","星轨",Vector3(9,5.76,-31.67)],
    "ten_air3":["Tidevault","空谷回音",Vector3(18,2.8,23.89)],
    "ten_air4":["Harbor","灯塔潮汐",Vector3(18.42,5.77,25.65)],
    "ten_air5":["Ridge","冰下游鱼",Vector3(7.52,0,5.83)],
    "ten_stage":["Harbor","湖岸琴台",Vector3(-1,0,25)],
    "ten_folio":["Main","无址书库",Vector3(14.19,0,11.76)],
    "ten_scribe":["Main","邮差笺禾",Vector3(-3.24,0,4.92)],
    "ten_paws":["Main","小桃",Vector3(-14.18,0,-4.4)],
    "ten_soot0":["Main","黑猫 · 面包香",Vector3(5.8,0,-0.3)],
    "ten_soot1":["Main","黑猫 · 木栅边",Vector3(-4.6,0,8.96)],
    "ten_soot2":["Main","黑猫 · 旧信堆",Vector3(-14.5,0,-2.1)],
    "ten_mail0":["Main","漂流信笺",Vector3(-29.1,0,9.4)],
    "ten_mail1":["Main","漂流信笺",Vector3(19.3,0,-16.8)],
    "ten_scout":["ForestTrail","砚青",Vector3(-6.87,0,-1.3)],
    "ten_reed":["ForestTrail","青栎",Vector3(12.65,0,-1.56)],
    "ten_lyre":["ForestTrail","雨铃庭",Vector3(-11.8,0,16.7)],
    "ten_mail2":["ForestTrail","漂流信笺",Vector3(-31,0,-13.7)],
    "ten_mail3":["ForestTrail","漂流信笺",Vector3(8.21,0,13.42)],
    "ten_arch":["ForestTrail","古树石拱门",Vector3(0,0,-16.9)],
    "ten_pilot":["Windward","栖风",Vector3(-8.14,0,7.62)],
    "ten_flock":["Windward","阿朔",Vector3(-2,0,9.4)],
    "ten_kite":["Windward","云笺渡",Vector3(-30.64,0,23.4)],
    "ten_tail":["Windward","纸鸢尾穗",Vector3(-28.6,3.52,13.2)],
    "ten_mail4":["Windward","漂流信笺",Vector3(-38,0,-14.42)],
    "ten_mail5":["Windward","漂流信笺",Vector3(34,0,7)],
    "ten_find_wind":["Windward","拾忆 · 先行者",Vector3(-32.81,0,-17.46)],
    "ten_diver":["Tidevault","采珠人澈",Vector3(-10.6,0,7.7)],
    "ten_glass":["Tidevault","磨镜师昙",Vector3(0.96,0,9.74)],
    "ten_lens":["Tidevault","潜月镜厅",Vector3(-12.11,0,-12.34)],
    "ten_mail6":["Tidevault","漂流信笺",Vector3(-33,0,11.5)],
    "ten_mail7":["Tidevault","漂流信笺",Vector3(19.6,0,-17.5)],
    "ten_find_tide":["Tidevault","拾忆 · 空舟",Vector3(-13.26,0,-6.19)],
    "ten_boat":["Harbor","修船匠芦婆",Vector3(-8.4,0,3.65)],
    "ten_cook":["Harbor","海盐的摊位",Vector3(4.92,0,-3.57)],
    "ten_mail8":["Harbor","漂流信笺",Vector3(7.25,0,24.48)],
    "ten_mail9":["Harbor","漂流信笺",Vector3(-26,0,-11.8)],
    "ten_rod":["Harbor","落日栈桥",Vector3(0,0,13.43)],
    "ten_warden":["Ridge","守钟人冬弦",Vector3(-5.9,0,-6.34)],
    "ten_nurse":["Ridge","北枝",Vector3(-3.7,0,19.34)],
    "ten_wing":["Ridge","夜航灯台",Vector3(-16,0,-23.2)],
    "ten_mail10":["Ridge","漂流信笺",Vector3(-13.2,0,24.82)],
    "ten_mail11":["Ridge","漂流信笺",Vector3(27.2,0,-25.2)],
    "ten_fox":["Ridge","雪岭 · 冰坡",Vector3(15.89,0,6.6)]
}

static func subject(key:String)->String:
    if key.begins_with("ten_mail"):return STAMPS[int(key.substr(8))][0]
    return DEST[key][1]

static func zone(key:String)->String:
    return DEST[key][0] if key in DEST else ""
