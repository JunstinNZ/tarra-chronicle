import numpy as np, sys, os
from PIL import Image
OUT="assets/art/expansion_20261210"
def rgb2hsv(rgb):
    r,g,b=rgb[...,0],rgb[...,1],rgb[...,2]
    mx=rgb.max(-1); mn=rgb.min(-1); d=mx-mn
    h=np.zeros_like(mx); m=d>1e-6
    rm=m&(mx==r); gm=m&(mx==g)&~rm; bm=m&~rm&~gm
    h[rm]=((g-b)[rm]/d[rm])%6; h[gm]=(b-r)[gm]/d[gm]+2; h[bm]=(r-g)[bm]/d[bm]+4
    h/=6; s=np.where(mx>1e-6,d/np.maximum(mx,1e-6),0)
    return h,s,mx
def hsv2rgb(h,s,v):
    h=(h%1)*6; i=np.floor(h).astype(int)%6; f=h-np.floor(h)
    p=v*(1-s); q=v*(1-s*f); t=v*(1-s*(1-f))
    out=np.zeros(h.shape+(3,))
    for k,(a,b,c) in enumerate([(v,t,p),(q,v,p),(p,v,t),(p,q,v),(t,p,v),(v,p,q)]):
        mk=i==k; out[mk,0]=a[mk]; out[mk,1]=b[mk]; out[mk,2]=c[mk]
    return out
def wrap(x): return (x+0.5)%1-0.5
def ss(e0,e1,x): t=np.clip((x-e0)/(e1-e0),0,1); return t*t*(3-2*t)
def collapse(h,center,target,k): return target+wrap(h-center)*k

def bone_sentinel(h,s,v):
    nh=collapse(h,0.05,0.25,0.25)          # reds/golds -> moss/spectral greens
    ns=np.clip(s*0.68+0.08*(1-s),0,1)       # muted moss; neutral bone/steel faintly green
    nv=v*0.88
    return nh,ns,nv
def rootbound_king(h,s,v):
    nh=collapse(h,0.10,0.075,0.30)          # skin/cape -> bark & amber
    ns=np.clip(s*1.05,0,1)
    nv=v*0.80
    return nh,ns,nv
def brine_king(h,s,v):
    blue=ss(0.25,0.33,h)*(1-ss(0.72,0.80,h))  # only slime blues/cyans/greens; keep gold crown
    nh=h+blue*wrap(collapse(h,0.57,0.485,0.6)-h)
    nv=v*(1-0.42*blue)
    ns=np.clip(s*(1+0.05*blue),0,1)
    return nh,ns,nv
def ashen_echo(h,s,v):
    fire=ss(0.45,0.75,s)*ss(0.45,0.85,v)
    warm=(1-ss(0.12,0.20,np.abs(wrap(h-0.03))))  # red/orange family only
    keep=fire*warm
    nh=collapse(h,0.03,0.065,0.3)
    ns=s*0.10+keep*(np.clip(s*1.0,0,1)-s*0.10)
    nv=v*0.95+keep*v*0.05
    return nh,ns,nv
def hollow_bellwarden(h,s,v):
    nh=collapse(h,0.10,0.105,0.12)          # robes/skin -> tarnished bronze/old gold
    ns=np.clip(s*0.68,0,1)
    nv=np.clip(v*1.02,0,1)
    return nh,ns,nv

JOBS={"bone_sentinel":("assets/art/bosses_20261019/skeleton_king.png",bone_sentinel),
"rootbound_king":("assets/art/campaign_20261019/goblin_king.png",rootbound_king),
"brine_king":("assets/art/bosses_20261019/slime_king.png",brine_king),
"ashen_echo":("assets/art/campaign_20261019/skeleton_mage_king.png",ashen_echo),
"hollow_bellwarden":("assets/art/campaign_20261019/goblin_mage_king.png",hollow_bellwarden)}
pairs=[]
for key,(src,fn) in JOBS.items():
    im=Image.open(src).convert("RGBA"); a=np.asarray(im)
    rgb=a[...,:3].astype(float)/255
    h,s,v=rgb2hsv(rgb); nh,ns,nv=fn(h,s,v)
    out=np.clip(hsv2rgb(nh,np.clip(ns,0,1),np.clip(nv,0,1))*255+0.5,0,255).astype(np.uint8)
    res=np.dstack([out,a[...,3]])
    Image.fromarray(res).save(os.path.join(OUT,key+".png"))
    pairs.append((im,Image.fromarray(res)))
H=260; W=(H+8)*len(pairs)
sheet=Image.new("RGBA",(W,2*H+8),(55,55,60,255))
for j,(a,b) in enumerate(pairs):
    for r,img in enumerate((a,b)):
        t=img.copy(); t.thumbnail((H,H)); sheet.alpha_composite(t,(j*(H+8),r*(H+8)))
sheet.save(sys.argv[1])
