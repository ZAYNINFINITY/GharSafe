"""Original GharSafe explainer films; deterministic PIL drawings -> H.264.
Run from web: python scripts/story-films/render.py [water medication co oil]
Requires Pillow, FFmpeg, DejaVu Sans (or GHARSAFE_FONT_DIR).
"""
from PIL import Image, ImageDraw, ImageFont
from pathlib import Path
import math, os, subprocess, sys
W,H,FPS=960,540,24
ROOT=Path(__file__).resolve().parents[2]
OUT=ROOT/'public'/'stories'
OUT.mkdir(exist_ok=True)
FONT=Path(os.getenv('GHARSAFE_FONT_DIR','/usr/share/fonts/truetype/dejavu'))
fonts={}
def font(n,bold=False):
    key=(n,bold)
    if key not in fonts: fonts[key]=ImageFont.truetype(str(FONT/('DejaVuSans-Bold.ttf' if bold else 'DejaVuSans.ttf')),n)
    return fonts[key]
PAPER='#F4EEE1'; INK='#233F3C'; MUTED='#657875'; BLUE='#5AAFC8'; DARKBLUE='#337A96'; MINT='#7DAD94'; ACCENT='#DC7955'; GOLD='#E8B85C'; CREAM='#FBF8EF'
def rect(d,box,fill,r=0,outline=None,width=1):
    if r:d.rounded_rectangle(box,r,fill=fill,outline=outline,width=width)
    else:d.rectangle(box,fill=fill,outline=outline,width=width)
def line(d,pts,fill,w=3):d.line(pts,fill=fill,width=w,joint='curve')
def circle(d,x,y,r,fill,outline=None,w=1):d.ellipse((x-r,y-r,x+r,y+r),fill=fill,outline=outline,width=w)
def poly(d,pts,fill):d.polygon(pts,fill=fill)
def text(d,x,y,s,n=22,color=INK,bold=False,anchor=None):
    d.text((x,y),s,font=font(n,bold),fill=color,anchor=anchor)
def arrow(d,x,y,xx,yy,col=ACCENT,w=5):
    line(d,[(x,y),(xx,yy)],col,w)
    a=math.atan2(yy-y,xx-x); l=13
    poly(d,[(xx,yy),(xx-l*math.cos(a-.5),yy-l*math.sin(a-.5)),(xx-l*math.cos(a+.5),yy-l*math.sin(a+.5))],col)
def person(d,x,y,scale=1,shirt=MINT,arm=0):
    def p(a,b):return (x+a*scale,y+b*scale)
    # y is feet, articulated short arm and face
    line(d,[p(-10,-42),p(-13,-3)],INK,max(2,int(10*scale)))
    line(d,[p(10,-42),p(13,-3)],INK,max(2,int(10*scale)))
    rect(d,(*p(-22,-105),*p(22,-39)),shirt,max(1,int(12*scale)))
    line(d,[p(19,-91),p(34,-72-arm),p(48,-69-arm)],shirt,max(2,int(10*scale)))
    circle(d,*p(0,-125),17*scale,'#D5A481')
    d.arc((*p(-17,-142),*p(17,-108)),180,356,fill=INK,width=max(2,int(7*scale)))
def box3(d,x,y,w,h,depth,base,top,side):
    poly(d,[(x,y),(x+depth,y-depth),(x+w+depth,y-depth),(x+w,y)],top)
    poly(d,[(x+w,y),(x+w+depth,y-depth),(x+w+depth,y+h-depth),(x+w,y+h)],side)
    rect(d,(x,y,x+w,y+h),base)
def floor(d):
    poly(d,[(0,360),(250,245),(715,245),(960,360),(960,458),(0,458)],'#DED6C6')
    for i in range(5):line(d,[(i*220-100,458),(i*125+185,245)],'#CFC8B8',1)
    for y in [310,350,400,448]:line(d,[(0,y),(960,y)],'#CFC8B8',1)
