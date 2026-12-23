"""Ovozlar -> ovoz/*. python3 asbob/ovoz.py <papka>: jang tovushlari shu yerda sintez qilinadi; musiqa, tabiat va tuyoq
ElevenLabs sound-generation dan olingan mp3 lardan (papkada: mk mk2 mt mj ks tn gx qa qo fx1 nf)"""
import numpy as np, wave, sys, subprocess, os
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
T=t(.7); save('qilich',sum(np.sin(2*np.pi*f*T+i)*np.exp(-T*(9+i*3)) for i,f in enumerate((1730,2590,3410,4630,6120)))+hp(noise(.7),2500)*np.exp(-T*60)*2)
T=t(.3); save('siltash',hp(lp(noise(.3),2600),500)*np.sin(np.pi*T/.3)**3)
T=t(.45); save('kamon',np.sin(2*np.pi*170*T)*np.exp(-T*22)+hp(noise(.45),2500)*np.exp(-T*9)*.25)
T=t(.25); save('zarba',np.sin(2*np.pi*70*T)*np.exp(-T*20)+lp(noise(.25),700)*np.exp(-T*30))
T=t(2.4); f=146.8*(1+.004*np.sin(2*np.pi*5*T))*np.where(T<.25,.75+T,1); ph=2*np.pi*np.cumsum(f)/S
save('karnay',sum(np.sin(ph*k)/k**.8 for k in range(1,10))*np.minimum(T*7,1)*np.minimum((2.4-T)*2.5,1))
d=8; T=t(d); crowd=lp(hp(noise(d),250),1300)*(1+.4*np.sin(2*np.pi*T*3/d)+.3*np.sin(2*np.pi*T*7/d)); save('olomon',crowd,.45)
# musiqa va tabiat: ogg, uzluksiz aylanadi
P=sys.argv[1]
for a,n,q in(('mk','kuy1',3),('mk2','kuy2',3),('mt','kuy_tun',3),('mj','jang',3),('ks','kunduz',2),('tn','tun',2),('gx','gulxan',2)):
    subprocess.run(['ffmpeg','-y','-v','error','-i',f'{P}/{a}.mp3','-af','loudnorm=I=-18:TP=-2','-ar','44100','-c:a','libvorbis','-q:a',str(q),f'ovoz/{n}.ogg'],check=True)
# tuyoq: haqiqiy yozuvdan bittalab kesilgan zarblar + yerning past "dup" i. t: qattiq yer, o: o'tloq
def ol(f): return np.frombuffer(subprocess.run(['ffmpeg','-v','error','-i',f'{P}/{f}.mp3','-ac','1','-ar',str(S),'-f','s16le','-'],capture_output=True,check=True).stdout,'<i2')/32768.
def zarb(x,at,yum,f):
    e=np.abs(x); i=int((at-.05)*S); i+=np.argmax(np.convolve(e[i:i+int(.12*S)],np.ones(60)/60,'same')); i=max(0,i-int(.012*S)); n=int((.17 if yum else .14)*S); T=np.arange(n)/S
    y=x[i:i+n]*np.exp(-T*(13 if yum else 20)); y=y/np.abs(y).max(); y[:80]*=np.linspace(0,1,80); y=lp(y,1500 if yum else 3600)
    y=y/np.abs(y).max()*.75+np.sin(2*np.pi*(f*T-120*T*T))*np.exp(-T*30)*np.minimum(T*400,1)*(.75 if yum else .5); y[-200:]*=np.linspace(1,0,200); return y
A,B,C=ol('qa'),ol('qo'),ol('fx1')
for i,(x,at,f) in enumerate(((A,1.67,88),(A,2.03,96),(C,1.52,84),(C,2.41,92),(A,.55,100))): save(f't{i}',zarb(x,at,False,f),.8)
for i,(x,at,f) in enumerate(((B,.21,70),(B,1.92,76),(C,1.90,66),(C,1.39,73))): save(f'o{i}',zarb(x,at,True,f),.8)
save('pishqiriq',ol('nf'),.8)
