"""Tiny repeatable tiles for the smith, crystal seams and the star gate."""
import random
from pathlib import Path
from PIL import Image, ImageDraw

DEST=Path(__file__).resolve().parent/'eight_art'
DEST.mkdir(exist_ok=True)
rng=random.Random(8118)
PALETTE={
    'Basalt':'282036 45334a 544655 685560 937268',
    'Steel':'23213a 34405a 526480 8398a3 c0c9c6',
    'Birch':'462132 683529 925234 b77345 eab774',
    'Brass':'613326 90502f b7793e e1a54b ffdb78',
    'Ash':'130e20 201724 271e2f 342735 594043',
    'Flag':'51142c 75223b 9e2b3c ca4c3c e16a44',
    'Ember':'b1321a de4819 ff7124 ffab31 ffda66',
    'Star':'316182 477ba0 61acb4 81d7c9 faf7cb',
    'Aster':'2a2153 464079 7360b0 9681bc ceb5f4'
}


def tile(name,table):
    colors=['#'+x for x in table.split()]
    img=Image.new('RGB',(32,32),colors[1])
    draw=ImageDraw.Draw(img)
    for y in range(32):
        for x in range(32):
            band=x%8 if name=='Birch' else y%8
            tone=rng.choices([1,2,3,4],[23,56,19,2])[0]
            if name=='Birch' and not band:tone=0
            if name=='Flag' and x%8<3:tone=max(0,tone-1)
            if name=='Basalt':
                tone=max(1,tone-(y//8)%2)
                if band==0 or (x+8*(y//8))%16==0:tone=0
                elif band==7:tone=3
            if name=='Star':tone=min(4,int(x*.24)%4+int(rng.random()<.4))
            draw.point((x,y),colors[tone])
    for _ in range(42):
        x,y=rng.randrange(32),rng.randrange(32)
        w=rng.randrange(2,6)
        draw.line((x,y,x,y+w) if name in ['Birch','Flag','Star'] else (x,y,x+w,y),
                  colors[rng.choice([1,2,3])])
    img.save(DEST/('VIII'+name+'.png'), optimize=True)


if __name__=='__main__':
    for k,v in PALETTE.items():tile(k,v)