def clock(d,x,y,p):
    circle(d,x,y,31,CREAM,INK,3)
    a=-math.pi/2+2*math.pi*p
    line(d,[(x,y),(x+19*math.cos(a),y+19*math.sin(a))],INK,3)
    line(d,[(x,y),(x,y-20)],ACCENT,3)
def tank(d,x,y,w,h,t):
    rect(d,(x,y,x+w,y+h), '#E4F0ED',12,INK,4)
    lvl=y+int(h*(.25+.28*t))
    rect(d,(x+5,lvl,x+w-5,y+h-5),BLUE,5)
    for i in range(9):
        xx=x+15+i*(w-30)/9; yy=lvl+5+3*math.sin(i+t*8)
        line(d,[(xx,yy),(xx+15,yy)],'#BCE4E8',2)
    return lvl
def pipe(d,pts,fill=DARKBLUE):
    line(d,pts,INK,21);line(d,pts,fill,13)
def flow(d,x,y,xx,yy,t,col=CREAM,num=5):
    for i in range(num):
        q=(i/num+t*.8)%1
        circle(d,x+(xx-x)*q,y+(yy-y)*q,4,col)
def water_scene(d,shot,p):
    if shot==0:
        floor(d); box3(d,150,170,370,185,70,'#D6C6AC','#F1DCC2','#AA9880')
        poly(d,[(130,170),(335,111),(570,170)],'#9F6E57')
        rect(d,(185,210,270,285),'#A7D4D9',4,INK,3)
        rect(d,(320,246,398,355),'#8FAD91',4)
        # cutaway sink and family
        box3(d,560,290,180,68,30,'#B6C5B5','#F4F0DF','#91A698')
        rect(d,(594,275,674,306),'#849C9B',8)
        line(d,[(635,280),(635,244),(661,244),(661,259)],INK,7)
        flow(d,661,259,661,285,p,BLUE,4)
        person(d,790,404,.8,ACCENT,15)
        # underground silhouette below ground
        tank(d,257,371,190,70,p*.5);pipe(d,[(350,371),(350,351),(580,351),(580,305)])
        text(d,257,448,'UNDERGROUND STORAGE',12,INK,True)
    else:
        # underground cross section, independent of measured quantity
        rect(d,(40,138,920,405),'#DCD1BA',18)
        for i in range(15):
            x=55+i*58;line(d,[(x,160),(x+48,160)],'#C6BBA5',3)
        lvl=tank(d,302,178,347,200,p if shot==1 else .45)
        pipe(d,[(70,205),(260,205),(260,235),(302,235)])
        pipe(d,[(649,322),(748,322),(748,210),(872,210)])
        flow(d,80,205,253,205,p);flow(d,655,322,743,322,p)
        arrow(d,85,180,233,180,DARKBLUE);arrow(d,760,180,870,180,DARKBLUE)
        text(d,89,139,'INFLOW  Qin',17,INK,True);text(d,738,139,'OUTFLOW  Qout',17,INK,True)
        for i in range(13):
            x=324+(i*43)%295; y=lvl+20+(i*31)%max(22,363-lvl-20)
            if i < 13-int(p*8):circle(d,x,y,5,GOLD)
        text(d,473,389,'Water level + residual chlorine',17,INK,True,'ma')
        clock(d,802,347,p)
def capsule(d,x,y,scale=1):
    rect(d,(x-32*scale,y-11*scale,x+32*scale,y+11*scale),CREAM,int(11*scale),INK,2)
    rect(d,(x-32*scale,y-11*scale,x,y+11*scale),ACCENT,int(10*scale))
