"""Key the supplied stag sheet without dropping disconnected leaves or runes."""
from pathlib import Path
import hashlib
import json

import numpy as np
from PIL import Image, features
from scipy import ndimage as nd

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / 'assets/raw/boss_stag.jpg'
DEST = ROOT / 'assets/characters/boss'
CHECK = ROOT / 'checks'


def read_sheet(path):
    """Match the IJG 9e RGB values used when authoring the v6 sprites."""
    if features.version_codec("jpg") == "9.0":
        with Image.open(path) as source:
            return source.convert("RGB")
    # The Windows JPEG backend takes a narrow filename. Keep non-ASCII
    # checkout paths out of the C call and restore cwd on errors as well.
    from contextlib import chdir
    import jpeglib
    relative = path.relative_to(ROOT).as_posix()
    with chdir(ROOT), jpeglib.version("9e"):
        return Image.fromarray(jpeglib.read_spatial(relative).spatial)


def key(source):
    rgb = np.asarray(source, dtype=np.int16).copy()
    r, g, b = rgb.transpose(2, 0, 1)
    excess = g - np.maximum(r, b)
    # Mask only near-screen hues. Neither teal (high B) nor gold (high R)
    # qualifies. Flood outward from all four edges of the original sheet.
    seeds = np.zeros_like(g, dtype=bool)
    seeds[[0,-1],:] = seeds[:,[0,-1]] = True
    screen = (g >= 183) & (excess >= 109)
    outside = nd.binary_propagation(seeds & screen, mask=screen)
    # Antler openings can be completely surrounded by branches.
    core = (g >= 225) & (excess >= 167)
    enclosed = nd.binary_propagation(core & ~outside, mask=screen & ~outside)
    visible = ~(outside | enclosed)
    labels, _ = nd.label(visible, structure=np.ones((3,3)))
    sizes = np.bincount(labels.ravel())
    # Only reject isolated JPEG flecks; do not keep just the largest island.
    visible &= sizes[labels] >= 12
    leaf = (g > 52) & (g < 177) & (g > r) & (b < g-22)
    gold = (r >= 196) & (g > 134) & (b < 132)
    rune = (b >= 176) & (g > 185) & (r < 183)
    signatures = {'leaf':leaf, 'gold':gold, 'rune':rune}
    for name, region in signatures.items():
        assert not (region & ~visible & (sizes[labels] >= 12)).any(), name
    alpha = visible.astype(np.float32)
    edge = visible & ~nd.binary_erosion(visible, iterations=4)
    # Remove green chroma bleed only at the rim. Preserve the hue of deep moss.
    rim = edge & (excess > 21) & (g >= 142) & ~leaf
    g[rim] = np.maximum(r,b)[rim] + 16
    # Screen reflections around floating lights retain their color at low opacity.
    halo = visible & (g >= 179) & (excess > 40)
    alpha[halo] = np.clip((121-excess[halo])/82., .12, 1)
    g[halo] = np.minimum(g[halo], np.maximum(r,b)[halo]+19)
    rgba = np.dstack((rgb, np.rint(255*alpha))).astype('uint8')
    rgba[~visible] = 0
    result = Image.fromarray(rgba)
    report = dict(size=source.size, outside=int(outside.sum()), enclosed=int(enclosed.sum()),
                  components=int((sizes[1:]>=12).sum()), removed_flecks=int((sizes[1:]<12).sum()),
                  protected={k:int((v & visible).sum()) for k,v in signatures.items()})
    return result,report


def main():
    DEST.mkdir(parents=True,exist_ok=True)
    CHECK.mkdir(exist_ok=True)
    src = read_sheet(SOURCE)
    if src.size != (2336,1752):
        raise ValueError('Review mask for changed artwork')
    full, stats = key(src)
    x,y,r,b = full.getbbox()
    stats['bounds'] = (x,y,r,b)
    # Transparent margin on each side; height is referenced to visible texels.
    crop = full.crop((x-6,y-6,r+6,b+6))
    crop.save(DEST/'stag_master.png')
    sprite = crop.resize((round(crop.width/3),round(crop.height/3)),Image.Resampling.NEAREST)
    sprite.save(DEST/'stag.png')
    stats['sprite_size'] = sprite.size
    stats['sprite_bounds'] = sprite.getbbox()
    stats['source_sha256'] = hashlib.sha256(SOURCE.read_bytes()).hexdigest()
    rgb = np.asarray(sprite,dtype=np.int16)
    red,green,blue,a = rgb.transpose(2,0,1)
    assert not ((green>180)&(green-np.maximum(red,blue)>75)&(a>0)).any()
    preview = Image.new('RGB',(sprite.width*2,sprite.height))
    for i,bg in enumerate(('#102335','#e2d4bf')):
        x = i*sprite.width
        preview.paste(bg,(x,0,x+sprite.width,sprite.height))
        preview.paste(sprite,(x,0),sprite)
    preview.save(CHECK/'stag_matte.png')
    (CHECK/'stag_matte.json').write_text(json.dumps(stats,indent=2))
    print(stats)


if __name__ == '__main__':
    main()
