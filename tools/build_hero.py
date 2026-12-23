"""Build the south-facing hero frames from the supplied 4 x 2 JPEG.
Run with Python 3.11+ and requirements.txt. Original files are read-only.
"""
from pathlib import Path
import numpy as np
from PIL import Image
from scipy import ndimage as nd
from build_stag import read_sheet

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets/characters/hero"
SOURCE = ROOT / "assets/raw/hero_walk_S.jpg"
SIZE = 72
BASE = 63
IDLE = 3
FPS = 9


def extract(tile):
    rgb = np.asarray(tile, dtype=np.int16).copy()
    r, g, b = rgb.transpose(2, 0, 1)
    excess = g - np.maximum(r, b)
    # Flood from the tile border. Only near-pure neon may key enclosed gaps.
    key = (g >= 165) & (excess >= 85)
    seeds = np.zeros_like(key)
    seeds[[0, -1], :] = True
    seeds[:, [0, -1]] = True
    outside = nd.binary_propagation(seeds & key, mask=key)
    mask = ~(outside | ((g >= 215) & (excess >= 155)))
    # Isolated JPEG specks are far smaller than the connected hero and staff.
    labels, n = nd.label(mask)
    counts = np.bincount(labels.ravel())
    mask &= counts[labels] >= 16
    cloak = (g < 130) & (excess > 5) & (g > 32)
    if np.any(cloak & ~mask):
        raise ValueError("Dark green lost")
    rim = mask & ~nd.binary_erosion(mask, iterations=4)
    spill = rim & (excess > 28)
    g[spill] = np.maximum(r,b)[spill] + 12
    # Both boots together, excluding staff (x >= 440) and trailing cape.
    foot_y, foot_x = np.where(mask[645:, 265:435])
    bottom = 645 + int(foot_y.max())
    center = 265 + (int(foot_x.min()) + int(foot_x.max()) + 1) / 2
    rgba = np.dstack((rgb, mask * 255)).astype(np.uint8)
    rgba[~mask] = 0
    return rgba, center, bottom


def sample(rgba, center, bottom):
    # Sample near the centers of the source pixel blocks (~7.5 JPEG pixels).
    # Use the same phase for all frames and snap away from JPEG color bleed.
    def indices(offset):
        pos = offset + (np.arange(SIZE) + .5) * 10
        return ((np.floor(pos / 7.5) + .5) * 7.5).astype(int)
    x = indices(center - SIZE * 5)
    y = indices(bottom + 1 - (BASE + 1) * 10)
    frame = np.zeros((SIZE, SIZE, 4), np.uint8)
    valid_x = (x >= 0) & (x < 720)
    valid_y = (y >= 0) & (y < 720)
    frame[np.ix_(valid_y,valid_x)] = rgba[np.ix_(y[valid_y],x[valid_x])]
    return frame


def resource():
    lines = ['[gd_resource type="SpriteFrames" format=3]', '']
    animations = []
    for k in 'SNE':
        for i in range(1,9):
            lines.append(f'[ext_resource type="Texture2D" path="res://assets/characters/hero/walk_{k}_{i:02}.png" id="{k}{i}"]')
        suffix = '' if k=='S' else '_'+k
        for name, nums, speed in [('idle',[IDLE],1), ('walk',range(1,9),FPS)]:
            frames = ', '.join('{"duration": 1.0, "texture": ExtResource("%s%d")}' % (k,i) for i in nums)
            animations.append('{"frames": [%s], "loop": true, "name": &"%s", "speed": %d.0}' % (frames,name+suffix,speed))
    lines += ['', '[resource]', 'animations = ['+', '.join(animations)+']']
    (OUT/'hero.tres').write_text(chr(10).join(lines)+chr(10),encoding='utf8')


def additional(k):
    sheet = read_sheet(SOURCE.with_name(f'hero_walk_{k}.jpg'))
    preview = Image.new('RGB',(288,144),'#403350')
    for i in range(8):
        x,y = i%4*720,i//4*720
        tile = sheet.crop((x,y,x+720,y+720))
        if k=='N' and i==7:
            tile.paste(sheet.crop((468,0,720,658)),(468,0))
        rgba,_,_ = extract(tile)
        ys = np.where(rgba[:,:,3])[0]
        scale = (ys.max()-ys.min()+1)/62
        cx = 356 if k=='N' else 350
        xs = (cx+(np.arange(72)-35.5)*scale).astype(int)
        ys = (ys.max()+1+(np.arange(72)-63.5)*scale).astype(int)
        frame = rgba[np.ix_(ys.clip(0,719),xs.clip(0,719))]
        frame[(ys<0)|(ys>=720)] = 0
        frame[:,(xs<0)|(xs>=720)] = 0
        assert np.where(frame[:,:,3])[0].max()==63
        im = Image.fromarray(frame)
        im.save(OUT/f'walk_{k}_{i+1:02}.png')
        preview.paste(im,(i%4*72,i//4*72),im)
    preview.resize((864,432),Image.Resampling.NEAREST).save(ROOT/f'checks/hero_{k}.png')


def main():
    sheet = read_sheet(SOURCE)
    if sheet.size != (2880,1440):
        raise ValueError("Expected 4x2 tiles of 720 px")
    tiles = []
    for i in range(8):
        x,y = i%4*720, i//4*720
        tiles.append(extract(sheet.crop((x,y,x+720,y+720))))
    center = float(np.median([t[1] for t in tiles]))
    print('boot centers', [t[1] for t in tiles], 'shared',center)
    preview = Image.new('RGB',(4*SIZE,2*SIZE))
    frames = []
    for i,(rgba,_,bottom) in enumerate(tiles):
        frame = sample(rgba,center,bottom)
        r,g,b,a = frame.astype(int).transpose(2,0,1)
        m = a > 0
        rows = np.where(m)[0]
        neon = m & (g > 150) & (g-np.maximum(r,b)>60)
        holes = nd.binary_fill_holes(m) & ~m
        print(i+1,'top/base',rows.min(),rows.max(),'holes',holes.sum(),'neon',neon.sum(),'dark green',(m & (g<130) & (g-np.maximum(r,b)>5)).sum())
        if rows.max()!=BASE or not 52 <= BASE-rows.min()+1 <=64 or neon.any():
            raise ValueError("Check silhouette")
        im = Image.fromarray(frame)
        frames.append(im)
        x,y = i%4*SIZE,i//4*SIZE
        preview.paste('#f3d4e4' if i<4 else '#222439',(x,y,x+SIZE,y+SIZE))
        preview.paste(im,(x,y),im)
    OUT.mkdir(parents=True,exist_ok=True)
    for i,im in enumerate(frames,1):
        im.save(OUT/f'walk_S_{i:02}.png')
    preview.resize((4*SIZE*4,2*SIZE*4),Image.Resampling.NEAREST).save(ROOT/'checks/hero_frames.png')
    for k in 'NE':
        additional(k)
    resource()


if __name__ == '__main__':
    main()
