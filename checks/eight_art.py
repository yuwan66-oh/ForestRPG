"""Rebuild only new assets outside the checkout and compare bytes.
Requires the same Blender, Pillow and NumPy versions as the release workstation.
"""
import os
import re
import subprocess
import sys
import json
from pathlib import Path
import struct
import wave
import shutil
import PIL
from PIL import Image
import numpy
import eight as qa

BLENDER=Path(os.environ.get('BLENDER',r'D:\Blender\blender.exe'))
HERE=qa.RESULTS/'art'
WORK=qa.WORK/'asset-probe'
SCRIPTS=['tools/'+x+'.py' for x in ('eight_icons','eight_watch','eight_chimes','paint_critters','draw_folk','paint_fishing')]
SCRIPTS+=['blender/eight.py','blender/paint_eight.py']
BLOB="""import bpy
assert bpy.app.version[:3]==(5,3,1)
assert {x.name for x in bpy.context.scene.objects}=={'eight_dial','eight_smith','eight_seam'}
textures=set()
for obj in bpy.context.scene.objects:
    assert obj.type=='MESH' and len(obj.data.uv_layers)==1
    print('MESH',obj.name,len(obj.data.vertices),len(obj.data.polygons))
    for mat in obj.data.materials:
        n=mat.node_tree.nodes
        s=n.get('Principled BSDF')
        assert s.inputs['Roughness'].default_value>=.95
        assert s.inputs['Metallic'].default_value==s.inputs['Specular IOR Level'].default_value==0.
        for node in n:
            if node.type=='TEX_IMAGE':
                assert node.interpolation=='Closest' and node.image.packed_file
                assert node.image.filepath.replace(chr(92),'/')=='//eight_art/'+node.image.name
                assert node.image.packed_file.data==open(bpy.path.abspath(node.image.filepath),'rb').read()
                textures.add(node.image.name)
print('PACKED',sorted(textures))
assert len(textures)==9
print('EDIT LIBRARY PASS')
"""


def run(name,args):
    cmd=[str(a) for a in args]
    body=subprocess.run(cmd,cwd=WORK,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,
                        creationflags=qa.NO_WINDOW,timeout=210)
    text=body.stdout.decode('utf8',errors='replace')
    (HERE/(name+'.log')).write_text(text,'utf8')
    if body.returncode or re.search(r'\b(ERROR|WARNING|Error|Warning|Exception)\b|Traceback',text):
        raise RuntimeError(name,text[-1100:])
    print(name,'PASS')


def rebuild():
    assert __debug__
    qa.protect()
    assert WORK.resolve()==WORK and WORK.parent==qa.WORK
    WORK.mkdir(parents=True,exist_ok=True)
    HERE.mkdir(parents=True,exist_ok=True)
    for d in ['blender','tools','assets/models','assets/characters/folk','assets/audio/journey']:
        (WORK/d).mkdir(parents=True,exist_ok=True)
    for f in SCRIPTS:
        assert (WORK/f).resolve()==WORK/f
        shutil.copy2(qa.ROOT/f,WORK/f)
    for script in SCRIPTS[:3]+[SCRIPTS[-1]]:
        run(Path(script).stem,[sys.executable,'-B','-X','utf8',script])
    flags=[BLENDER,'--background','--factory-startup','--threads','3','--python-exit-code','1']
    run('export',flags+['--python','blender/eight.py'])
    run('library',flags+[qa.ROOT/'blender/eight.blend','--python-expr',BLOB])
    manifest={}
    counts={}
    for folder,pat,expected in [('blender/eight_art','*.png',9),('assets/characters/folk','eight_*.png',6),
        ('assets/ui/eight','*.png',3),('assets/audio/journey','eight_*.wav',5),('assets/models','eight_*.glb',3)]:
        paths=sorted((qa.ROOT/folder).glob(pat))
        assert len(paths)==expected and len(list((WORK/folder).glob(pat)))==expected,folder
        counts[folder]=expected
        for p in paths:
            key=p.relative_to(qa.ROOT).as_posix()
            duplicate=WORK/key
            assert qa.digest(p)==qa.digest(duplicate),key
            manifest[key]=qa.digest(p)
            if p.suffix=='.wav':
                with wave.open(str(p),'rb') as f:
                    assert f.getframerate()==44100 and f.getnchannels()==2 and f.getsampwidth()==2
            if p.suffix=='.png':
                with Image.open(p) as frame:
                    if 'folk' in folder:assert frame.size==(768,128)
                    elif 'eight_art' in folder:assert frame.size==(32,32)
                    else:assert frame.width*frame.height==32*32*{'materials':11,'equipment':10,'stars':18}[p.stem]
            if p.suffix=='.glb':
                b=p.read_bytes()
                n=struct.unpack_from('<I',b,12)[0]
                g=json.loads(b[20:20+n])
                for m in g['materials']:
                    assert m['extensions']['KHR_materials_specular']['specularFactor']==0
                    assert m['pbrMetallicRoughness'].get('metallicFactor',1)==0
                    assert m['pbrMetallicRoughness'].get('roughnessFactor',1)>=.95
                assert g['samplers'] and all(k['magFilter']==k['minFilter']==9728 for k in g['samplers'])
    data=dict(files=manifest,counts=counts,library=qa.digest(qa.ROOT/'blender/eight.blend'),
              pillow=PIL.__version__,numpy=numpy.__version__)
    (HERE/'verified.json').write_text(json.dumps(data,indent=2)+'\n','utf8')
    print('ASSETS PASS',len(manifest),'files byte identical')

if __name__=='__main__':rebuild()