def med_scene(d,shot,p):
    if shot==0:
        floor(d);box3(d,145,293,370,75,53,'#9FAF9F','#E1D9BB','#788E79')
        rect(d,(200,236,258,291),CREAM,7,INK,2);rect(d,(213,225,245,239),INK,4)
        capsule(d,300,271)
        rect(d,(370,245,410,288),'#AED1D5',5);line(d,[(373,265),(407,265)],BLUE,3)
        person(d,630,400,1.65,MINT,35*p)
        capsule(d,709,283-35*p,.6)
        clock(d,814,198,p)
        text(d,170,402,'A prescribed dose',19,INK,True)
    else:
        # bloodstream cutaway with coloured particles fading, no numeric dosage
        rect(d,(83,183,877,369),'#EBC0B3',85,ACCENT,4)
        rect(d,(103,201,857,351),'#F9DDD2',67)
        for i in range(12):
            x=126+(i*83+p*170)%690; y=225+(i*37)%92
            d.ellipse((x-15,y-9,x+15,y+9),fill='#D98678')
        n=15-int(9*p)+(6 if p>=.66 else 0)
        for i in range(n):
            x=136+(i*47+p*75)%670;y=217+(i*49)%114
            circle(d,x,y,6,DARKBLUE)
        capsule(d,163,150,1.1);arrow(d,164,164,164,208,DARKBLUE)
        if p>=.66:
            capsule(d,688,150,.8);arrow(d,688,163,688,209,DARKBLUE)
            text(d,595,127,'Extra-dose event',15,INK,True)
        clock(d,786,150,p)
        text(d,480,397,'Concentration declines between dose events',19,INK,True,'ma')
def co_scene(d,shot,p):
    floor(d);rect(d,(135,133,825,351),'#D9DDD0',12)
    # room with window / heater
    rect(d,(604,165,778,277),'#AFD3DC',4,INK,5)
    line(d,[(691,165),(691,277)],INK,4);line(d,[(604,221),(778,221)],INK,4)
    rect(d,(211,245,342,353),'#566E69',12)
    rect(d,(229,265,324,324),'#223E3C',9)
    for i in range(3):
        x=250+i*24; y=288+4*math.sin(p*10+i)
        poly(d,[(x-11,317),(x-5,y),(x+5,y-12),(x+11,317)],GOLD)
    person(d,490,390,1.08,'#C18D68',0)
    if shot==0:
        text(d,225,210,'Fuel-burning heater',18,INK,True)
        text(d,697,140,'Room window',14,INK,True,'ma')
        clock(d,860,214,p)
    else:
        # particles are visible conceptual markers: CO itself is invisible
        for i in range(18):
            x=316+(i*47+p*88)%400;y=177+(i*31+p*20)%112
            if i<8+int(p*10):
                circle(d,x,y,5,ACCENT)
        arrow(d,341,263,424,223,ACCENT)
        arrow(d,684,212,808,164,DARKBLUE)
        text(d,356,162,'SOURCE adds CO',17,ACCENT,True)
        text(d,750,303,'AIR OUT',15,DARKBLUE,True,'ma')
        text(d,480,425,'Dots represent invisible CO; not a measured concentration.',16,INK,False,'ma')
def oil_scene(d,shot,p):
    floor(d);box3(d,125,288,655,109,48,'#A9B6A7','#E7DFC9','#879887')
    # stove top, pan and handle
    rect(d,(265,255,650,328),'#536663',12)
    d.ellipse((315,218,605,319),fill='#263D3B')
    d.ellipse((326,226,594,301),fill=GOLD if shot==0 else ('#BF863D' if p>.55 else '#D4A34A'))
    line(d,[(592,269),(705,281)],INK,20)
    for i in range(6):
        x=355+i*43; y=245+7*math.sin(i+p*6)
        circle(d,x,y,3,CREAM)
    if shot==0:
        person(d,799,404,.95,ACCENT,12)
        text(d,352,170,'Cooking at home',21,INK,True)
    else:
        for i in range(3):
            x=395+i*60; y=199+8*math.sin(p*8+i)
            line(d,[(x,229),(x+8,y),(x,y-24)],ACCENT,4)
        for i in range(3):
            xx=192+i*230
            circle(d,xx,165,23,CREAM,INK,2)
            text(d,xx,165,str(i+1),19,INK,True,'mm')
            if i<2:arrow(d,xx+32,165,xx+185,165,INK,3)
        text(d,480,397,'Repeated heating cycles (conceptual)',19,INK,True,'ma')
