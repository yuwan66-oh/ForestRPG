"""Build the local, network-free Chapter 10 programme from the game itself.
Use --collect only on the delivery machine, after the matching PE probes.
"""
from __future__ import annotations
import argparse
import base64
import json
import re
from PIL import Image
from ten import runner
from ten_theater import TEMPLATE

ROOT=runner.ROOT
OUT=runner.RESULTS
STILLS=ROOT/'docs/screenshots/v10'
PE=ROOT.parent/'ForestRPG-Win64-10/evidence/mounted'

# Snapshot id, mounted game, frame id, accessible title.
GALLERY=[
    ('cover','ten_cover','cover0','森荫镇的第一只纸鸟'),
    ('postbox','ten_route','promise','笺禾的请求'),
    ('journal','ten_route','witness','三位见证人的邮印'),
    ('coal','ten_errands','coal','煤球一路跟到喷泉'),
    ('rain','ten_chambers','rains','雨铃庭 · 听见一场雨'),
    ('skiff','ten_steps','skiff2_flight','云笺渡 · 纸船踏风'),
    ('mirror','ten_chambers','moonbeam','潜月镜厅 · 一线月光'),
    ('album','ten_collect','album','纸上的第一场雪'),
    ('deck','ten_table','stampbook','十六种邮票的花纹'),
    ('board','ten_table','board','邮路棋 · 蓝窗与橙灯'),
    ('archive','ten_archive','unfold','无址书库的星空'),
    ('clock','ten_archive','stack2_flight','最后一阶书页'),
    ('musician','ten_ensemble','musician0','木扣与麦浪'),
    ('score','ten_ensemble','songbook','把六地写成一支曲'),
    ('concert','ten_ensemble','evening','黄昏里的湖岸琴台'),
    ('band','ten_ensemble','ensemble','风寄归帆 · 六人合奏'),
    ('flight','ten_ray','ray','夜航灯台的折夜'),
    ('dawn','ten_ray','ray_awakening','夜航鳐 · 晨昏交界'),
    ('break','ten_ray','ray_break','送达第三枚邮印'),
    ('little','ten_ray','little','身边有一尾小夜航'),
]
SCENES={
    'title':('第七封信','沿着屋顶飞来的纸鸟，会带来谁的消息？'),
    'letter':('喷泉旁的红邮筒','从镇中心向西南走到笺禾身边，按 E 翻开十年前的信。'),
    'pledge':('写下一句约定','选项里的承诺，会在旅程的最后被想起。'),
    'companion':('和煤球一起出门','用 L 翻开信册，换个方向走。有人在等你帮忙。'),
    'quay':('旧桨上的名字','去湖畔找芦婆。从三位见证人里挑一个先去拜访。'),
    'chess':('邮路棋','每人四手。让蓝色亮满每一扇窗，别忘了守住灯芯。'),
    'rain':('雨铃庭','提灯的脉冲唤醒三只铃铛。请重复它们刚才唱的那句话。'),
    'skiffs':('云笺渡','风声里有四艘看不见的船。从南向北，沿着桅杆的影子起跳。'),
    'mirrors':('潜月镜厅','让提灯的光沿着六面镜子走，一直走到月井。'),
    'archive':('无址书库','没有地址的信，就在书架上等人来找。'),
    'flight':('雪岭上的夜航','星光铺满灯台，折夜从深蓝的天空里游来。'),
    'meteor':('晨昏交界','让法术和敲击对上邮印。在最后一枚落下时，举起提灯。'),
    'birds':('纸鸟回家','读完那封信，回去看看来时的广场。'),
    'parts':('六地采风','树叶、水滴和雪下的鱼，都有自己的节拍。'),
    'music':('风寄归帆','在南岸开一场给船听的音乐会。往下翻，试着亲手指挥。')
}
PARTS=[('木扣','短琴','森荫镇的麦浪','#b3d589'),('蒲苗','竹笛','桥下的水滴','#7fdbcd'),
       ('弦月','竖琴','观星台的风','#efb0ce'),('苍叔','弦琴','空谷的回声','#9fbcf3'),
       ('焰','手鼓','灯塔下的潮汐','#ffb277'),('铃莓','雪铃','冰下的小鱼','#bbb9ff')]


