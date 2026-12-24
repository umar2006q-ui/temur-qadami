"""Saroy va menyu ovozlari -> ovoz/*.wav, hammasi sintez. python3 asbob/ovoz_saroy.py"""
import numpy as np, wave
S=22050; r=np.random.default_rng(11); t=lambda d:np.arange(int(S*d))/S
def lp(x,f):
    X=np.fft.rfft(x); q=np.fft.rfftfreq(len(x),1/S); return np.fft.irfft(X/(1+(q/f)**4),len(x))
def hp(x,f): return x-lp(x,f)
def noise(d): return r.standard_normal(int(S*d))
def save(n,x,v=.8):
    x=x-x.mean(); x=x/np.abs(x).max()*v; w=wave.open(f'ovoz/{n}.wav','wb'); w.setparams((1,2,S,0,'NONE','')); w.writeframes((x*32767).astype('<i2').tobytes()); w.close()
def chet(x,b=60,o=600): x=x.copy(); x[:b]*=np.linspace(0,1,b); x[-o:]*=np.linspace(1,0,o); return x
def aks(x,d,k,uz): # xona aks-sadosi: tarqoq so'nuvchi shovqin bilan o'ram
    T=t(uz); h=lp(noise(uz),3200)*np.exp(-T*d); h[0]=0; h/=np.sqrt((h**2).sum()); n=len(x)+len(h); y=np.fft.irfft(np.fft.rfft(x,n)*np.fft.rfft(h,n),n); y[:len(x)]+=x/k; return y
# qadam: poshna va panja alohida tegadi. qt: tosh, qg: gilam
for i in range(3):
    T=t(.22); x=np.zeros(len(T))
    for at,g in ((0,1),(.055+.01*i,.6)):
        n=int(at*S); q=T[:len(T)-n]
        x[n:]+=g*(hp(lp(noise(.22),2600+300*i),350)[:len(q)]*np.exp(-q*95)+np.sin(2*np.pi*(150+14*i)*q)*np.exp(-q*70)*.7)
    save(f'qt{i}',chet(aks(x,16,.55,.35)),.7)
    save(f'qg{i}',chet(lp(noise(.2),420+60*i)*np.exp(-t(.2)*26)*np.minimum(t(.2)*90,1)),.6)
# eshik: og'ir yog'och g'ijirlashi (tutilib-sirpanish) va tavaqa tegishi
T=t(1.3); f=95+70*np.sin(np.pi*T/1.3)**2+8*lp(noise(1.3),9)*6; ph=np.cumsum(f)/S; puls=np.maximum(0,1-(ph%1)*9)
g=puls*(.5+.5*np.sin(np.pi*T/1.25)**2)*(T<1.05); g=hp(lp(g,2100),260)+.6*np.sin(2*np.pi*430*T)*lp(g,300)
d=np.zeros(len(T)); n=int(1.02*S); q=T[:len(T)-n]; d[n:]=np.sin(2*np.pi*78*q)*np.exp(-q*22)+lp(noise(1.3),600)[:len(q)]*np.exp(-q*40)*.6
save('eshik',chet(aks(g/np.abs(g).max()*.55+d,9,.6,.5)),.75)
# tanga: bir nechta tanganing jaranglashi
T=t(.8); x=np.zeros(len(T))
for k in range(7):
    n=int((.02+k*.045+r.random()*.03)*S); q=T[:len(T)-n]; b=2600+r.random()*2100
    x[n:]+=(.6+.4*r.random())*sum(np.sin(2*np.pi*b*m*q+m)*np.exp(-q*(26+9*j))/(j+1) for j,m in enumerate((1,1.51,2.27,2.9)))
save('tanga',chet(x),.6)
# muhr: qog'oz shitirlashi va yog'och muhr zarbi
T=t(.6); x=hp(noise(.6),1800)*np.maximum(0,lp(noise(.6),28)*14)*(T<.33)*.25; n=int(.36*S); q=T[:len(T)-n]; x[n:]+=np.sin(2*np.pi*105*q)*np.exp(-q*34)+lp(noise(.6),1500)[:len(q)]*np.exp(-q*70)*.8
save('muhr',chet(x),.75)
# bosish: tugma ovozi, yog'och va mis
T=t(.16); save('bosish',chet(np.sin(2*np.pi*620*T)*np.exp(-T*60)+.35*np.sin(2*np.pi*1870*T)*np.exp(-T*45)+lp(noise(.16),3000)*np.exp(-T*260)*.5),.5)
# olqish: ko'p qarsak
T=t(2.6); x=np.zeros(len(T))
for k in range(210):
    n=int(np.clip(r.normal(1.05,.55),0,2.4)*S); q=t(.05); c=hp(lp(noise(.05),1500+1600*r.random()),500)*np.exp(-q*110); m=min(len(c),len(x)-n); x[n:n+m]+=c[:m]*(.3+.7*r.random())
save('olqish',chet(aks(x,6,.5,.5),60,4000),.6)
# davomiy: favvora (tomchilar) va zal (katta xona g'uvillashi, uzoq g'o'ng'ir). Aylanib uzilmaydi: tomchi oxiridan boshiga o'raladi
d=6; N=int(S*d); x=hp(lp(noise(d),5200),900)*.12+hp(lp(noise(d),900),250)*.1
for k in range(900):
    q=t(.05); f=500+1500*r.random()**2; c=np.sin(2*np.pi*(f*q+f*4*q*q))*np.exp(-q*(70+60*r.random()))*r.random()**2; i=(r.integers(N)+np.arange(len(c)))%N; x[i]+=c*.6
save('favvora',x,.5)
d=8; T=t(d); x=lp(hp(noise(d),60),240)+.35*lp(hp(noise(d),250),700)*(1+.6*np.sin(2*np.pi*T*2/d))*(1+.5*np.sin(2*np.pi*T*5/d+1)); save('zal',x,.35)
