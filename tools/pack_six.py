"""Isolated Windows build. The original project, the 5H vendor kit and its release stay read-only."""
from __future__ import annotations
import hashlib, io, json, os, re, shutil, struct, subprocess, sys, zipfile
from pathlib import Path
from PIL import Image
from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

SRC=Path(__file__).resolve().parents[1]
DEST=SRC.parent/'ForestRPG-Win64-6'
OLD=SRC.parent/'ForestRPG-Win64-5H'
VENDOR=OLD/'work/vendor'
WORK=DEST/'work'
BASE=DEST/'evidence'
STAGE=WORK/'stage'
BUILD=WORK/'build'
DELIVERY=DEST/'release'
GAME='提灯旅人.exe'
PACKAGE='提灯旅人 6'
TITLE='提灯旅人 · 风与潮的回声'
ZIP_NAME='Lantern-Traveler-6-Windows-x64.zip'
GODOT=Path(os.environ.get('GODOT_CONSOLE',r'D:\Godot\Godot_v4.7.2-stable_win64_console.exe'))
def digest(f):
    with Path(f).open('rb') as h:return hashlib.file_digest(h,'sha256').hexdigest()
def put(path,body):
    path.parent.mkdir(exist_ok=True,parents=True)
    path.write_text(body.rstrip()+'\n',encoding='utf8',newline='\n')
def report(file,obj):
    put(BASE/file,json.dumps(obj,ensure_ascii=False,indent=2))
def inputs():
    table=json.loads((OLD/'evidence/sources.json').read_text('utf8'))
    for f,d in table.items():assert digest(VENDOR/f)==d['sha256'],f
    templates=json.loads((OLD/'evidence/template.json').read_text('utf8'))
    for f,sha in templates['files'].items():assert digest(VENDOR/f)==sha,f
    report('provenance.json',dict(templates=templates,sources=table))
def files():
    yield SRC/'project.godot'
    yield SRC/'main.tscn'
    for top in ['assets','scripts','scenes']:
        for f in sorted((SRC/top).rglob('*')):
            if f.is_file() and 'raw' not in f.relative_to(SRC).parts:
                assert f.suffix in {'.png','.tres','.glb','.ogg','.wav','.import','.gd','.gdshader','.tscn','.uid'}
                yield f
