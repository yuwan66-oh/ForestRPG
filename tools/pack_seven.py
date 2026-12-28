"""Isolated Windows build. Set LANTERN_VENDOR to a folder matching tools/windows_seven.json."""
from __future__ import annotations
import hashlib, io, json, os, re, shutil, struct, subprocess, sys, zipfile
from pathlib import Path
from PIL import Image
from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

SRC=Path(__file__).resolve().parents[1]
OLD=SRC.parent/'ForestRPG-Win64-5H'
VENDOR=Path(os.environ.get("LANTERN_VENDOR", OLD/'work/vendor')).resolve()
def target(version, candidate=''):
    """Select the build before importing any ZIP or native test helpers."""
    global VERSION, SCHEMA, PROFILE, DEST, WORK, BASE, STAGE, BUILD, DELIVERY, PACKAGE, GAME, TITLE, ZIP_NAME, GUIDE
    if version not in (7, 8, 9, 10) or (version>=8 and 'check_pack_seven' in sys.modules):
        raise ValueError('Choose one release target before loading probes')
    VERSION=version
    SCHEMA={7:2, 8:3, 9:4, 10:4}[version]
    PROFILE=f'LanternTraveler{version}'
    DEST=SRC.parent/f'ForestRPG-Win64-{version}'
    # A named candidate gets its own stage, profiles, evidence and release.
    # It must never alter the currently playable build during validation.
    home=DEST
    if candidate:
        if not re.fullmatch('[a-z][a-z0-9_-]{0,20}',candidate):
            raise ValueError('Choose a short lowercase build name')
        home=DEST/'candidates'/candidate
        if home.resolve()!=home or re.fullmatch('con|prn|aux|nul|(?:com|lpt)[1-9]',candidate):
            raise ValueError('Expected a plain candidate directory')
    WORK=home/'work'
    BASE=home/'evidence'
    STAGE=WORK/'stage'
    BUILD=WORK/'build'
    DELIVERY=home/'release'
    PACKAGE=f'提灯旅人 {version}'
    GAME=PACKAGE+'.exe'
    TITLE='提灯旅人 · '+{7:'晚潮与霜钟',8:'星穹与炉火',9:'山海同途',10:'第七封信'}[version]
    ZIP_NAME=f'Lantern-Traveler-{version}-Windows-x64.zip'
    GUIDE=SRC/'tools'/{7:'windows_guide.txt',8:'windows_eight.txt',9:'windows_nine.txt',10:'windows_ten.txt'}[version]

target(7)
GODOT=Path(os.environ.get('GODOT_CONSOLE',r'D:\Godot\Godot_v4.7.2-stable_win64_console.exe'))
def digest(f):
    with Path(f).open('rb') as h:return hashlib.file_digest(h,'sha256').hexdigest()
def put(path,body):
    path.parent.mkdir(exist_ok=True,parents=True)
    path.write_text(body.rstrip()+'\n',encoding='utf8',newline='\n')
def report(file,obj):
    put(BASE/file,json.dumps(obj,ensure_ascii=False,indent=2))
def inputs():
    manifest=json.loads((SRC/'tools/windows_seven.json').read_text('utf8'))
    table=manifest['sources']
    for f,d in table.items():assert digest(VENDOR/f)==d['sha256'],f
    templates=manifest['templates']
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
    if VERSION<10 and (SRC/'scripts/post/roads.gd').exists():
        raise RuntimeError('Use windows_ten.py on this branch. Build older releases from their own branches.')
    if VERSION<9 and (SRC/'scenes/overworld.tscn').exists():
        raise RuntimeError('Use windows_nine.py on this branch. Build older releases from their own branches.')
    for folder in [BASE,WORK,STAGE,BUILD]:folder.mkdir(exist_ok=True,parents=True)
    if VERSION==7 and (SRC/'scripts/growth/progression.gd').exists():
        raise RuntimeError('Use windows_eight.py for this checkout. Build v7 from feat/stage-7.')
    inputs()
    print('Godot',GODOT,'->',DEST)
    version=subprocess.check_output([str(GODOT),'--version'],creationflags=subprocess.CREATE_NO_WINDOW).decode('utf8').strip()
    assert version.startswith('4.7.2.stable.'),version
    assert DEST.resolve()==DEST and all(p.resolve()==p for p in (BUILD,WORK,STAGE,BASE,DELIVERY))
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
config/version="{VERSION}.0"
config/use_custom_user_dir=true
config/custom_user_dir_name="{PROFILE}"
config/icon="res://assets/ui/lamp.png"
boot_splash/image="res://assets/ui/lamp.png"
boot_splash/fullsize=false
boot_splash/use_filter=false
boot_splash/bg_color=Color(0.035,0.082,0.094,1)'''))
    # Only an empty profile can adopt a previous build. Use the game validator
    # for both the primary slot and backup, newest compatible build first.
    for key,anchor,hook in [
        ('score','    load_options()','    if not testing:inherit_options()'),
        ('journey','    if not read_trip(PROFILE) and read_trip(PROFILE+".bak"):','    if inherit_journey():return')]:
        path=STAGE/('scripts/'+key+'.gd')
        cfg=path.read_text('utf8')
        assert cfg.count(anchor)==1
        src=(SRC/'tools'/('inherit_'+key+'.gdinc')).read_text('utf8')
        if VERSION>=8:
            previous='["LanternTraveler6","LanternTraveler"]'
            assert src.count(previous)==1
            ancestors=[f'LanternTraveler{i}' for i in range(VERSION-1,5,-1)] + ['LanternTraveler']
            src=src.replace(previous,json.dumps(ancestors,separators=(',',':')))
        put(path,cfg.replace(anchor,hook+'\n'+anchor)+'\n'+src)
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
        rename={1:name,2:'Regular',3:ps+f'-{VERSION}',4:name,6:ps,16:name,17:'Regular',25:ps}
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
application/file_version="{VERSION}.0.0.0"
application/product_version="{VERSION}.0.0.0"
application/company_name=""
application/product_name="{TITLE}"
application/file_description="{PACKAGE}"
application/copyright=""
application/trademarks=""
application/export_angle=0
application/export_d3d12=0''')

