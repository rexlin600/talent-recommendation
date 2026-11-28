from PIL import Image
import csv,sys
from pathlib import Path
w=csv.writer(sys.stdout,delimiter='\t',lineterminator='\n')
w.writerow(('page','kind','top','bottom'))
for p in range(1,19):
 im=Image.open(Path(sys.argv[1])/f'{p}.png').convert('L')
 for kind,rg in [('posting',range(283,315)),('employer',range(56,84))]:
  ticks=[y for y in range(55,550) if sum(im.getpixel((x,y))<195 for x in rg)>=len(rg)-2]
  ticks=[y for i,y in enumerate(ticks) if i==len(ticks)-1 or ticks[i+1]-y>2]
  assert ticks[:2]==[71,85] and all(b-a>3 for a,b in zip(ticks,ticks[1:])),(p,kind,ticks)
  for a,b in zip(ticks[1:],ticks[2:]):w.writerow((p,kind,a,b))