def stage():
    for folder in [BASE,WORK,STAGE,BUILD]:folder.mkdir(exist_ok=True,parents=True)
    inputs()
    doc={}
    for f in files():
        rel=f.relative_to(SRC)
        target=STAGE/rel
        target.parent.mkdir(parents=True,exist_ok=True)
        if not target.is_file() or digest(target)!=digest(f):shutil.copy2(f,target)
        doc[rel.as_posix()]=digest(f)
    report('runtime.json',doc)
    print('Runtime files',len(doc),flush=True)
    project=STAGE/'project.godot'
    cfg=project.read_text('utf8')
    assert cfg.count('config/name="ForestRPG"')==1
    put(project,cfg.replace('config/name="ForestRPG"',f'''config/name="{TITLE}"
config/version="6.0"
config/use_custom_user_dir=true
config/custom_user_dir_name="LanternTraveler6"
config/icon="res://assets/ui/lamp.png"
boot_splash/image="res://assets/ui/lamp.png"
boot_splash/fullsize=false
boot_splash/use_filter=false
boot_splash/bg_color=Color(0.035,0.082,0.094,1)'''))
    # A 5H save has no height. The v1 loader checks the real support surface.
    # Copy once, keeping the old slot and its backup outside our write path.
    path=STAGE/'scripts/score.gd'
    cfg=path.read_text('utf8')
    assert cfg.count('    load_options()')==1
    put(path,cfg.replace('    load_options()', '''    if not testing and OS.has_feature("windows"):inherit_adventure()
    load_options()''')+'''
func inherit_adventure():
    var root=OS.get_environment("APPDATA")
    if root.is_empty() or not root.is_absolute_path():return
    var previous=root.path_join("LanternTraveler")
    var profile="lantern_trip_v1.cfg"
    for file in [profile,profile+".bak","lantern_options.cfg"]:
        var before=previous.path_join(file)
        var after=ProjectSettings.globalize_path("user://"+file)
        if not FileAccess.file_exists(before) or FileAccess.file_exists(after):continue
        if file==profile+".bak" and FileAccess.file_exists("user://"+profile):continue
        var cfg=ConfigFile.new()
        if cfg.load(before)!=OK:continue
        if file.begins_with(profile) and cfg.get_value("adventure","version",0)!=1:continue
        DirAccess.copy_absolute(before,after)
''')
    for file,labels in [('ui/ink',{'ui':'SANS','serif':'SERIF','brush':'SERIF','num':'SANS'}),
                        ('battle/hud',{'font':'SANS','display':'SERIF','number':'SANS'}),('travel',{'font':'SANS'})]:
        target=STAGE/('scripts/'+file+'.gd')
        edits=[]
        for line in target.read_text('utf8').splitlines():
            if 'SystemFont.new()' in line:
                key=line.strip().split()[1].split('=')[0]
                line=('    ' if line.startswith('    ') else '')+'var '+key+': Font'
            elif '.font_names' in line:
                key=line.strip().split('.')[0]
                names=line.split('=',1)[1].strip()
                line=f'    {key}=LocalFonts.pick({names}, LocalFonts.{labels[key]}, {700 if key=="number" else 400})'
            elif 'number.font_weight=700' in line:continue
            edits.append(line)
        edits.insert(1,'const LocalFonts=preload("res://scripts/local_fonts.gd")')
        assert sum('LocalFonts.pick(' in line for line in edits)==len(labels)
        put(target,'\n'.join(edits))
    put(STAGE/'scripts/local_fonts.gd','''extends RefCounted
const SANS="res://assets/type/sans.ttf"
const SERIF="res://assets/type/serif.ttf"
static func pick(names:PackedStringArray,file:String,weight:int)->Font:
    var bundled:FontFile=load(file)
    if "--bundled-fonts" in OS.get_cmdline_user_args():return bundled
    var native=SystemFont.new()
    native.font_names=names
    native.font_weight=weight
    native.fallbacks=[bundled]
    return native
''')
    assert not (STAGE/'assets/raw').exists()
    assert not (STAGE/'checks').exists()
    for f in (STAGE/'assets').rglob('*'):
        if f.is_file() and f.parent.name!='type':assert f.relative_to(STAGE).as_posix() in doc,f
    fonts()
    preset()

def fonts():
    glyphs=set(TITLE)|{chr(i) for i in range(32,127)}
    for pat in ['*.gd','*.tres','*.tscn','*.godot']:
        for f in STAGE.rglob(pat):
            if f.is_file() and '.godot' not in f.parts:glyphs.update(f.read_text('utf8'))
    needed=''.join(sorted(c for c in glyphs if ord(c)>=32 and c!='\ufeff'))
    sizes={}
    for family,weight in [('Sans',435),('Serif',550)]:
        font=TTFont(VENDOR/('Noto'+family+'SC.ttf'),recalcTimestamp=False)
        missing=set(needed)-{chr(c) for c in font.getBestCmap()}
        assert not missing,(family,missing)
        op=subset.Options()
        op.name_IDs=['*']
        op.name_languages=['*']
        op.layout_features=['*']
        op.notdef_outline=True
        op.recalc_timestamp=False
        tool=subset.Subsetter(options=op)
        tool.populate(text=needed)
        tool.subset(font)
        font=instantiateVariableFont(font,{'wght':weight},inplace=True)
        name='Lantern Traveler '+family
        ps='LanternTraveler'+family
        rename={1:name,2:'Regular',3:ps+'-6',4:name,6:ps,16:name,17:'Regular',25:ps}
        for rec in font['name'].names:
            if rec.nameID in rename:rec.string=rename[rec.nameID].encode(rec.getEncoding())
        font['head'].modified=font['head'].created
        dest=STAGE/'assets/type'/(family.lower()+'.ttf')
        dest.parent.mkdir(exist_ok=True)
        font.save(dest)
        probe=TTFont(dest,lazy=True)
        assert not any(ord(c) not in probe.getBestCmap() for c in needed)
        assert 'fvar' not in probe
        sizes[family]=dict(sha256=digest(dest),size=dest.stat().st_size,weight=weight,missing=[])
        probe.close()
    report('fonts.json',dict(required=needed,codepoints=len(needed),han=sum('\u4e00'<=c<='\u9fff' for c in needed),faces=sizes))
    print('Portable fonts',len(needed),flush=True)