def child(home):
    home.mkdir(parents=True,exist_ok=True)
    return dict(os.environ, APPDATA=str(home), LOCALAPPDATA=str(home/'Local'))
def console(label,args):
    cwd=STAGE
    assert cwd.parent==WORK and DEST.name.endswith('-'+str(VERSION))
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
def compiled_pixels(root):
    """Inspect the 4.7.2 caches, including sidecars rewritten during GLB extraction."""
    image_root=root/'assets'
    rows={}
    for sidecar in sorted(image_root.rglob('*.png.import')):
        rel=sidecar.relative_to(root)
        source=SRC/rel
        text=sidecar.read_text('utf8')
        if text!=source.read_text('utf8') or 'mipmaps/generate=false' not in text or 'compress/mode=0' not in text:
            raise ValueError(f'Unexpected pixel import settings: {rel}')
        path=re.search(r'^path="res://(\.godot/imported/[^/"]+\.ctex)"$',text,re.M)
        if not path:raise ValueError(f'No pixel payload: {rel}')
        payload=root/path[1]
        with payload.open('rb') as fp:
            header=fp.read(72)
        signature,version,w,h=struct.unpack_from('<4sIII',header)
        if signature!=b'GST2' or version!=1:raise ValueError(f'Unexpected Godot format: {payload}')
        with Image.open(sidecar.with_suffix('')) as original:
            if (w,h)!=original.size:raise ValueError(f'Resized texture: {rel}')
        live,levels=struct.unpack_from('<I4xI',header,36)
        lossless=(live==2 and header[64:72]==b'WEBPVP8L') or (live==1 and header[57:60]==b'PNG')
        if levels or not lossless:raise ValueError(f'Bad pixel data: {rel}, {levels} mip levels, lossless {lossless}')
        if sidecar.name=='nine_land_IXEarth.png.import':
            # Compare the actual continent inside the cache to its RGB source.
            with Image.open(sidecar.with_suffix('')) as original, Image.open(io.BytesIO(payload.read_bytes()[56:])) as cached:
                pixels=original.convert('RGB').tobytes()
                if pixels!=cached.convert('RGB').tobytes():raise ValueError('Changed continent pixels')
                if hashlib.md5(pixels,usedforsecurity=False).hexdigest() not in text:
                    raise ValueError('Stale GLB image generator data')
        rows[rel.as_posix()]=digest(payload)
    if len(rows)<805 or not any(p.endswith('/nine_land_IXEarth.png.import') for p in rows):
        raise ValueError('Incomplete Chapter 10 textures')
    return rows


def build():
    stage()
    console('scan',['--import'])
    for f in (STAGE/'assets/type').glob('*.ttf.import'):
        put(f,f.read_text('utf8').replace('allow_system_fallback=true','allow_system_fallback=false'))
    assert len(list((STAGE/'assets/type').glob('*.ttf.import')))==2
    console('reimport',['--import'])
    if VERSION>=10:
        before=compiled_pixels(STAGE)
    console('export',['--export-release','Windows x64',BUILD/GAME])
    if VERSION>=10:
        assert before==compiled_pixels(STAGE),'Texture cache changed during export'
        report('pixels.json',before)
        print('Lossless full-size textures, no mipmaps',len(before),flush=True)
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
    report('built.json',{'sha256':digest(pe),'bytes':pe.stat().st_size,'runtime':digest(BASE/'runtime.json')})
    print('Standalone',pe,pe.stat().st_size,digest(pe))

def package():
    built=json.loads((BASE/'built.json').read_text('utf8'))
    assert digest(BUILD/GAME)==built['sha256'] and digest(BASE/'runtime.json')==built['runtime']
    if VERSION>=10:
        assert compiled_pixels(STAGE)==json.loads((BASE/'pixels.json').read_text('utf8'))
    expected=json.loads((BASE/'runtime.json').read_text('utf8'))
    assert expected=={p.relative_to(SRC).as_posix():digest(p) for p in files()},'Runtime files changed, rebuild before packaging'
    delivery=DELIVERY/PACKAGE
    terms=delivery/'许可说明'
    terms.mkdir(parents=True,exist_ok=True)
    for f in ['Godot-COPYRIGHT.txt','Godot-LICENSE.txt','NotoSansSC-OFL.txt','NotoSerifSC-OFL.txt']:
        shutil.copy2(VENDOR/f,terms/f)
    put(terms/'字体及来源.txt',f"""{PACKAGE}    字体说明

Lantern Traveler Sans 和 Lantern Traveler Serif 为本游戏使用的静态子集。
源字体分别为 Noto Sans SC 和 Noto Serif SC，按 SIL Open Font License 1.1 分发。
两套字体已改名，随附各自的 OFL 声明。安装包不含微软字体。

Noto Sans SC
(c) 2014-2021 Adobe (http://www.adobe.com/), with Reserved Font Name 'Source'.
https://github.com/google/fonts/tree/main/ofl/notosanssc

Noto Serif SC
(c) 2017-2024 Adobe (http://www.adobe.com/).
https://github.com/google/fonts/tree/main/ofl/notoserifsc

Godot Engine 4.7.2
https://godotengine.org/download/archive/4.7.2-stable/""")
    put(delivery/'游玩说明.txt',GUIDE.read_text('utf8'))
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
