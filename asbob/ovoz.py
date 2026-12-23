"""Hamma ovoz shu yerda sintez qilinadi -> ovoz/*.wav"""
import numpy as np, wave
S=22050; r=np.random.default_rng(3); t=lambda d:np.arange(int(S*d))/S
def lp(x,f):
    X=np.fft.rfft(x); q=np.fft.rfftfreq(len(x),1/S); return np.fft.irfft(X/(1+(q/f)**4),len(x))
def hp(x,f): return x-lp(x,f)
def save(n,x,v=.85):
    x=x/np.abs(x).max()*v; w=wave.open(f'ovoz/{n}.wav','wb'); w.setparams((1,2,S,0,'NONE','')); w.writeframes((x*32767).astype('<i2').tobytes()); w.close()
def noise(d): return r.standard_normal(int(S*d))
# davriy (loop) bo'lishi uchun FFT orqali filtrlangan shovqin o'zi uzluksiz
rain=hp(lp(noise(6),6000),500)*.6+lp(noise(6),300)*.8
save('yomgir',rain,.5)
T=t(3.5); save('momaqaldiroq',lp(noise(3.5),140)*np.exp(-T*1.1)*(1+.8*np.sin(T*9)**2)+lp(noise(3.5),900)*np.exp(-T*7)*.5)
T=t(.16); save('tuyoq',np.sin(2*np.pi*(95-260*T)*T)*np.exp(-T*38)+lp(noise(.16),900)*np.exp(-T*50)*.7)
T=t(.7); save('qilich',sum(np.sin(2*np.pi*f*T+i)*np.exp(-T*(9+i*3)) for i,f in enumerate((1730,2590,3410,4630,6120)))+hp(noise(.7),2500)*np.exp(-T*60)*2)
T=t(.3); save('siltash',hp(lp(noise(.3),2600),500)*np.sin(np.pi*T/.3)**3)
T=t(.45); save('kamon',np.sin(2*np.pi*170*T)*np.exp(-T*22)+hp(noise(.45),2500)*np.exp(-T*9)*.25)
T=t(.25); save('zarba',np.sin(2*np.pi*70*T)*np.exp(-T*20)+lp(noise(.25),700)*np.exp(-T*30))
T=t(2.4); f=146.8*(1+.004*np.sin(2*np.pi*5*T))*np.where(T<.25,.75+T,1); ph=2*np.pi*np.cumsum(f)/S
save('karnay',sum(np.sin(ph*k)/k**.8 for k in range(1,10))*np.minimum(T*7,1)*np.minimum((2.4-T)*2.5,1))
d=8; T=t(d); crowd=lp(hp(noise(d),250),1300)*(1+.4*np.sin(2*np.pi*T*3/d)+.3*np.sin(2*np.pi*T*7/d)); save('olomon',crowd,.45)
# nog'ora: 8 zarbli usul
d=4.8; x=np.zeros(int(S*d))
def hit(at,f,a,dec):
    T=t(.6); h=a*(np.sin(2*np.pi*(f*T+14*np.exp(-T*30)))*np.exp(-T*dec)+lp(noise(.6),1200)*np.exp(-T*60)*.3); i=(int(at*S)+np.arange(len(h)))%len(x); np.add.at(x,i,h)
for i,(f,a) in enumerate([(62,1),(120,.35),(120,.4),(62,.8),(120,.35),(62,.9),(120,.45),(120,.35)]*2): hit(i*.3,f,a,9 if f<100 else 16)
save('nogora',x,.7)
# menyu kuyi: past ovozli dutorsimon tovushlar (Karplus-Strong)
d=19.2; x=np.zeros(int(S*d))
def pluck(at,f,a):
    n=int(S/f); b=r.uniform(-1,1,n); o=np.empty(int(S*2.6)); 
    for k in range(0,len(o),n): m=min(n,len(o)-k); o[k:k+m]=b[:m]; b=.4985*(b+np.roll(b,1))
    i=(int(at*S)+np.arange(len(o)))%len(x); np.add.at(x,i,o*a*np.minimum(np.arange(len(o))[::-1]/2000,1))
D=146.83; sc=[1,1.0667,1.2,1.3333,1.5,1.6,1.8,2]
for i,n in enumerate([0,2,3,4,3,2,1,0,4,5,6,7,6,5,4,3,2,3,4,2,1,2,0,0,3,2,1,0,2,1,0,0]): pluck(i*.6,D*sc[n],.6); i%2 or pluck(i*.6,D/2,.45); i%4==2 and pluck(i*.6+.3,D*sc[n],.3)
save('kuy',lp(x,4000),.6)
