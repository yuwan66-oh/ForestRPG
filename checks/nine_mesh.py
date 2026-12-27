"""Read-only GLB seam audit. Check the triangles Godot will receive.

Every dry metre must have two triangles with four unique corners, matching
the shared global UVs. Inner edges across block boundaries must occur twice.
Count land-only connectivity separately from the actual controller tests,
which also traverse water, platforms, bridges and ice.
"""
import json
import math
from pathlib import Path
import re
import struct
import sys
from collections import Counter, defaultdict

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'blender'))
import continent as land


def mesh():
    b=(ROOT/'assets/models/nine_land.glb').read_bytes()
    magic,version,bytes_total,size,kind=struct.unpack_from('<4sIII4s',b)
    assert (magic,version,bytes_total,kind)==(b'glTF',2,len(b),b'JSON')
    doc=json.loads(b[20:20+size])
    assert b[size+24:size+28]==b'BIN\0'
    binary=memoryview(b)[28+size:]

    def view(i):
        info=doc['bufferViews'][i]
        offset=info.get('byteOffset',0)
        assert not info.get('byteStride') and info['buffer']==0
        return binary[offset:offset+info['byteLength']]

    def accessor(i):
        spec=doc['accessors'][i]
        fmt='<'+{'SCALAR':'1','VEC3':'3','VEC2':'2'}[spec['type']]
        fmt+={5121:'B',5123:'H',5125:'I',5126:'f'}[spec['componentType']]
        buf=view(spec['bufferView'])
        step=struct.calcsize(fmt)
        ptr=spec.get('byteOffset',0)
        return list(struct.iter_unpack(fmt,buf[ptr:ptr+step*spec['count']]))

    for sampler in doc['samplers']:
        assert sampler['magFilter']==sampler['minFilter']==9728
    for im in doc['images']:
        assert (ROOT/'assets/models'/('nine_land_'+im['name']+'.png')).read_bytes()==view(im['bufferView'])
    for m in doc['materials']:
        p=m['pbrMetallicRoughness']
        assert p.get('roughnessFactor',1)>=.95 and not p['metallicFactor']
        assert m['extensions']['KHR_materials_specular']['specularFactor']==0
    dry={(x,z) for x,z,t in land.cells() if t=='Earth'}
    edges=Counter()
    neighbours=defaultdict(set)
    coverage=defaultdict(list)
    samples={}
    blocks=0
    max_gradient=0.
    uv_error=0.
    for node in doc['nodes']:
        if not node['name'].startswith('Soil'):continue
        assert not (node.keys()-{'mesh','name'})
        blocks+=1
        for prim in doc['meshes'][node['mesh']]['primitives']:
            assert prim.get('mode',4)==4 and doc['materials'][prim['material']]['name']=='IXEarth'
            xyz=accessor(prim['attributes']['POSITION'])
            uv=accessor(prim['attributes']['TEXCOORD_0'])
            ind=[i for i, in accessor(prim['indices'])]
            assert len(ind)%3==0 and len(uv)==len(xyz)
            for (x,y,z),(u,v) in zip(xyz,uv):
                assert x==int(x) and z==int(z)
                assert abs(y-land.survey(int(x),int(z))[0])<1e-5,(x,y,z)
                uv_error=max(uv_error,abs(u*land.W-x+land.X)*16,abs(v*land.D-z+land.Z)*16)
                # Check bit-identical height and UV even when two blocks use
                # duplicated vertex buffers at a shared geographical corner.
                assert samples.setdefault((x,z),(y,u,v))==(y,u,v),(x,z)
            for i in range(0,len(ind),3):
                a,c,e=(xyz[k] for k in ind[i:i+3])
                ax,ay,az=(c[j]-a[j] for j in range(3))
                bx,by,bz=(e[j]-a[j] for j in range(3))
                area=az*bx-ax*bz
                assert area==1,(a,c,e)
                max_gradient=max(max_gradient,math.degrees(math.atan(math.hypot(ay*bz-az*by,ax*by-ay*bx))))
                corners=[(int(x),int(z)) for x,y,z in (a,c,e)]
                cell=tuple(min(v) for v in zip(*corners))
                coverage[cell].append(set(corners))
                for j,p in enumerate(corners):
                    pair=tuple(sorted((p,corners[j-1])))
                    edges[pair]+=1
                    neighbours[pair].add(blocks)
    assert set(coverage)==dry
    for (x,z),triangles in coverage.items():
        a,b=triangles
        assert a|b=={(x,z),(x+1,z),(x,z+1),(x+1,z+1)}
        v,w=a&b
        assert abs(v[0]-w[0])==abs(v[1]-w[1])==1
    perimeter=set()
    for x,z in dry:
        for a,b in [(0,1),(1,0),(0,-1),(-1,0)]:
            if (x+a,z+b) in dry:continue
            p=x+max(a,0),z+max(b,0)
            perimeter.add((p,(p[0]+abs(b),p[1]+abs(a))))
    assert set(edges.values())=={1,2}
    assert {k for k,v in edges.items() if v==1}==perimeter
    assert uv_error<.001 and max_gradient<45
    # Obtain the largest connected land mass, ignoring all bridges.
    groups=[]
    remaining=dry.copy()
    while remaining:
        work=[remaining.pop()]
        blob=set(work)
        while work:
            x,z=work.pop()
            for q in [(x+1,z),(x-1,z),(x,z+1),(x,z-1)]:
                if q in remaining:
                    remaining.remove(q)
                    work.append(q)
                    blob.add(q)
        groups.append(blob)
    main=max(groups,key=len)
    anchors={}
    raw=land.ATLAS.split('const STATIONS=')[1].split('}')[0]
    for name,coords in re.findall(r'"(\w+)":Vector3\(([^)]+)\)',raw):
        x,_,z=map(float,coords.split(','))
        u,_,v=land.CENTRES[name]
        point=math.floor(x+u),math.floor(z+v)
        assert point in main,(name,point)
        anchors[name]=point
    assert len(anchors)==6
    return dict(blocks=blocks,dry_metres=len(coverage),triangles=len(dry)*2,
        shared_edges=sum(v==2 for v in edges.values()),block_edges=sum(len(v)>1 for v in neighbours.values()),
        shore_edges=len(perimeter),unexpected_open_edges=0,stations=anchors,
        max_slope_deg=round(max_gradient,5),max_uv_error_px=round(uv_error,7),
        connected_soil=len(main),offshore_cells=sorted(dry-main))


if __name__=='__main__':
    if not __debug__:raise RuntimeError('Enable assertions')
    print(json.dumps(mesh(),indent=2))
    print('TERRAIN PASS')
