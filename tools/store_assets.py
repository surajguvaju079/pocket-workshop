"""Generate store artwork from the game's existing icon and genuine gameplay capture."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'docs/store'
OUT.mkdir(exist_ok=True)
ink, cream, gold = '#234b44', '#f7f3e9', '#f4c376'
icon = Image.new('RGB', (512, 512), '#183f3b')
d = ImageDraw.Draw(icon)
d.polygon([(92,260),(256,108),(420,260),(420,412),(92,412)], fill=gold)
d.rectangle((192,280,320,412),fill='#183f3b')
for x in [136,312]: d.rectangle((x,240,x+64,304),fill='#fff4df')
d.ellipse((330,74,422,166),fill='#e98b67')
d.line((356,120,396,120),fill='#fff4df',width=12)
d.line((376,100,376,140),fill='#fff4df',width=12)
icon.save(OUT/'icon-512.png')
feature = Image.new('RGB',(1024,500),cream)
d = ImageDraw.Draw(feature)
font = '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'
bold = '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
d.rounded_rectangle((30,30,994,470),radius=32,fill='#e6eadb')
d.text((64,75),'A LITTLE CARE GOES A LONG WAY',font=ImageFont.truetype(font,17),fill=ink)
d.text((60,123),'Pocket',font=ImageFont.truetype(bold,60),fill=ink)
d.text((60,191),'Workshop',font=ImageFont.truetype(bold,60),fill=ink)
d.text((64,290),'Route. Repair. Relax.',font=ImageFont.truetype(font,28),fill=ink)
d.text((64,345),'Give something a new life.',font=ImageFont.truetype(font,22),fill=ink)
screenshot=ROOT/'build/puzzle-432x900.png'
if screenshot.exists():
    shot=Image.open(screenshot).convert('RGB')
    shot.thumbnail((380,450))
    feature.paste(shot,(690,25))
feature.save(OUT/'feature-1024x500.png')
print(OUT)