SCENES={'water':water_scene,'medication':med_scene,'co':co_scene,'oil':oil_scene}
DATA={
'water':{
 'name':'WATER','accent':DARKBLUE,
 'titles':['What is hidden beneath our home?','Two changes, one tank','Turn the story into equations','Approximate the changing state','From model to MATLAB evidence'],
 'caption':['Stored water supplies ordinary household activities.','The tank reserve can fall; residual chlorine decays unnoticed.','V is tank volume; R is residual chlorine; k is a decay rate.','Euler, Heun and RK4 estimate the state at successive time steps.','Compare with exact values; find when a modelled reference limit is crossed.'],
 'eq':['dV/dt = Qin − Qout','dR/dt = −kR'],'eqnotes':['Inflow minus outflow','First-order chlorine decay'],
 'out':['Tank volume, V','Residual chlorine, R']},
'medication':{
 'name':'MEDICATION','accent':'#AD635F',
 'titles':['What happens after a dose?','Concentration changes with time','Turn the story into equations','Approximate the changing state','From model to MATLAB evidence'],
 'caption':['An educational model starts from a prescribed-dose concentration.','Elimination lowers concentration. A modelled extra dose adds a jump.','C is concentration; k is elimination; Vd is a model parameter.','Euler, Heun and RK4 approximate concentration between dose events.','MATLAB compares exact and numerical curves and checks thresholds.'],
 'eq':['dC/dt = −kC','ΔC = dose / Vd'],'eqnotes':['Between doses','Instantaneous educational jump'],
 'out':['Normal dose','Extra-dose event']},
'co':{
 'name':'INDOOR CO','accent':'#786788',
 'titles':['A hazard we cannot see','Source versus ventilation','Turn the story into an equation','Estimate state and accumulated exposure','From model to MATLAB evidence'],
 'caption':['A fuel-burning appliance can release invisible carbon monoxide.','A source adds CO; ventilation removes it in the simplified model.','S is generation, k is removal, and C is concentration.','ODE solvers estimate concentration; integration estimates the area.','MATLAB reports concentration, integrated exposure and threshold time.'],
 'eq':['dC/dt = S − kC','∫ C(t) dt'],'eqnotes':['Generation minus removal','Cumulative exposure in the model'],
 'out':['Concentration','Integrated exposure']},
'oil':{
 'name':'COOKING OIL','accent':'#A77D38',
 'titles':['The oil is used again','Why repeated heating matters','Turn the story into an equation','Estimate state and cumulative quality','From model to MATLAB evidence'],
 'caption':['Cooking oil experiences repeated heating and use.','The quality index is illustrative; oil colour is not a quality test.','Q is a modelled quality index; k is the degradation rate.','ODE solvers estimate quality; integration measures area under the curve.','MATLAB reports quality, cumulative quality index and threshold timing.'],
 'eq':['dQ/dt = −kQ','∫ Q(t) dt'],'eqnotes':['Quality decay (S = 0)','Cumulative quality index'],
 'out':['Quality index','Cumulative quality']}}
def graph(d,box,kind,p,accent,threshold=False,fill=False):
    x,y,xx,yy=box
    line(d,[(x,y),(x,yy),(xx,yy)],MUTED,2)
    # schematic geometry, no data or physical calculation
    coords={'rise':[(0,.85),(.2,.6),(.45,.4),(.7,.28),(1,.21)],
            'decay':[(0,.18),(.17,.39),(.38,.57),(.65,.72),(1,.82)],
            'jump':[(0,.25),(.25,.49),(.47,.63),(.48,.15),(.68,.40),(1,.63)],
            'volume':[(0,.2),(.25,.37),(.5,.54),(.75,.68),(1,.81)]}[kind]
    pts=[(x+a*(xx-x), y+b*(yy-y)) for a,b in coords]
    if fill:poly(d,[(x,yy),*pts,(xx,yy)],'#D9E5D5')
    if threshold:
        ty=y+(yy-y)*.59
        for k in range(int(x),int(xx),14):line(d,[(k,ty),(min(k+8,xx),ty)],ACCENT,2)
    n=max(2,min(len(pts),int(2+p*(len(pts)-1))))
    line(d,pts[:n],accent,5)
    if n==len(pts):
        for a,b in pts:circle(d,a,b,3,accent)
    text(d,xx,yy+7,'time →',12,MUTED,False,'ra')
    if threshold:text(d,xx-2,ty-14,'reference limit',10,ACCENT,False,'ra')
