"""Curate unmodified game captures. Requires seven_trek (display run named
panorama) and the unpacked Windows pack's graphical regression probes."""
from pathlib import Path
import hashlib
import json
import shutil
import zipfile
from PIL import Image

ROOT=Path(__file__).resolve().parents[1]
BUNDLE=ROOT.parent/'ForestRPG-Win64-7'
CAPTURES=BUNDLE/'evidence/mounted'
HERE=ROOT/'checks/seven'
DOCS=ROOT/'docs/screenshots/v7'
ALBUM=HERE/'Lantern-Traveler-7-Screenshots.zip'
# Slug, player-facing title, source case and capture name.
SELECTION=[
    ('harbor','琥珀湖畔','maps','harbor_pan'),
    ('bridge','踏星渡水','pulse','Harbor_pulse_flight'),
    ('fishing','落日栈桥','fishing','reel_Harbor'),
    ('journal','九鱼一古物','fishing','collection'),
    ('shop','艾露的集市','fishing','shop'),
    ('gear','双槽装配','panorama','moon_amber'),
    ('ambush','提灯先手','hunt','dazed_Harbor'),
    ('ridge','霜星雪岭','maps','tower'),
    ('ice','碎星冰眼','fishing','reel_Ridge'),
    ('inn','雪松驿站','panorama','hearth'),
    ('clock','西钟岁暮','pulse','west_bell'),
    ('owl','霜冠古鸮','owl','owl_midnight'),
    ('relay','苍林连战','relay','relay_pick'),
    ('atlas','六地足迹','panorama','six_lands'),
    ('regatta','归帆灯会','night','tower_show')]
BONUS=[
    ('title','苍林之歌','panorama','departure'),
    ('tower','灯塔远望','maps','lighthouse'),
    ('keeper','守灯人的小屋','maps','watchroom'),
    ('catch','日冕龙鱼','panorama','caught_Harbor'),
    ('glide','冰上飞驰','maps','glide'),
    ('fox','霜尾雪狐','hunt','battle_Ridge'),
    ('ghost','云上星阶','pulse','Ridge_bridge1_flight'),
    ('guardian','古钟重鸣','owl','guardian'),
    ('toll','寒潮预警','owl','owl_warning'),
    ('summon','霜羽星阵','owl','owl_spell'),
    ('break','霜冠破碎','owl','owl_break'),
    ('midnight','古鸮觉醒','owl','owl_awakening'),
    ('parry','守灯反击','owl','owl_riposte'),
    ('lily','莲灯随水','night','lit_2'),
    ('night','灯会夜钓','night','blue_rod')]

def digest(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()

def collect():
    assert (ROOT/'docs/screenshots/.gdignore').is_file()
    DOCS.mkdir(exist_ok=True)
    records=[]
    with zipfile.ZipFile(ALBUM,'w',zipfile.ZIP_STORED) as z:
        for i,entry in enumerate(SELECTION+BONUS,1):
            key,name,folder,frame=entry
            case=HERE/'panorama' if folder=='panorama' else CAPTURES/('seven_'+folder+'_render')
            p=case/(frame+'.png')
            with Image.open(p) as image:
                assert image.size==(1280,720) and image.format=='PNG'
                image.verify()
            if entry in SELECTION:
                shutil.copy2(p,DOCS/p.with_stem(key).name)
                assert digest(p)==digest(DOCS/(key+'.png'))
            inner='提灯旅人 7 · 实机截图/%02d-%s.png'%(i,name)
            z.write(p,inner)
            records.append(dict(name=name,src=folder+'/'+p.name,filename=inner,size=p.stat().st_size,sha256=digest(p)))
    assert len(set(r['sha256'] for r in records))==len(records)
    with zipfile.ZipFile(ALBUM) as z:
        assert len(z.namelist())==len(records) and z.testzip() is None
        for rec in records:
            assert rec['sha256']==hashlib.sha256(z.read(rec['filename'])).hexdigest()
    result=dict(archive=ALBUM.name,count=len(records),sha256=digest(ALBUM),captures=records)
    (HERE/'screens.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n','utf8')
    print(len(SELECTION),'in docs and',len(records),'distinct full-resolution frames in',ALBUM.name,ALBUM.stat().st_size)

if __name__=='__main__':collect()