def preset():
    lamp=Image.open(STAGE/'assets/ui/lamp.png').convert('RGBA')
    scales=[16,24,32,48,64,128,256]
    ico=struct.pack('<HHH',0,1,len(scales))
    payload=b''
    for n in scales:
        b=io.BytesIO()
        lamp.resize((n,n),Image.Resampling.NEAREST).save(b,format='PNG')
        ico+=struct.pack('<BBBBHHII',n%256,n%256,0,0,1,32,b.tell(),6+16*len(scales)+len(payload))
        payload+=b.getvalue()
    icon=WORK/'lantern.ico'
    icon.write_bytes(ico+payload)
    template=VENDOR/'windows_release_x86_64.exe'
    put(STAGE/'export_presets.cfg',f'''[preset.0]
name="Windows x64"
platform="Windows Desktop"
runnable=true
advanced_options=true
dedicated_server=false
custom_features=""
export_filter="all_resources"
include_filter=""
exclude_filter=""
export_path="../build/{GAME}"
patches=PackedStringArray()
encrypt_pck=false
encrypt_directory=false
script_export_mode=2

[preset.0.options]
custom_template/debug=""
custom_template/release="{template.as_posix()}"
debug/export_console_wrapper=0
binary_format/embed_pck=true
binary_format/architecture="x86_64"
texture_format/s3tc_bptc=true
texture_format/etc2_astc=false
codesign/enable=false
application/modify_resources=true
application/icon="{icon.as_posix()}"
application/console_wrapper_icon=""
application/icon_interpolation=0
application/file_version="0.6.0.0"
application/product_version="0.6.0.0"
application/company_name=""
application/product_name="{TITLE}"
application/file_description="提灯旅人 6"
application/copyright=""
application/trademarks=""
application/export_angle=0
application/export_d3d12=0''')

def child(home):
    home.mkdir(parents=True,exist_ok=True)
    return dict(os.environ, APPDATA=str(home), LOCALAPPDATA=str(home/'Local'))
def console(label,args,cwd=STAGE):
    path=BASE/(label+'.log')
    with path.open('wb') as h:
        rc=subprocess.run([str(GODOT),'--headless','--path',str(cwd)]+list(map(str,args)),cwd=cwd,env=child(WORK/'export_profile'),
            stdout=h,stderr=subprocess.STDOUT,timeout=450,creationflags=subprocess.CREATE_NO_WINDOW).returncode
    body=path.read_text('utf8',errors='replace')
    bad=re.search('ERROR:|SCRIPT ERROR|WARNING:|FAILED|leaked at exit',body)
    if rc or bad:
        print(body[bad.start()-50:bad.start()+850] if bad else body[-1200:])
        raise RuntimeError(label,rc)
    print(label,'PASS')
def build():
    stage()
    console('scan',['--import'])
    for f in (STAGE/'assets/type').glob('*.ttf.import'):
        put(f,f.read_text('utf8').replace('allow_system_fallback=true','allow_system_fallback=false'))
    assert len(list((STAGE/'assets/type').glob('*.ttf.import')))==2
    console('reimport',['--import'])
    console('export',['--export-release','Windows x64',BUILD/GAME])
    pe=BUILD/GAME
    assert pe.is_file() and pe.stat().st_size>105000000
    with pe.open('rb') as f:
        assert f.read(2)==b'MZ'
        f.seek(0x3c)
        f.seek(struct.unpack('<I',f.read(4))[0])
        assert f.read(6)==b'PE\x00\x00\x64\x86'
        f.seek(-4,2)
        assert f.read()==b'GDPC'
    assert not list(BUILD.glob('*.pck'))
    print('Standalone',pe,pe.stat().st_size,digest(pe))

