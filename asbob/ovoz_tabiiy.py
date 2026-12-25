"""Haqiqiy yozuvlardan o'yin ovozlari -> ovoz/*. python asbob/ovoz_tabiiy.py <manba papkasi>
Manbalar hammasi CC0 (litsenziya.txt): BigSoundBank (b/<raqam>.ogg) va OpenGameArt (f/, a/). Bir xil ovoz ketma-ket qaytmasligi uchun har zarbning bir necha varianti bor"""
import sys,glob,subprocess,wave,os,numpy as np
M=sys.argv[1].rstrip('/')+'/'; S=32000; g=np.random.default_rng(5)
def och(f,a=0,b=None):
    q=glob.glob(M+f,recursive=True); assert q,f
    x=np.frombuffer(subprocess.run(['ffmpeg','-v','error','-ss',str(a),*(['-t',str(b-a)] if b else []),'-i',sorted(q)[0],'-ac','1','-ar',str(S),'-f','f32le','-'],capture_output=True,check=True).stdout,'f4').astype(float); assert len(x)>200,f; return x
def flt(x,past=0,baland=0): # past: shundan yuqorisi kesiladi, baland: shundan pasti kesiladi
    X=np.fft.rfft(x,len(x)+S//4); q=np.fft.rfftfreq(len(x)+S//4,1/S)
    if past: X/=(1+(q/past)**4)
    if baland: X*=(q/baland)**4/(1+(q/baland)**4)
    return np.fft.irfft(X)[:len(x)]
def tez(x,k): return np.interp(np.arange(0,len(x)-1,k),np.arange(len(x)),x) # balandligi va uzunligi birga o'zgaradi
def bosh(x,oldi=.006): # jimlikni kesib, zarb boshidan boshlaydi
    e=np.convolve(np.abs(x),np.ones(64)/64,'same'); i=np.argmax(e>e.max()*.18); return x[max(0,i-int(oldi*S)):]
def qirq(x,d,oxir=.4,kir=.002): x=x[:int(d*S)].copy(); n=min(len(x),int(oxir*len(x))); x[len(x)-n:]*=np.cos(np.linspace(0,np.pi/2,n))**2; k=int(kir*S)+1; x[:k]*=np.linspace(0,1,k); return x
def ust(*q): # [(ovoz, kuch, kechikish)] ustma-ust
    n=max(len(x)+int(t*S) for x,_,t in q); y=np.zeros(n)
    for x,v,t in q: i=int(t*S); y[i:i+len(x)]+=x/np.abs(x).max()*v
    return y
def zal(x,d=.5,v=.25): # ochiq maydon va devor aks-sadosi
    n=int(d*S); h=flt(g.standard_normal(n)*np.exp(-np.arange(n)/S*6/d),3000); h/=np.sqrt((h**2).sum()); y=np.r_[x,np.zeros(n)]; m=len(y)+n; return y+v*np.fft.irfft(np.fft.rfft(x,m)*np.fft.rfft(h,m),m)[:len(y)]
def saqla(n,x,rms=.16,cho=.92): # hamma variant bir xil baland eshitiladi
    x=x-x.mean(); e=np.convolve(x**2,np.ones(1600)/1600,'same').max()**.5; x=x*rms/max(e,1e-9); x=np.tanh(x/cho)*cho if np.abs(x).max()>cho else x
    w=wave.open(f'ovoz/{n}.wav','wb'); w.setparams((1,2,S,0,'NONE','')); w.writeframes((x*32767).clip(-32767,32767).astype('<i2').tobytes()); w.close(); print(f'{n} {len(x)/S:.2f}s',end='; ')
def aylana(x,o): n=int(o*S); y=x[:-n].copy(); k=np.linspace(0,1,n)**.5; y[:n]=y[:n]*k+x[-n:]*k[::-1]; return y # oxiri boshiga silliq ulanadi
def ogg(n,x,rms,q=3,sr=32000):
    x=x-x.mean(); x=x*rms/np.sqrt((x**2).mean()); x=np.tanh(x/.95)*.95; subprocess.run(['ffmpeg','-y','-v','error','-f','f32le','-ar',str(S),'-ac','1','-i','-','-ar',str(sr),'-c:a','libvorbis','-q:a',str(q),f'ovoz/{n}.ogg'],input=x.astype('<f4').tobytes(),check=True); print(f'{n} {len(x)/S:.1f}s {os.path.getsize(f"ovoz/{n}.ogg")//1000}k',end='; ')
hit=lambda i:bosh(och(f'a/independent_nu_ljudbank-hits_and_punches/hits/hit{i:02d}.mp3.flac')); yog=lambda n:bosh(och(f'a/independent_nu_ljudbank-wood*/**/{n}.mp3.flac')); tig=lambda i:bosh(och(f'a/weapons-apparel/sfx/sword-knife-clash-{i:02d}.wav')); sn=lambda i:bosh(och(f'a/sword_clash*/**/sword_clash.{i}.ogg')); kes=lambda:bosh(och('b/0127.ogg'))
yel=lambda n:bosh(och(f'a/yelling*/**/{n}.wav')); tk=lambda f,t:bosh(och(f,t-.02,t+.35))
# --- jang
for k,(a,b,v) in enumerate(((35,1,1.),(12,2,.94),(41,3,1.05),(9,4,.9),(17,5,1.),(10,6,.96),(33,9,1.08),(5,10,.92))): saqla(f'qilich{k}',qirq(ust((flt(tez(tig(a),v),9000),1,0),(flt(sn(b),6500),.55,0),(flt(hit(20+k),500),.35,0)),1.0,.75),.17) # po'lat jarangi + zarb tanasi
for k,(a,b,v) in enumerate((('impactwood23',14,.8),('impactwood24',33,.85),('impactwood09',34,.78),('impactwood22',3,.9),('impactwood17',40,.82))): saqla(f'qalqon{k}',qirq(ust((tez(yog(a),v),1,0),(flt(tez(tig(b),.72),4200),.42,.002),(flt(hit(10+k),320),.7,0)),.7,.8),.19)
for k,(a,v) in enumerate(((18,.8),(31,.8),(25,.85),(6,.82),(32,.88),(35,.8))): saqla(f'tan{k}',qirq(ust((flt(tez(hit(a),v),3800),1,0),(flt(bosh(och(f'b/{(444,806,2460,2466,105,2467)[k]:04d}.ogg'))[:S//2],3000),.8,.004),(flt(tez(kes(),.7),2200),.2,.012)),.5,.75),.18) # go'sht va kiyimga tekkan zarb
for k,(i,v) in enumerate(((1795,1.),(1796,1.1),(1798,.95),(1800,1.),(1801,1.12),(1802,.85))): saqla(f'siltash{k}',qirq(flt(tez(och(f'b/{i}.ogg'),v),7000,120),.8,.3,.02),.13)
kz=bosh(och('a/battle_sound_effects_0/**/Bow.wav')); ar=tk('b/0549.ogg',.72)
for k,v in enumerate((1.,.9,1.1)): saqla(f'kamon{k}',qirq(ust((flt(tez(kz,v),5000),1,0),(tez(ar,v),.6,.01),(flt(tez(och('b/1797.ogg',.12),1.5),6000),.35,.03)),.5,.6),.15)
for k,t in enumerate((.17,.82,1.63,4.66)): saqla(f'oq{k}',qirq(ust((tk('b/0548.ogg',t),1,0),(flt(hit(28+k),900),.5,0)),.3,.6),.15) # o'q sanchildi
for k,(i,v) in enumerate(((1797,1.7),(1799,1.55),(1802,1.4))): saqla(f'oqv{k}',qirq(flt(tez(och(f'b/{i}.ogg'),v),8000,900),.4,.4,.03),.10) # o'q yondan g'uvillab o'tdi
gr=lambda a,b:och('f/death%20pain%20grunts.wav',a,b)
for k,(x,v) in enumerate(((gr(.5,1.8),1.),(gr(8.3,9.1),.95),(gr(10.2,12.),1.04),(gr(14.4,16.),.97),(gr(20.4,21.6),1.),(gr(23.8,25.6),.93),(gr(31.5,32.5),1.05),(gr(47.4,48.8),1.),(yel('yell5'),.94),(yel('yell7'),1.),(yel('3yell7'),.92),(yel('3yell12'),.98))): saqla(f'dod{k}',qirq(zal(flt(tez(x,v),5200),.35,.18),1.5,.35,.01),.13)
nr=['yell11','3yell9','3yell2','yell12','3yell6','3yell15','yell4','2yell11']
for k,n in enumerate(nr): saqla(f'nara{k}',qirq(zal(flt(tez(yel(n),.88+.03*(k%4)),5200),.5,.25),2.,.35,.01),.13)
YL=[yel(os.path.basename(f)[:-4]) for f in sorted(glob.glob(M+'a/yelling*/**/*yell*.wav',recursive=True)) if '/._' not in f]; YL=[y[:int(2.6*S)]/np.abs(y).max() for y in YL]
def olomon(d,n,v0,v1,past): # n kishining baqirig'i, har biri har xil balandlikda va masofada
    y=np.zeros(int(d*S))
    for _ in range(n):
        x=tez(YL[g.integers(len(YL))],g.uniform(v0,v1)); r=g.uniform(.15,1); x=flt(x,past*(.35+.65*r))*r; i=int(g.integers(len(y))); j=(i+np.arange(len(x)))%len(y); y[j]+=x
    return y
OM=[och('b/0108.ogg',8.5,17.8),och('b/3383.ogg',52.3,61.6),och('b/3385.ogg',28.8,38.1),och('b/3390.ogg',70,79.3)] # haqiqiy olomon yozuvlari
def xalq(d): # yozuvlar turli balandlikda va teskari: so'z tushunilmaydi, faqat hayqiriq qoladi
    n=int(d*S); y=np.zeros(n)
    for v in(.74,.84,.93):
        for i,x in enumerate(OM):
            x=tez(x,v)[:n+S]; x=x[::-1] if i or v==.84 else x; x=x/np.sqrt((x**2).mean()); q=len(x)-n
            if q<=0: x=aylana(np.tile(x,int(np.ceil((n+S)/len(x))+1)),1.)[:n]; q=0
            y+=np.roll(x[:n],int(g.integers(n)))*(1.6 if i==0 else .7)
    return y/np.sqrt((y**2).mean())
r1=lambda y:y/np.sqrt((y**2).mean())
for k in range(2): # hujum paytidagi yuzlab kishining narasi: ko'tariladi, pasayadi
    y=r1(olomon(4.,70,.8,1.08,4200))*.6+flt(xalq(4.),4500); t=np.linspace(0,1,len(y)); saqla(f'sur{k}',zal(y*np.minimum(1,t*7)*np.minimum(1,(1-t)*2.2)**1.3,.8,.35),.15)
y=r1(olomon(3.6,30,.92,1.25,4800))*.4+flt(xalq(3.6),5200); t=np.linspace(0,1,len(y)); saqla('olqish',zal(ust((y*np.minimum(1,t*8)*np.minimum(1,(1-t)*1.8),1,0),(flt(och('b/3515.ogg',20,23.6),3000),.25,0)),.6,.3),.13)
for k,(f,a,b,v) in enumerate((('b/0284.ogg',0,1.7,1.),('b/0863.ogg',.1,1.5,.97),('b/0859.ogg',.2,1.9,1.),('b/0859.ogg',6.45,8.3,.95),('b/1541.ogg',0,1.1,1.))): saqla(f'kishna{k}',qirq(zal(tez(och(f,a,b),v),.4,.15),2.,.25,.01),.14)
for k,i in enumerate((285,286,287)): saqla(f'pishqiriq{k}',qirq(flt(och(f'b/{i:04d}.ogg'),6000),.9,.35,.01),.13)
for k,(a,b) in enumerate(((9.95,13.8),(1.7,5.6))): saqla(f'karnay{k}',qirq(zal(och('f/war_horns.wav',a,b),.9,.25),4.4,.35,.04),.17)
# --- qamal
boom=och('f/nenadsimic__muffled*.ogg')
R=[bosh(och(f'a/sfx_breaking_and_falling/**/bfh1_rock_{n}.ogg')) for n in('breaking_01','breaking_02','breaking_03','falling_09','falling_03','falling_05')]
for k in range(3): saqla(f'tosh{k}',qirq(zal(ust((flt(tez(boom,.9+.12*k),900),1,0),(tez(R[k],.62),.8,.0),(tez(R[3+k],.55),.5,.12),(flt(och('b/1022.ogg',(10.1,11.7,14.95)[k],(11.,12.6,15.8)[k]),5000),.4,.3)),.9,.3),2.4,.55),.2) # manjaniq toshi devorga tegdi
for k,(a,b) in enumerate((('impactwood23','impactwood09'),('impactwood24','impactwood25'))): saqla(f'taran{k}',qirq(zal(ust((tez(yog(a),.55),1,0),(flt(tez(boom,1.1),500),.8,0),(tez(yog(b),.7),.5,.05),(flt(och('b/0538.ogg',(27.2,34.4)[k],(27.7,35.2)[k]),4000),.35,.1)),.7,.25),1.6,.5),.2) # qo'chqorbosh darvozaga urildi
saqla('manjaniq0',qirq(ust((tez(yog('crack08'),.6),.7,0),(tez(och('b/1801.ogg'),.6),.9,.1),(tez(yog('impactwood17'),.6),1,.42)),1.6,.4),.17)
# --- ob-havo
for k,(f,a,b) in enumerate((('b/2718.ogg',2.6,10.),('b/3115.ogg',2.6,9.),('b/3114.ogg',.6,8.))): saqla(f'momaqaldiroq{k}',qirq(flt(och(f,a,b),2600),7.,.5,.05),.2)
ogg('yomgir',aylana(np.clip(flt(och('b/1019.ogg',40,56),7000,120),-.25,.25),3.),.09)
ogg('daryo',aylana(flt(och('b/1354.ogg',5,19),6000,90),3.),.09); ogg('favvora',aylana(flt(och('b/0913.ogg',4,14),6500,120),2.),.08)
# --- jang shovqini va bozor: fon bo'lib aylanadi
D=18; y=r1(r1(olomon(D,110,.8,1.05,2600))*.45+flt(xalq(D),3600)); z=np.zeros_like(y)
def sep(x,v): i=int(g.integers(len(z))); j=(i+np.arange(len(x)))%len(z); z[j]+=flt(x/np.abs(x).max(),g.uniform(1800,4500))*v*g.uniform(.3,1)
for _ in range(70): sep(tez(sn(int(g.integers(1,11))) if g.random()<.4 else tig(int(g.choice([35,12,41,9,17,10,33,5]))),g.uniform(.8,1.1))[:S],1.)
for _ in range(40): sep(tez(hit(int(g.integers(1,37))),g.uniform(.6,.9)),1.2)
for _ in range(7): sep(tez(och('b/0859.ogg',.2,1.9) if g.random()<.5 else och('b/0284.ogg'),g.uniform(.92,1.05)),1.6)
for _ in range(60): sep(flt(tk('b/0611.ogg',float(g.choice([.32,2.44,4.96,6.,8.21,9.16,9.96,11.6]))),0,160),.3)
ogg('olomon',flt(y+r1(z)*.45,5200,110),.13,3)
b1=och('b/2729.ogg',20,48); b2=och('b/2728.ogg',60,88)[::-1]; b3=tez(och('b/2730.ogg',90,118),.92)[::-1]; n=min(map(len,(b1,b2,b3))); f=lambda x:x[:n]/np.sqrt((x[:n]**2).mean()) # teskari aylangan nutq: g'ovur bor, begona tildagi so'z tushunilmaydi
ogg('bozor',aylana(flt(f(b1)[::-1]*.6+f(b2)*.8+f(b3)*.7,3400,110),4.),.10,2)
dr=och('f/horde_war_drums*.wav'); ogg('nogora',dr,.16,4)
# --- eshik, qadam, tuyoq, ko'cha
E=lambda i:och(f'a/qubodup-DoorSet/**/qubodup-DoorOpen{i:02d}.flac'); C=lambda i:och(f'a/qubodup-DoorSet/**/qubodup-DoorClose{i:02d}.flac'); K=lambda n:och(f'a/RPGsounds_Kenney/**/{n}.ogg')
gic=lambda a,b,v:flt(tez(och('b/0538.ogg',a,b),v),4200,90)
saqla('eshik0',qirq(ust((bosh(K('metalLatch')),.6,0),(bosh(E(5)),.8,.1),(gic(2.9,4.3,.9),.5,.16)),1.7,.35),.13); saqla('eshik1',qirq(ust((bosh(K('doorOpen_1')),.7,0),(bosh(E(7)),.8,.08),(gic(22.5,23.7,.95),.5,.18)),1.6,.35),.13)
for k,i in enumerate((6,9)): saqla(f'eshyop{k}',qirq(ust((bosh(C(i)),1,0),(bosh(K(f'doorClose_{k+1}')),.7,.02),(flt(hit(12+k),300),.5,.02)),1.1,.4),.15)
for k,(a,b,c) in enumerate(((.32,2.44,4.96),(6.,8.21,9.16),(9.96,11.6,1.79),(2.44,8.74,5.49))): saqla(f'o{k}',qirq(ust((flt(tk('b/0611.ogg',a),2200),1,0),(flt(tk('b/0611.ogg',b),900),.4,.004)),.24,.7),.16) # o'tloq va tuproq
for k,(a,b) in enumerate(((2.,3.54),(5.08,4.32),(8.18,2.77),(5.84,7.84),(2.,7.42))): saqla(f't{k}',qirq(ust((flt(tk('b/0496.ogg',a),4200),1,0),(flt(tk('b/0611.ogg',(8.21,6.,11.6,4.96,.32)[k]),700),.6,0)),.24,.7),.16) # tosh va qattiq yo'l
for k,n in enumerate(('08','01','04')): saqla(f'qt{k}',qirq(zal(flt(bosh(K('footstep'+n)),4600),.4,.18),.6,.6),.14)
for k in range(3): saqla(f'qg{k}',qirq(flt(bosh(och(f'a/footsteps/**/step_cloth{k+1}.ogg')),2200),.35,.5),.12)
for k,(f,t) in enumerate((('b/0854.ogg',1.57),('b/0854.ogg',21.58),('b/1253.ogg',12.11),('b/1253.ogg',13.12))): saqla(f'qy{k}',qirq(ust((flt(och(f,t-.12,t+.25),6000),1,0),(flt(bosh(och('a/Fantozzi*/**/Fantozzi-SandL1.flac')),2500),.6,.05)),.36,.5,.02),.11) # o't ustida qadam
for n,m in(('qinol0','knife-unsheathe-04'),('qinol1','seax-unsheathe-03'),('qinsol0','seax-sheathe-01'),('qinsol1','seax-sheathe-05')): saqla(n,qirq(bosh(och(f'a/weapons-apparel/sfx/{m}.wav')),.6,.35),.12) # qilich qindan chiqdi, qiniga kirdi
for k in range(2): saqla(f'tanga{k}',qirq(ust((tez(bosh(och('a/80-CC0-RPG-SFX_0/**/item_coins_01.ogg')),1+.08*k),1,.1*k),(bosh(och('a/80-CC0-RPG-SFX_0/**/item_coins_02.ogg')),.6,.12*(1-k))),1.,.3),.14)
for k,t in enumerate((1.21,5.66,16.04)): saqla(f'sandon{k}',qirq(zal(flt(och('b/3590.ogg',t-.02,t+.9),6000),.4,.15),1.2,.7),.12) # temirchi bolg'asi
saqla('xoroz0',qirq(zal(och('b/0440.ogg',.2,2.1),.7,.25),2.4,.2,.02),.12); saqla('xoroz1',qirq(zal(och('b/0474.ogg',12.6,14.3),.7,.25),2.2,.3,.02),.12)
for k,i in enumerate((2347,2350)): saqla(f'qoy{k}',qirq(flt(och(f'b/{i}.ogg'),5500),1.6,.3,.02),.12)
print()