def model_scene(d,id,p):
    s=DATA[id]; accent=s['accent']
    for i,(eq,note) in enumerate(zip(s['eq'],s['eqnotes'])):
        x=55+i*438
        rect(d,(x,151,x+412,398),CREAM,14)
        rect(d,(x,151,x+412,158),accent)
        text(d,x+22,175,note,19,MUTED,True)
        text(d,x+206,245,eq,31,INK,True,'mm')
        kind=('volume' if i==0 else 'decay') if id=='water' else ('jump' if i==1 else 'decay') if id=='medication' else ('rise' if id=='co' else 'decay')
        graph(d,(x+46,291,x+366,367),kind,p,accent,fill=i==1 and id in ('co','oil'))
def method_scene(d,id,p):
    accent=DATA[id]['accent']
    # visually explain slope samples or area strips. All shapes are schematic.
    if id in ('water','medication'):
        methods=[('EULER','1 slope',1),('HEUN / RK2','2 slopes',2),('RK4','4 slopes',4)]
        for i,(name,note,n) in enumerate(methods):
            x=49+i*291;rect(d,(x,150,x+280,386),CREAM,12)
            text(d,x+18,171,name,20,accent,True)
            text(d,x+18,205,note,18,MUTED)
            a=x+36;b=x+244;y=340
            line(d,[(a,240),(a,y),(b,y)],MUTED,2)
            line(d,[(a,263),(a+70,283),(a+140,305),(b,317)],'#B3C0B6',4)
            for j in range(n):
                q=(j+1)/(n+1); xx=a+q*(b-a); yy=263+q*54
                if p>.06+j*.10:
                    circle(d,xx,yy,6,accent);arrow(d,xx-18,yy-6,xx+20,yy+7,accent,3)
            text(d,x+140,362,'step h →',15,MUTED,False,'ma')
    else:
        for i,(name,note) in enumerate([('TRAPEZOIDAL','Straight-sided strips'),('SIMPSON','Curved approximation')]):
            x=54+i*438
            rect(d,(x,150,x+413,392),CREAM,12)
            text(d,x+20,171,name,20,accent,True);text(d,x+20,204,note,16,MUTED)
            left=x+37;right=x+377;top=244;bottom=356
            line(d,[(left,top),(left,bottom),(right,bottom)],MUTED,2)
            # Hand-set, concave schematic curves, no underlying numerical model.
            heights=[80,45,24,13,8] if id=='co' else [8,43,64,75,80]
            coords=[(left+q*85,top+heights[q]) for q in range(5)]
            if i==0:
                for j in range(4):
                    if p>.06+j*.1:
                        x1,y1=coords[j];x2,y2=coords[j+1]
                        poly(d,[(x1,bottom),(x1,y1),(x2,y2),(x2,bottom)],'#D5E2D1')
                        line(d,[(x1,y1),(x1,bottom)],accent,1)
                line(d,coords,accent,4)
            else:
                # Smooth quadratic-looking pairwise graphic, not solver output.
                for j in (0,2):
                    x0,y0=coords[j];xm,ym=coords[j+1];x2,y2=coords[j+2]
                    control=2*ym-(y0+y2)/2
                    arc=[]
                    for k in range(25):
                        z=k/24
                        arc.append((x0+(x2-x0)*z,(1-z)**2*y0+2*(1-z)*z*control+z*z*y2))
                    if p>.06+j*.1:poly(d,[(x0,bottom),*arc,(x2,bottom)],'#D5E2D1')
                    line(d,arc,accent,4)
                    line(d,[(x0,y0),(x0,bottom)],accent,1)
            text(d,x+206,371,'area ≈ accumulated quantity',14,MUTED,False,'ma')
        text(d,480,421,'State curves: Euler  ·  Heun  ·  RK4',19,INK,True,'ma')
