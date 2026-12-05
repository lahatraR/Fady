import sys, json
sys.path.insert(0,'/home/claude/fady/lot8'); sys.path.insert(0,'/home/claude/fady/lot1')
from PIL import Image
import hero_combat as hc, characters as ch, render, effects, enemies as E, enemies2 as E2, battle_sites as BS
spec=ch.MAIN['hero_f_local']
FX={n:fn()[0] for n,fn in effects.EFFECTS}; FXA={n:fn()[1]['anchor'] for n,fn in effects.EFFECTS}
S,_=BS.grove(); base=S.composite().crop((150,150,470,330))   # 320×180
W,H=base.size
def hero(name,d): fn=next(a[1] for a in hc.ANIMS if a[0]==name); return [render.grid_to_img(g) for g,i in hc.frames(spec,fn,d)]
def foe(C,d,anim):
    n=next(a[1] for a in C['anims'] if a[0]==anim); dd='right' if d=='left' else d
    fr=[C['fn'](dd,anim,f) for f in range(n)]
    return [im.transpose(Image.FLIP_LEFT_RIGHT) for im in fr] if d=='left' else fr
TR=Image.open('/home/claude/fady/lot8/out/FADY_lot8a/effects/swing_trail/swing_trail_attack_1_f.png')
trail=[TR.crop((i*64,2*64,(i+1)*64,3*64)) for i in range(4)]
frames=[]
def put(o,im,x,y,ax,ay): o.alpha_composite(im,(int(x-ax),int(y-ay)))
def shot(hx,hy,him,big,foes,fxs=()):
    o=base.copy(); items=[(hy,lambda o=o: put(o,him,hx,hy,32 if big else 16,45 if big else 29))]
    for im,x,y,ax,ay in foes: items.append((y,lambda o=o,im=im,x=x,y=y,ax=ax,ay=ay: put(o,im,x,y,ax,ay)))
    for _,f in sorted(items,key=lambda t:t[0]): f()
    for im,x,y,ax,ay in fxs: put(o,im,x,y,ax,ay)
    frames.append(o)
HX,HY=120,120
idle=hero('combat_idle','right'); BI=foe(E.BOAR,'left','idle'); BT=foe(E.BOAR,'left','telegraph'); BA=foe(E.BOAR,'left','attack')
for i in range(4): shot(HX,HY,idle[i%4],False,[(BI[i%4],250,HY,16,29)])
for i in range(6): shot(HX,HY,idle[i%4],False,[(BT[i],250,HY,16,29)],[(FX['dust_step'][min(4,i)],262,HY,16,12)] if i%2==0 else [])
dodge=hero('dodge','down'); bx=250
for i in range(8):
    bx-=18; hy=HY+min(i,4)*5
    shot(HX,hy,dodge[min(i,4)],False,[(BA[i%4],bx,HY,16,29)],[(FX['dust_step'][min(i,4)],HX,hy,16,12)])
a1=hero('attack_1','right')
for i in range(4):
    fx=[(trail[i],HX,HY+20,32,45)]
    if i in (1,2): fx.append((FX['hit_spark'][i],HX+20,HY+8,12,12))
    shot(HX,HY+20,a1[i],True,[(foe(E.BOAR,'right','hurt')[min(i,2)],HX+26,HY+20,16,29)],fx)
BF=foe(E.BOAR,'right','flee')
for i in range(8): shot(HX,HY+20,idle[i%4],False,[(BF[i%6],HX+26+i*18,HY+20,16,29)])
# l'angatra
AI=foe(E.ANGATRA,'left','idle'); AT=foe(E.ANGATRA,'left','telegraph'); AA=foe(E.ANGATRA,'left','attack'); AP=foe(E.ANGATRA,'left','appeased')
ax_,ay_=240,HY+10
for i in range(4): shot(HX,HY+20,idle[i%4],False,[(AI[i],ax_,ay_,16,45)])
for i in range(6): shot(HX,HY+20,idle[i%4],False,[(AT[i],ax_,ay_,16,45)])
gd=hero('guard','right')
for i in range(6):
    mist=E.cold_mist(i%4); mx=ax_-14-i*18
    fx=[(mist,mx,ay_-22,8,8)]
    if i>=5: fx=[(FX['guard_spark'][1],HX+10,HY+6,12,14)]
    shot(HX,HY+20,gd[i%2],False,[(AA[min(i,3)],ax_,ay_,16,45)],fx)
of=hero('offer','right')
for i in range(6): shot(HX,HY+20,of[i],False,[(AI[i%4],ax_,ay_,16,45)],[(FX['offering_glow'][i],HX+8,HY+8,16,22)] if i>=2 else [])
for i in range(8): shot(HX,HY+20,idle[i%4],False,[(AP[i],ax_,ay_,16,45)],[(FX['appease'][i],ax_,ay_-4,24,40)])
for i in range(4): shot(HX,HY+20,idle[i%4],False,[])
big=[f.resize((W*3,H*3),0).convert('RGB') for f in frames]
pal=big[len(big)//2].quantize(colors=200,method=Image.MEDIANCUT); q=[f.quantize(palette=pal,dither=Image.NONE) for f in big]
q[0].save('/home/claude/fady/lot8/out/demo_8b.gif',save_all=True,append_images=q[1:],duration=90,loop=0); print(len(q),big[0].size)