def read(file):
    return json.loads(file.read_text('utf8'))


def save(file,data):
    file.write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n','utf8')


def collect():
    # An existing, different screenshot is never silently overwritten.
    source={}
    for name,suite,frame,_ in GALLERY:
        path=PE/(suite+'_render')/(frame+'.png')
        logs=(path.parent/'run.log').read_text('utf8')
        assert not runner.BAD.search(logs) and ' PASS' in logs
        with Image.open(path) as pic:
            assert pic.size==(1280,720)
            pic.verify()
        final=STILLS/(name+'.png')
        if final.exists() and runner.digest(final)!=runner.digest(path):
            raise FileExistsError(final)
        source[final]=path
    STILLS.mkdir(parents=True,exist_ok=True)
    proof={}
    for target,original in source.items():
        if not target.exists():target.write_bytes(original.read_bytes())
        proof[target.name]=dict(source=original.relative_to(PE).as_posix(),sha256=runner.digest(original))
        assert runner.digest(target)==proof[target.name]['sha256']
    save(OUT/'stills.json',proof)
    print('Unaltered game frames',len(proof))


def build(film):
    folder=OUT/film
    video=folder/'chapter.mp4'
    meta=read(folder/'proof.json')
    assert runner.digest(video)==meta['sha256'] and not meta['issues']
    clips=read(folder/'encoding.json')['clips']
    assert [clip['name'] for clip in clips]==list(SCENES)
    assert sum(clip['frames'] for clip in clips)==meta['frames']
    idx=[dict(start=row['at'],title=SCENES[row['name']][0],line=SCENES[row['name']][1]) for row in clips]
    photo=''
    for k,_,_,title in GALLERY:
        assert (STILLS/(k+'.png')).is_file()
        src='../../docs/screenshots/v10/'+k+'.png'
        photo+=f'<button class="still" type="button"><img loading="lazy" width="1280" height="720" src="{src}" alt="{title}"><span>{title}</span></button>\n'
    parts=''
    tracks=[]
    for n,(name,kind,site,color) in enumerate(PARTS):
        player=ROOT/f'assets/characters/folk/ten_song{n}.png'
        with Image.open(player) as art:assert art.size==(864,72)
        url='../../'+player.relative_to(ROOT).as_posix()
        parts+=f'<button type="button" class="part" aria-pressed="true" style="--tone:{color}"><i style="background-image:url({url})"></i><b>{kind} · {name}</b><small>{site}</small><span><em></em></span></button>\n'
        stem=ROOT/f'assets/audio/journey/ten_tune{n}.ogg'
        tracks.append(base64.b64encode(stem.read_bytes()).decode('ascii'))
    # Inline original Vorbis data lets Edge open the score from file:// with
    # no fetch(), web server, permission change or cross-origin exception.
    content=TEMPLATE.replace('@@VIDEO@@',video.relative_to(OUT).as_posix())
    content=content.replace('@@LENGTH@@',f"{int(meta['seconds'])//60}:{int(meta['seconds'])%60:02d}")
    content=content.replace('@@CLIPS@@',json.dumps(idx,ensure_ascii=False))
    content=content.replace('@@PARTS@@',parts).replace('@@GALLERY@@',photo)
    content=content.replace('@@STEMS@@',json.dumps(tracks,separators=(',',':')))
    assert '@@' not in content
    page=OUT/'showcase.html'
    page.write_text(content,encoding='utf8',newline='\n')
    save(OUT/'exhibition.json',dict(page=runner.digest(page),film=film,video=meta['sha256'],
        chapters=len(idx),stills=len(GALLERY),parts=len(PARTS),mix='music from the six game assets'))
    print(page, runner.digest(page))


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--collect',action='store_true')
    p.add_argument('--only-collect',action='store_true')
    p.add_argument('--film',default='chapter')
    o=p.parse_args()
    if not __debug__ or not re.fullmatch('[a-z0-9-]+',o.film):
        p.error('Use a lowercase take name and enable assertions')
    if o.collect or o.only_collect:collect()
    if not o.only_collect:build(o.film)

if __name__=='__main__':main()
