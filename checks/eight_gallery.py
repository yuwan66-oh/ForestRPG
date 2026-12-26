"""Curate the release screenshots, keeping the bytes produced by Godot.
Sources are the full campaign and --bundled-fonts runs of the mounted PE.
"""
from pathlib import Path
import hashlib
import json
import shutil
import zipfile
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
PACK = ROOT.parent/'ForestRPG-Win64-8/evidence/mounted'
HERE = ROOT/'checks/eight'
DOCS = ROOT/'docs/screenshots/v8'
ALBUM = HERE/'Lantern-Traveler-8-Screenshots.zip'
SELECTION = [
    ('awakening','星之冕 · 星冠鹿神','journey','tower_4_phase'),
    ('promotion','第一颗星 · Lv.2','journey','first_victory'),
    ('talents','三系天赋 · 星辉重铸','tree','talent_tree'),
    ('foundry','南河桥头的炉火','bank','bank_smith'),
    ('legend','传说 · 苍林拂晓杖','journey','plan_0_5'),
    ('compare','旅装属性对比','forge','compare'),
    ('bestiary','六境猎记 · 苍苔秘谷','hunts','log_Tidevault'),
    ('overland','守望精英 · 雪冕狐王','hunts','guardian_Ridge'),
    ('crab','琥珀湖畔 · 珀壳王蟹','hunts','elite_Harbor'),
    ('prowess','战技与破盾预估','skills','spells'),
    ('gate','森荫西桥 · 星盘','tower','astral_gate'),
    ('grades','星穹深渊 · 四层守关者','tower','tower_open'),
    ('dual','晨曦与秘术双修','journey','route_stars_0'),
    ('clock','雪之钟 · 古鸮子夜','journey','tower_3_aurora'),
    ('sigils','月之镜 · 月蚀羽蛾','journey','tower_2_phase'),
    ('record','星穹守灯人 · 十七回合','journey','journey_best'),
]
BONUS = [
    ('intro','从森荫镇出发','guides','title8'),
    ('pack','冒险行囊','guides','bag8'),
    ('catalog','十一种素材与产地','guides','sources8'),
    ('mine','高地的矿脉','forge','ore_Windward'),
    ('points','旅者之心','journey','route_stars_12'),
    ('oracle','星穹守灯袍','journey','plan_1_5'),
    ('reset','炉火旁的免费洗点','tree','respec'),
    ('recall','路标旁敲响引怪铃','hunts','recall'),
    ('field','森荫镇 · 赤穗侯爵','hunts','guardian_Main'),
    ('trail','荧光林道 · 夜萤蜂后','hunts','elite_ForestTrail'),
    ('flight','微风高地 · 晴空剑卫','hunts','elite_Windward'),
    ('pin','琥珀湖畔 · 追踪猎物','hunts','guardian_Harbor'),
    ('moon','苍苔秘谷 · 月影灵狐','hunts','elite_Tidevault'),
    ('storm','霜星雪岭 · 封山寒狱','hunts','forecast_Ridge'),
    ('forge','霜星钟鸣杖','journey','plan_0_4'),
    ('lesson','初见星陨连击','skills','meteor'),
    ('magic','极光星爆','skills','starburst'),
    ('embers','第一夜的烟花','journey','fest_26'),
    ('duel','风之槛 · 守门剑卫','journey','tower_1'),
    ('summit','试炼通关','journey','tower_4_receipt'),
]

def digest(p):
    with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()

def source(folder, frame):
    d = HERE/'m6_render' if folder=='journey' else PACK/('eight_'+folder+'_render')
    return d/(frame+'.png')

def collect():
    records=[]
    DOCS.mkdir(parents=True,exist_ok=True)
    shots=SELECTION+BONUS
    assert len({item[0] for item in shots})==len(shots)
    for key,title,group,frame in shots:
        with Image.open(source(group,frame)) as im:
            assert im.format=='PNG' and im.size==(1280,720)
            im.verify()
    with zipfile.ZipFile(ALBUM,'w',zipfile.ZIP_STORED) as bundle:
        for i,(key,title,group,frame) in enumerate(shots,1):
            src=source(group,frame)
            name=f'提灯旅人 8 · 星穹与炉火/{i:02}-{title}.png'
            if i<=len(SELECTION):
                dest=DOCS/(key+'.png')
                shutil.copy2(src,dest)
                assert digest(src)==digest(dest)
            bundle.write(src,name)
            records.append(dict(title=title,slug=key,src=src.relative_to(ROOT.parent).as_posix(),
                                filename=name,size=src.stat().st_size,sha256=digest(src)))
    assert len({r['sha256'] for r in records})==len(shots)
    with zipfile.ZipFile(ALBUM) as bundle:
        assert bundle.testzip() is None and len(bundle.namelist())==len(shots)
        for rec in records:
            assert hashlib.sha256(bundle.read(rec['filename'])).hexdigest()==rec['sha256']
    data=dict(archive=ALBUM.name,count=len(shots),sha256=digest(ALBUM),captures=records)
    (HERE/'screens.json').write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n','utf8')
    print(len(SELECTION),'in docs and',len(shots),'different full-size captures in',ALBUM.name,ALBUM.stat().st_size)

if __name__=='__main__':collect()
