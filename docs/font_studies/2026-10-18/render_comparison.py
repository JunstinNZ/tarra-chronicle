from pathlib import Path
from functools import lru_cache
from PIL import Image,ImageDraw,ImageFont
import json
BASE=Path(__file__).resolve().parent
@lru_cache(None)
def font(name,size,weight=400):
 f=ImageFont.truetype(str(BASE/'fonts'/name),size)
 try:
  axes=f.get_variation_axes()
  f.set_variation_by_axes([max(a['minimum'],min(a['maximum'],weight)) if a['name']==b'Weight' else a['default'] for a in axes])
 except OSError: pass
 return f
P='Pretendard-Regular.otf'
sets=[('A','클래식 판타지','Noto Serif KR + Cinzel','NotoSerifKR.ttf','Cinzel.ttf',P,'Cinzel.ttf'),('B','선명한 전투 UI','Pretendard + Rajdhani',P,'Rajdhani-Medium.ttf',P,'Rajdhani-Medium.ttf'),('C','부드러운 서사풍','고운바탕 + Lora / SUIT','GowunBatang-Regular.ttf','Lora.ttf','SUIT-Medium.ttf','Lora.ttf')]
ink='#ece8dc'; gold='#d5bd83'; muted='#a9b9bd'
def card(spec):
 key,caption,names,ko,en,body,num=spec
 im=Image.new('RGB',(600,1400),'#0d171f');d=ImageDraw.Draw(im)
 def text(x,y,s,name=P,size=24,fill=ink,weight=400): d.text((x,y),s,font=font(name,size,weight),fill=fill,anchor='lt')
 def line(y):d.line((32,y,568,y),fill='#34464e',width=1)
 def box(y,h,fill='#14252e',border='#42555e'):d.rounded_rectangle((28,y,572,y+h),radius=12,fill=fill,outline=border,width=1)
 text(32,28,key,P,24,gold);text(76,27,caption,P,27)
 text(32,71,names,P,20,muted)
 line(112)
 text(32,140,'TARRA CHRONICLE',en,34,gold,600)
 text(32,202,'잿빛 유적',ko,48,ink,600)
 text(32,274,'Ashen Ruins',en,32,ink,500)
 text(32,329,'제목 / 스테이지명',P,18,muted)
 box(376,113)
 text(48,393,'턴 03  /  웨이브 01',body,24)
 text(48,438,'TURN 03  /  WAVE 01',en,25,muted,500)
 text(466,402,'6',num,58,gold,600)
 text(32,518,'전투 숫자 / DAMAGE & HP',P,18,muted)
 text(40,562,'128',num,65,ink,600)
 text(220,562,'+36',num,65,'#a5d8b2',600)
 text(426,571,'Lv.12',num,32,gold,600)
 d.rounded_rectangle((34,644,566,656),radius=6,fill='#29342f')
 d.rounded_rectangle((34,644,438,656),radius=6,fill='#8ac4a5')
 text(36,676,'HP  186 / 220',num,25,muted,500)
 box(742,264,fill='#e6dfcf',border='#c8bc9f')
 text(48,765,'협공의 축복',ko,32,'#292e30',600)
 text(48,814,'Blessing of the Vanguard',en,23,'#515b5e',500)
 for i,s in enumerate(['인접한 아군을 보호합니다.','3턴 동안 공격력을 높입니다.']):text(48,861+i*36,s,body,25,'#303a3d')
 text(48,949,'Protect allies. Lasts 3 turns.',body,22,'#414d50')
 text(32,1038,'작은 설명글 / 18px',P,18,muted)
 text(32,1078,'공격력 42 · 방어력 28 · 마법방어 36',body,18)
 text(32,1116,'ATK 42  DEF 28  MDEF 36  0123456789',body,18)
 d.rounded_rectangle((30,1182,282,1248),radius=7,fill='#2d3c40',outline=gold,width=1)
 d.rounded_rectangle((302,1182,570,1248),radius=7,fill='#243039',outline='#65777b',width=1)
 text(91,1202,'전투 시작',body,24)
 text(355,1202,'Start Battle',body,24)
 text(32,1281,'상업 사용 · 앱 포함 배포 가능 / OFL 1.1',P,19,muted)
 text(32,1324,'FONT STUDY / actual font files / 2026.10.18',P,16,'#71858e')
 return im
images=[]
for spec in sets:
 im=card(spec);im.save(BASE/f'font-option-{spec[0]}.png');images.append(im)
sheet=Image.new('RGB',(1840,1500),'#071017');draw=ImageDraw.Draw(sheet)
draw.text((24,22),'TARRA CHRONICLE  /  한글·영문 폰트 비교',font=font(P,30),fill=ink)
for i,im in enumerate(images):sheet.paste(im,(10+i*610,84))
sheet.save(BASE/'font-comparison.png')
# Verify required Korean sample glyphs in the downloaded Korean fonts.
import struct

def has_glyph(path, cp):
 data=path.read_bytes()
 count=struct.unpack_from('>H',data,4)[0]
 for i in range(count):
  tag,check,offset,length=struct.unpack_from('>4sIII',data,12+i*16)
  if tag==b'cmap': break
 else: return False
 tables=struct.unpack_from('>H',data,offset+2)[0]
 for i in range(tables):
  platform,encoding,sub=struct.unpack_from('>HHI',data,offset+4+i*8)
  if platform not in (0,3): continue
  start=offset+sub; fmt=struct.unpack_from('>H',data,start)[0]
  if fmt==12:
   groups=struct.unpack_from('>I',data,start+12)[0]
   for n in range(groups):
    lo,hi,glyph=struct.unpack_from('>III',data,start+16+n*12)
    if lo<=cp<=hi and glyph+cp-lo!=0: return True
  if fmt==4:
   segs=struct.unpack_from('>H',data,start+6)[0]//2
   for n in range(segs):
    hi=struct.unpack_from('>H',data,start+14+n*2)[0]
    lo=struct.unpack_from('>H',data,start+16+segs*2+n*2)[0]
    if not lo<=cp<=hi: continue
    delta=struct.unpack_from('>h',data,start+16+segs*4+n*2)[0]
    addr=start+16+segs*6+n*2
    ro=struct.unpack_from('>H',data,addr)[0]
    gid=struct.unpack_from('>H',data,addr+ro+2*(cp-lo))[0] if ro else cp
    if gid and (gid+delta)%65536: return True
 return False
check={}
for name in ['NotoSerifKR.ttf',P,'SUIT-Medium.ttf','GowunBatang-Regular.ttf']:
 missing=[c for c in '잿빛유적협공의축복공격력방어마법전투시작0123456789' if not has_glyph(BASE/'fonts'/name,ord(c))]
 check[name]={'missing':missing}
(BASE/'glyph-check.json').write_text(json.dumps(check,ensure_ascii=False,indent=2),encoding='utf-8')
assert not any(v['missing'] for v in check.values()),check
print('Rendered A/B/C from actual font files. Required Korean and number glyphs verified.')