def package():
    delivery=DELIVERY/PACKAGE
    terms=delivery/'许可说明'
    terms.mkdir(parents=True,exist_ok=True)
    for f in ['Godot-COPYRIGHT.txt','Godot-LICENSE.txt','NotoSansSC-OFL.txt','NotoSerifSC-OFL.txt']:
        shutil.copy2(VENDOR/f,terms/f)
    info=OLD/'release/提灯旅人 5H/许可说明/字体及来源.txt'
    put(terms/info.name,info.read_text('utf8').replace('5H','6.0'))
    put(delivery/'游玩说明.txt',r"""提灯旅人   ·   风与潮的回声     6.0   /   Windows x64

完整解压后，双击「提灯旅人.exe」。无需联网或安装编辑器。
默认使用 Forward+ 光照与景深。若帧率偏低，在标题页或行囊中把画质调为标准。
窗口以 1280 × 720 为基准，建议使用支持 Vulkan 的图形设备和最新的显卡驱动。

第一次出发
选择「开始冒险」。先与喷泉西侧的村长交谈，也可直接按 M 查看世界手记。
沿镇东去微风高地，点燃三盏风灯再找北方的观星台。继续向东可进苍苔秘谷。
镇西能去荧光林道。在林道东侧跳石过溪，往东也能到秘谷。北侧石拱门通往鹿神。
回到镇上，把西果园的落果和东麦田的金穗麦送进面包店，能做出蜂蜜果包。

操作
方向键或 WASD 移动。按住 Shift 奔跑，空格起跳。移动中可以转向或松键调整落点。
脚下金色圆圈指示落脚位置。红圈提示深水或落差，坠落后会回到最近的安全处。
E 互动、翻页和拾取。Tab 或 Esc 打开行囊、使用道具或保存并回标题。
M 查看地图，左右切换地区，上下选点，E 标记或取消。可使用鼠标点选。
C 查看风铃连跳路线。站在起点金圈上按 C，在首次起跳时开始计时。再次按 C 退出。
V 拉远观景并隐藏界面，按 P 保存干净的实机照片。再次按 V 返回通常视角。
靠近路标、篝火或开启后的星盘按 R 传送。长按退格键 1.24 秒可回到本区路标。

战斗
数字 1 至 4 选择技能，E 增压，I 选道具，满 5 点 BP 按 Q 发动圣辉斩，F 切换战斗速度。
击中弱点可削减护盾。破防后把最强的一击留给下一回合。小心半血后的蓄力。
通关后重返村长处获取称号。独立试炼保留原冒险进度。

存档与相册
把 %APPDATA%\LanternTraveler6 粘贴进资源管理器地址栏即可打开存档目录。
冒险进度在 lantern_trip_v1.cfg，上一份在同名 .bak，照片在 views 子目录。
过图、收集、对话后会自动保存。离开前建议落到安全地面，通过行囊返回标题。
若本机已有 5H 独立版记录，初次运行会在缺少记录时复制兼容的存档和设置。
原来的 %APPDATA%\LanternTraveler 保持独立。标题有存档时，选择「继续旅程」。
若旧站位已建起新平台，会自动站到顶面或附近安全处，不会改写 5H 的文件。
如本机中文字体显示异常，可用命令启动「提灯旅人.exe -- --bundled-fonts」使用内置字体。

引擎和字形的来源及许可请见随附的「许可说明」目录。""")
    shutil.copy2(BUILD/GAME,delivery/GAME)
    target=DELIVERY/ZIP_NAME
    sources=[p for p in sorted(delivery.rglob('*')) if p.is_file()]
    assert len(sources)==7 and all(p.suffix in ['.txt','.exe'] for p in sources)
    with zipfile.ZipFile(target,'w',zipfile.ZIP_DEFLATED,compresslevel=8) as arc:
        for p in sources:arc.write(p,p.relative_to(DELIVERY).as_posix())
    with zipfile.ZipFile(target) as arc:
        assert arc.testzip() is None
        for f in arc.namelist():
            assert Path(f).parts[0]==PACKAGE and '..' not in Path(f).parts
        arc.extractall(WORK/'独立试玩')
    unpacked=WORK/'独立试玩'/PACKAGE
    for p in sources:assert digest(p)==digest(unpacked/p.relative_to(delivery))
    report('package.json',dict(zip=target.name,bytes=target.stat().st_size,zip_sha=digest(target),sha256=digest(delivery/GAME),
        unpacked={p.relative_to(delivery).as_posix():digest(p) for p in sources},unsigned=True,architecture='x86_64'))
    put(DELIVERY/'SHA256SUMS.txt',''.join(digest(p)+'  '+p.relative_to(DELIVERY).as_posix()+'\n' for p in [target]+sources))
    print(target,target.stat().st_size,digest(target))
if __name__=='__main__':
    if '--zip' in sys.argv:package()
    elif '--stage' in sys.argv:stage()
    else:build()
