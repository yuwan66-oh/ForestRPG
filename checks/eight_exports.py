"""Compare our two unencrypted Godot 4.7.2 Windows release exports.

A fresh editor cache assigns local IDs when a source scene omits them. Check
that all scene differences are *only* in those arrays. This is a read-only
test of our own trusted x64 build products. Requires Python 3.11+ and, on
versions before Python 3.14, the optional Python package zstandard.
"""
from collections import Counter
import hashlib
import json
from pathlib import Path
import struct
import sys

if not __debug__:
    raise RuntimeError('Run with assertions enabled')


def sha(body):
    return hashlib.sha256(body).hexdigest()


def entries(pe):
    # Embedded PCK v4. Plain entries, ordered directory and 16-byte alignment.
    size,last=struct.unpack_from('<Q4s',pe,len(pe)-12)
    begin=len(pe)-12-size
    assert last==b'GDPC' and begin>0 and pe[:2]==b'MZ'
    magic,fmt,major,minor,patch,flags,base,table=struct.unpack_from('<4s5I2Q',pe,begin)
    assert (magic,fmt,major,minor,patch,flags,base)==(last,4,4,7,2,2,112)
    assert pe[begin+40:begin+base]==bytes(base-40)
    head=bytearray(pe[:begin])
    address,=struct.unpack_from('<I',head,0x3c)
    assert head[address:address+6]==b'PE\0\0\x64\x86'
    sections,=struct.unpack_from('<H',head,address+6)
    options,=struct.unpack_from('<H',head,address+20)
    rows=[address+24+options+i*40 for i in range(sections)]
    section,=[p for p in rows if head[p:p+8]==b'pck'+bytes(5)]
    assert struct.unpack_from('<II',head,section+16)==(size+12,begin)
    # This one length field in the PE header follows compressed pack size.
    head[section+16:section+20]=bytes(4)
    p=begin+table
    count,=struct.unpack_from('<I',pe,p)
    p+=4
    directory={}
    offsets=[]
    for _ in range(count):
        n,=struct.unpack_from('<I',pe,p)
        assert n%4==0 and 0<n<1024
        raw=pe[p+4:p+4+n]
        name=raw.rstrip(b'\0').decode('utf8')
        assert '\0' not in name and name not in directory
        p+=4+n
        off,length,checksum,mode=struct.unpack_from('<QQ16sI',pe,p)
        p+=36
        assert mode==0 and off+length<=table-base
        start=begin+base+off
        blob=pe[start:start+length]
        assert hashlib.md5(blob,usedforsecurity=False).digest()==checksum
        directory[name]=blob
        offsets.append((off,length,name))
    assert pe[p:-12]==bytes((-(p+12))%8) and len(directory)==count
    position=0
    for off,length,_ in sorted(offsets):
        assert position==off
        end=off+length
        position=(end+15)&~15
        assert pe[begin+base+end:begin+base+position]==bytes(position-end)
    assert base+position==table
    return sha(head),[row[2] for row in sorted(offsets)],directory


def resource(blob):
    if blob.startswith(b'RSRC'):
        return blob[4:]
    assert blob.startswith(b'RSCC') and blob.endswith(b'RSCC')
    if sys.version_info>=(3,14):
        from compression.zstd import decompress
    else:
        import zstandard
        decompress=zstandard.ZstdDecompressor().decompress
    method,block,size=struct.unpack_from('<III',blob,4)
    assert method==2 and block==4096
    n=size//block+1
    lengths=struct.unpack_from(f'<{n}I',blob,16)
    p=16+4*n
    decoded=bytearray()
    for length in lengths:
        data=decompress(blob[p:p+length])
        p+=length
        assert len(data)==min(block,size-len(decoded))
        decoded.extend(data)
    assert len(decoded)==size and p+4==len(blob)
    return bytes(decoded)


def local_ids(data):
    # Require a single PackedInt32Array in the scene's bundled node table,
    # immediately before conn_count. Preserve all types and lengths.
    key=struct.pack('<II',5,9)+b'node_ids\0'+struct.pack('<I',32)
    assert data.count(key)==1
    begin=data.index(key)+len(key)
    count,=struct.unpack_from('<I',data,begin)
    begin+=4
    ids=struct.unpack_from(f'<{count}i',data,begin)
    assert len(set(ids))==count and min(ids)>=0
    end=begin+4*count
    assert data[end:].startswith(struct.pack('<II',5,11)+b'conn_count\0')
    return data[:begin],ids,data[end:]


def compare(a,b):
    first=Path(a).read_bytes()
    second=Path(b).read_bytes()
    prefix,order,x=entries(first)
    again,other,y=entries(second)
    assert prefix==again and order==other and list(x)==list(y)
    ids={}
    raw=Counter()
    for k in x:
        if x[k]==y[k]:
            raw[Path(k).suffix]+=1
            continue
        assert k.endswith('.scn') and k.startswith(('.godot/imported/','.godot/exported/')),k
        assert x[k][:4]==y[k][:4]
        left,initial,right=local_ids(resource(x[k]))
        head,independent,tail=local_ids(resource(y[k]))
        assert left==head and right==tail and len(initial)==len(independent),k
        ids[k]=dict(length=[len(x[k]),len(y[k])],nodes=len(initial),
            changed=sum(u!=v for u,v in zip(initial,independent,strict=True)),
            before=sha(left),after=sha(right))
    return dict(exes=[sha(first),sha(second)],sizes=[len(first),len(second)],
                delta=len(first)-len(second),resources=len(x),identical=sum(raw.values()),
                by_type=dict(raw),scenes=len(ids),node_ids=sum(x['changed'] for x in ids.values()),
                pe_except_pack_length=prefix,checked=ids)


if __name__=='__main__':
    if len(sys.argv)!=3:
        raise SystemExit('python checks/eight_exports.py <first EXE> <second EXE>')
    print(json.dumps(compare(*sys.argv[1:]),indent=2))
