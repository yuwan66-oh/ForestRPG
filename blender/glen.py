"""Paint a moss floor with a meandering paved path and a sunken stream."""
from PIL import Image,ImageDraw
from pathlib import Path
from math import sin
import random
rng=random.Random(93)
im=Image.new('RGB',(1536,1536),(44,86,64))
d=ImageDraw.Draw(im)
for i in range(77000):
    x,y=rng.randrange(1536),rng.randrange(1536)
    w=rng.randrange(3,26) if i<26000 else rng.randrange(1,5)
    d.ellipse((x-w,y-w//2,x+w,y+w//2),rng.choice(['#376044','#426939','#395c43','#485f37','#315443','#57793d']))
for y in range(365,1150):
    z=(y-768)/16
    x=768+int(19*sin(z*.47)*min(1,abs(z-5)/6))
    if -7<z<-1:
        d.ellipse((787,665,865,756),'#735e4b')
    for i in range(14):
        u=x+rng.randint(-26,26)
        d.rectangle((u,y,u+rng.randrange(1,6),y+2),rng.choice(['#785f48','#83694e','#625642','#8e7956']))
    if y%9==0:
        for i in range(-1,2):
            a=x+i*13+rng.randrange(-2,3)
            d.rounded_rectangle((a-6,y,a+6,y+8),3,rng.choice(['#998778','#827b71','#ad9a7d','#747573']),'#494c46')
            d.line((a-3,y+1,a+3,y+1),'#c2ad89')
d.rectangle((0,816,1535,911),'#205577')
for i in range(4100):
    x,y=rng.randrange(1536),rng.randrange(816,912)
    d.line((x,y,x+rng.randrange(2,18),y),rng.choice(['#388a99','#31788b','#29667d','#539ca6','#234b72']))
for y in [816,911]:
    for x in range(0,1536,5):
        w=rng.randrange(4,11)
        d.ellipse((x-w,y-w,x+w,y+w),rng.choice(['#485446','#656653','#555b55']),'#383f42')
for i in range(800):
    x,y=rng.randrange(781,871),rng.randrange(657,766)
    if im.getpixel((x,y))==(115,94,75):
        d.rectangle((x,y,x+rng.randrange(1,5),y+1),rng.choice(['#887455','#624d44','#9c7c64']))
im.save(Path(__file__).parent/'textures/Glen.png')