def output_scene(d,id,p):
    accent=DATA[id]['accent']
    rect(d,(54,151,906,412),INK,15)
    text(d,78,169,'MATLAB  /  NUMERICAL RESULTS',17,'#E2F0E1',True)
    for i,title in enumerate(DATA[id]['out']):
        x=80+i*405
        rect(d,(x,203,x+386,359),CREAM,9)
        text(d,x+15,214,title,17,INK,True)
        kind=('volume' if i==0 else 'decay') if id=='water' else ('decay' if i==0 else 'jump') if id=='medication' else ('rise' if id=='co' else 'decay')
        graph(d,(x+27,249,x+357,331),kind,p,accent,i==0 or id in ('water','medication'),i==1 and id in ('co','oil'))
    text(d,80,378,'EXACT REFERENCE',13,'#E2F0E1',True)
    text(d,307,378,'ERROR ANALYSIS',13,'#E2F0E1',True)
    text(d,525,378,'BISECTION  /  NEWTON–RAPHSON',13,'#E2F0E1',True)
    text(d,480,430,'Schematic preview  •  actual values appear in the MATLAB results below',15,MUTED,False,'ma')
CUTS=[0,5,11,17,24,30]
def render(id,t):
    data=DATA[id]; accent=data['accent']
    shot=next((i for i in range(5) if t<CUTS[i+1]),4)
    p=max(0,min(1,(t-CUTS[shot])/(CUTS[shot+1]-CUTS[shot])))
    im=Image.new('RGB',(W,H),PAPER);d=ImageDraw.Draw(im)
    # sparse header, large readable titles, persistent lower subtitle bar
    rect(d,(0,0,W,8),accent)
    text(d,42,25,'GHARSAFE  /  '+data['name'],15,accent,True)
    text(d,918,25,f'{shot+1} / 5',15,MUTED,True,'ra')
    text(d,42,58,data['titles'][shot],31,INK,True)
    if shot<2:SCENES[id](d,shot,p)
    elif shot==2:model_scene(d,id,p)
    elif shot==3:method_scene(d,id,p)
    else:output_scene(d,id,p)
    rect(d,(0,463,W,H),INK)
    rect(d,(42,478,47,513),accent)
    text(d,61,482,data['caption'][shot],17,CREAM,False)
    # timeline without real-world numeric data
    rect(d,(42,526,918,529),'#58706A')
    rect(d,(42,526,42+876*t/30,529),accent)
    return im
def encode(id):
    path=OUT/(id+'.mp4')
    cmd=['ffmpeg','-hide_banner','-loglevel','error','-y','-f','rawvideo','-pixel_format','rgb24','-video_size',f'{W}x{H}','-framerate',str(FPS),'-i','-','-c:v','libx264','-preset','fast','-crf','29','-pix_fmt','yuv420p','-movflags','+faststart','-an',str(path)]
    proc=subprocess.Popen(cmd,stdin=subprocess.PIPE)
    try:
        for f in range(30*FPS):proc.stdin.write(render(id,f/FPS).tobytes())
    finally:proc.stdin.close()
    if proc.wait():raise RuntimeError('ffmpeg failed')
    render(id,2.5).save(OUT/(id+'-poster.jpg'),quality=85,optimize=True)
    # Review contact sheet, outside shipped public files
    sheet=Image.new('RGB',(W*2,H*3),'#FFF')
    for i,t in enumerate([2.5,8,14,20.5,27.5]):sheet.paste(render(id,t),((i%2)*W,(i//2)*H))
    sheet.resize((1200,1012)).save('/tmp/gharsafe-'+id+'-sheet.jpg',quality=89)
    print(id,path.stat().st_size,flush=True)
if __name__=='__main__':
    for key in sys.argv[1:] or DATA:encode(key)
