"""Lab-sinxron: ovoz/g/*.mp3 dagi har tovush qachon aytilganini topadi -> malumot/lab.json. Aniq matn ma'lum (asbob/gap.py), shuning uchun
tovushlar yozuvning o'ziga majburiy moslanadi (CTC forced alignment, lucio/xls-r-uzbek-cv8, Apache-2.0; model o'yinga kirmaydi).
<torch va transformers bor python> asbob/lab.py <model papkasi>
Yozuv: nom -> [davomiyligi ms, "tovushlar", [boshlanishi 10 ms da...], [baland-pastligi 0..9...]]. Tovush harflari: kod/yuz.gd TOVUSH"""
import sys,json,re,subprocess,hashlib,numpy as np,torch
from concurrent.futures import ThreadPoolExecutor
P=sys.argv[1]; sys.argv[1:]=['.']; sys.path.insert(0,'asbob')
from gap import L
from temur_ovoz import matnlar
L=list(dict.fromkeys(L+[(k,m) for k,_,m in matnlar()])) # sahnalar va Temurning yangi gaplari
from transformers import Wav2Vec2ForCTC
V=json.load(open(P+'/vocab.json')); HZ=16000; QADAM=320/HZ
SINF=dict(a='a',e='e',i='i',o='o',u='u',b='m',p='m',m='m',f='f',v='f',w='f',t='t',d='t',n='t',l='t',r='r',s='s',z='s',c='x',j='x',k='k',g='k',q='k',x='k',h='h',y='y')
def tovush(m): # matn -> [(harflar soni, tovush)]; o' -> w, sh/ch -> x, ng -> k
    m=re.sub("[`‘’ʻʼ]","'",m.lower()); m=re.sub(r"[^a-z' ]"," ",m); m=re.sub(r"\s+"," ",m).strip(); H=[];T=[]; i=0
    while i<len(m):
        d=m[i:i+2]
        if d in("o'","g'"): T.append((len(H),'w' if d[0]=='o' else 'k')); H+=[d[0],'‘']; i+=2
        elif d in('sh','ch'): T.append((len(H),'x')); H+=list(d); i+=2
        elif m[i]==' ': H.append('|'); i+=1
        elif m[i]=="'": H.append('’'); i+=1
        else: T.append((len(H),SINF[m[i]])); H.append(m[i]); i+=1
    return H,T
def ol(n): return np.frombuffer(subprocess.run(['ffmpeg','-v','error','-i',f'ovoz/g/{n}.mp3','-ac','1','-ar',str(HZ),'-f','f32le','-'],capture_output=True,check=True).stdout,'f4')
def viterbi(E,H): # E: (vaqt, harf) log-ehtimol -> har harfning (boshi, oxiri) kadri
    s=[30]
    for h in H: s+=[V[h],30]
    s=np.array(s); n=len(s); D=np.full(n,-1e9); D[0],D[1]=E[0,30],E[0,s[1]]; B=np.zeros((len(E),n),'i1')
    for t in range(1,len(E)):
        a=np.stack([D,np.r_[-1e9,D[:-1]],np.r_[-1e9,-1e9,D[:-2]]]); a[2,(s==30)|(np.r_[0,0,s[:-2]]==s)]=-1e9; b=a.argmax(0); B[t]=b; D=a[b,np.arange(n)]+E[t,s]
    j=n-1 if D[n-1]>D[n-2] else n-2; bal=D[j]/len(E); y=np.zeros(len(E),int)
    for t in range(len(E)-1,-1,-1): y[t]=j; j-=int(B[t,j])
    return [(np.flatnonzero(y==2*k+1)[[0,-1]]) for k in range(len(H))],bal
def ishla(q):
    k,m=q; n=hashlib.md5((k+m).encode()).hexdigest()[:12]; x=ol(n); H,T=tovush(m.replace("[sigh] ",""))
    with torch.no_grad(): E=torch.log_softmax(M(torch.tensor((x-x.mean())/(x.std()+1e-7))[None]).logits[0],-1).double().numpy()
    g=''; o=-1
    for c in E.argmax(1):
        if c!=o and c!=30: g+=IV[c]
        o=c
    J,bal=viterbi(E,H); d=len(x)/HZ; e=np.sqrt(np.convolve(x**2,np.ones(320)/320,'same'))[::160]; e=e/np.quantile(e,.97) # har 10 ms da balandligi
    o=np.array([J[i][:].mean()*QADAM+.0125 for i,_ in T]); W=[]; r=[] # tovush o'rtasi; chegaralar: ikki o'rta orasi, lab yumilishi esa ovoz eng past joyda
    for i,(_,s) in enumerate(T):
        a=o[i]
        if s=='m': z=np.arange(max(0,int(a*100)-6),min(len(e),int(a*100)+5)); a=(z[e[z].argmin()]+.5)/100
        W.append(a)
    W=np.maximum.accumulate(np.array(W)); b=np.r_[max(0,W[0]-.07),(W[1:]+W[:-1])/2]; R=[]
    for i,(_,s) in enumerate(T):
        z=b[i+1] if i+1<len(b) else min(d,W[i]+.12); R.append([b[i],s])
        c=e[int(W[i]*100):int((W[i+1] if i+1<len(W) else d)*100)]; jim=np.flatnonzero(c<.05) # jimlik: og'iz tinadi
        if len(jim)>12: R.append([W[i]+jim[0]/100,'_']); b[i+1 if i+1<len(b) else i]=max(W[i]+jim[-1]/100,b[i+1] if i+1<len(b) else 0)
    R.append([min(d,W[-1]+.12),'_']); t=[int(round(a*100)) for a,_ in R]; t2=t[1:]+[int(d*100)]
    kuch=[int(np.clip(e[a:max(a+1,z)].max(initial=0)*9,0,9)) for a,z in zip(t,t2)]
    return n,[int(d*1000),''.join(s for _,s in R),t,kuch],(m,g,bal,W,[s for _,s in T],e)
def cer(a,b):
    D=np.arange(len(b)+1)
    for i,x in enumerate(a): N=np.r_[i+1,np.zeros(len(b),int)]; [N.__setitem__(j+1,min(D[j]+(x!=y),D[j+1]+1,N[j]+1)) for j,y in enumerate(b)]; D=N
    return D[-1]
if __name__=='__main__':
    IV={v:k for k,v in V.items()}; IV[0]=' '; torch.set_num_threads(4); M=Wav2Vec2ForCTC.from_pretrained(P).eval(); N=len(L); X=[ishla(q) for q in L]
    json.dump({n:v for n,v,_ in X},open('malumot/lab.json','w'),separators=(',',':'),ensure_ascii=False)
    tz=lambda s:re.sub("[^a-z ]","",s.lower()); c=[cer(tz(x[2][0]),tz(x[2][1])) for x in X]; h=sum(len(tz(x[2][0])) for x in X); print(N,'yozuv; tanish xatosi (CER)',round(sum(c)/h,3))
    # haqiqiy ovozda tekshiruv: lab undoshlarida ovoz pasayadi, unlilarda ko'tariladi
    u=[];l=[]
    for _,_,(m,g,bal,W,s,e) in X:
        for a,z in zip(W,s): v=e[min(int(a*100),len(e)-1)]; (u if z in'aeiouw' else l if z=='m' else []).append(v)
    print('balandlik: unli',round(float(np.mean(u)),2),'b/p/m',round(float(np.mean(l)),2)); f=sorted(zip([a/max(1,len(tz(x[2][0]))) for a,x in zip(c,X)],[x[2][0] for x in X],[x[2][1] for x in X]))[-8:]; [print(round(a,2),b,'|',g) for a,b,g in f]
