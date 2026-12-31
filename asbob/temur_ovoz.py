"""Temur va tarixiy sahna odamlarining ovozi (VoiceStudio dagi OmniVoice modeli; litsenziyasi notijorat) -> ovoz/g/<md5(kim+matn)>.mp3
<omnivoice, pyworld bor python> asbob/temur_ovoz.py <ishchi papka> [urug'] [md5 ...]     Matnlar: kod/sahnalar.gd
Model ohangni namunadan oladi: har odamning bitta namunasi balandligi, ohang kengligi va tezligi o'zgartirilib, hissiyot namunalariga aylantiriladi.
Temur namunasi egasi tanlagan "keksa, past" ovoz: bo'g'zi uzaytirilgan (yo'g'on), tinch gapda 105 Hz atrofida, baqirganda 1.6 barobar baland (2 barobarda "olg'a" so'zi buzilib ketardi)."""
import sys,os,json,re,hashlib,subprocess,time,numpy as np,soundfile as sf,pyworld as pw,torch
P=sys.argv[1]; URUG=int(sys.argv[2]) if len(sys.argv)>2 else 1; FAQAT=sys.argv[3:]
NAMUNA="Men Temurman. Yurtim parchalangan, elim esa kutyapti. Kuch adolatdadir! Bahodirlar, otlaningiz, tong otguncha Samarqandda bo'lamiz!"
# egasi -> [namuna fayli yoki yasash ta'rifi, urug', balandlik, bo'g'iz (kichik - yo'g'on)]
KIM=dict(temur=['3_keksa_past',0,.70,.89],sarkarda=['1_orta_yosh_past',0,.85,.95],sulton=['2_orta_yosh_juda_past',0,.95,.95],husayn=['4_orta_yosh_ortacha',0,.85,1.0],
 qariya=['male, elderly, moderate pitch',52,.85,1.0],yosh=['male, young adult, moderate pitch',61,.92,1.02],yov=['male, middle-aged, low pitch',73,.85,.93],elchi=['male, middle-aged, moderate pitch',84,.85,1.03],xalq=['male, young adult, low pitch',95,.85,.97])
# hissiyot -> [balandlik, ohang kengligi, yorqinlik dB/oktava, tezlik]
HISS=dict(tinch=[1,1,0,.95],jiddiy=[.97,.95,.5,.95],gurur=[1.07,1.25,1,.92],jahl=[1.36,1.5,4,1.08],baqir=[1.6,1.3,5,.92],gam=[.94,.6,-3,.84],quvonch=[1.2,1.35,2,1.03],hayrat=[1.35,1.5,2,1.0],qorquv=[1.4,1.3,2,1.12],ogriq=[1.1,1.0,1,.9],shubha=[.95,1.15,0,.9])
def matnlar():
    t=open('kod/sahnalar.gd').read(); L=[('temur',h,m) for m,h in re.findall(r'"((?:[^"])+)": "(\w+)"',t.split('const TEMUR')[1].split('static')[0])]
    for x in re.findall(r'"odam": \[(.*?)\], "gap": \[(.*?)\]\}',t.split('const S :=')[1].split('const TEMUR')[0],re.S):
        o=['temur']+re.findall(r'\["[^"]+", "\w+", [-\d.]+, [-\d.]+, "(\w+)"',x[0])
        L+=[(o[int(i)],h,m) for i,m,h in re.findall(r'\[(\d), "([^"]+)", "(\w+)", "\w+"\]',x[1])]
    return sorted(dict.fromkeys(L),key=lambda q:q[0]!='temur')
def nom(k,m): return hashlib.md5((k+m).encode()).hexdigest()[:12]
def buk(f0,f1,b,yog,k,yor,tez):
    x,sr=sf.read(f0); x=x.astype('f8'); f,t=pw.harvest(x,sr,f0_floor=50,f0_ceil=400); f=pw.stonemask(x,f,t,sr); sp=pw.cheaptrick(x,f,t,sr); ap=pw.d4c(x,f,t,sr); m=np.exp(np.log(f[f>0]).mean())
    n=sp.shape[1]; hz=np.arange(n)*sr/2/(n-1); ix=np.clip(np.arange(n)/yog,0,n-1); g=np.where(f>0,m*b*(np.maximum(f,1)/m)**k,0)
    S=np.exp(np.array([np.interp(ix,np.arange(n),np.log(r)) for r in sp]))*10**(yor*np.clip(np.log2(np.maximum(hz,100)/500),-1,2.5)/10); A=np.array([np.interp(ix,np.arange(n),r) for r in ap])
    i=np.arange(0,len(f),tez).astype(int); i=i[i<len(f)]; y=pw.synthesize(*map(np.ascontiguousarray,(g[i],S[i],A[i])),sr); sf.write(f1,y*.9/np.abs(y).max(),sr)
if __name__=='__main__':
    from omnivoice import OmniVoice
    L=matnlar(); print(len(L),'gap',flush=True); torch.set_num_threads(4); os.makedirs(P,exist_ok=True)
    M=OmniVoice.from_pretrained('k2-fsa/OmniVoice',device_map='cpu',dtype=torch.float32); pr={}
    def ayt(m,**k):
        torch.manual_seed(URUG); a=M.generate(text=m.replace("'","ʻ"),language='uz',num_step=24,**k)[0]; return a.cpu().numpy().squeeze() if hasattr(a,'cpu') else np.squeeze(a)
    for i,(k,h,m) in enumerate(L):
        n=nom(k,m); f=f'{P}/{n}.wav'
        if (os.path.exists(f) and not FAQAT) or (FAQAT and n not in FAQAT): continue
        t=time.time(); q=KIM[k]; r=f'{P}/r_{k}_{h}.wav'
        if not os.path.exists(r):
            asl=f'asbob/ovoz_namuna/{q[0] if q[1]==0 else k}.wav'
            if not os.path.exists(asl): sf.write(asl,ayt(NAMUNA,instruct=q[0]),24000)
            x=HISS[h]; buk(asl,r,q[2]*x[0],q[3],*x[1:])
        if r not in pr: pr[r]=M.create_voice_clone_prompt(r,NAMUNA)
        sf.write(f,ayt(m,voice_clone_prompt=pr[r]),24000)
        subprocess.run(['ffmpeg','-y','-v','error','-i',f,'-af','silenceremove=start_periods=1:start_threshold=-48dB,areverse,silenceremove=start_periods=1:start_threshold=-48dB,areverse,loudnorm=I=-16:TP=-1.5','-ac','1','-ar','24000','-b:a','48k',f'ovoz/g/{n}.mp3'],check=True)
        print(i,k,h,n,m,round(time.time()-t),'s',flush=True)
