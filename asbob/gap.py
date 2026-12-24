"""Odamlar va Temurning o'zbekcha ovozi (ElevenLabs, eleven_v4) -> ovoz/g/<md5(kim+matn)>.mp3. python3 asbob/gap.py <vaqtinchalik papka>
O'yin matnni o'zi topadi: kod/ovoz.gd gap(). Matn o'zgarsa, shu yerda ham o'zgartiring: faqat yangi matn yuklanadi"""
import sys,os,json,hashlib,subprocess,time,requests
from concurrent.futures import ThreadPoolExecutor
V=dict(savdogar='JBFqnCBsd6RMkjVDRZzb',chopon='pqHfZKP75CvOlQylNhV4',soqchi='N2lVS1w4EtoT3dr4eOWO',temur='pNInz6obpgDQGcFmaJgB',vazir='onwK4e9ZLuTAKqWW03F9',sarkarda='nPczCjzI2devNBz1zQrb')
J=json.load(open('malumot/joylar.json'))['joy']
TOMON=("sharq","janubi-sharq","janub","janubi-g'arb","g'arb","shimoli-g'arb","shimol","shimoli-sharq")
hamma=["Bu atrofda yo'llar tinch.","qaroqchilar yuribdi.","yov otliqlari yuribdi.","Xayr, amir! Yo'lingiz bexatar bo'lsin!"]+[f"Ehtiyot bo'ling: {t} tomonda" for t in TOMON]
xalq=["Assalomu alaykum, amir!","Yo'lingiz oq bo'lsin!","Xudo yor bo'lsin!","Ehtiyot bo'ling!","Qaroqchilar! Qoching!","Amir, qaroqchilardan qutqaring!","Molimizni olib ketishdi!","Yo'q amir, bolalarim kutyapti.","Siz bilanman, amir!"]
L=[(k,m) for k in('savdogar','chopon','soqchi') for m in hamma]+[(k,m) for k in('savdogar','chopon') for m in xalq]
L+=[('savdogar',f"{j['nom']} tomon ketyapmiz.") for k,j in J.items() if k not in('qaroqchi','soliqchi','ilyos','husayn')]+[('savdogar',m) for m in("Mana, bojimizni oling.","Xudodan qo'rqing, amir!")]
L+=[('chopon',"Qo'y boqib yuribman, amir.")]+[('soqchi',m) for m in("Qaroqchilarni uring!","Ular ko'p, chekinamiz!","Bu Temur! Shaharga xabar bering!","To'xtang, kimsiz?","Yo'lingiz ochiq bo'lsin, amir!","Biz shahar soqchilarimiz.")]
L+=[('temur',m) for m in("Olg'a! Hujum!","To'xtang! Turib himoyalaning!","Ortimdan yuring!","Chekinamiz!","Shu yerda dam olamiz.","Qani, ketdik!")]
L+=[(k,m) for k in('vazir','chopon','sarkarda') for m in("Amirim, xizmatingizdaman.","Buyuring, amirim.","Vaziyatni aytib beray.")] # saroy (kod/saroy.gd _ovoz)
L+=[('chopon',"Xush kelibsiz, amirim."),('sarkarda',"Qo'shin tayyor, amirim!"),('soqchi',"Siz uchun jonim fido!"),('savdogar',"Hukmdorimdan salom, amir."),('soqchi',"Assalomu alaykum, amir!")]
os.makedirs('ovoz/g',exist_ok=True); T=sys.argv[1]; s=requests.Session()
def yasa(q):
    k,m=q; n=hashlib.md5((k+m).encode()).hexdigest()[:12]; f=f'ovoz/g/{n}.mp3'
    if os.path.exists(f): return 0
    for i in range(6):
        r=s.post(f'https://api.elevenlabs.io/v1/text-to-speech/{V[k]}?output_format=mp3_44100_128',json=dict(text=m,model_id='eleven_v4',language_code='uz'),timeout=60)
        if r.status_code==200: break
        if r.status_code!=429: return f'{r.status_code} {r.text[:200]}'
        time.sleep(2+2*i)
    else: return '429'
    open(f'{T}/{n}.mp3','wb').write(r.content)
    subprocess.run(['ffmpeg','-y','-v','error','-i',f'{T}/{n}.mp3','-af','silenceremove=start_periods=1:start_threshold=-45dB,areverse,silenceremove=start_periods=1:start_threshold=-45dB,areverse,loudnorm=I=-17:TP=-2','-ac','1','-ar','24000','-b:a','40k',f],check=True); return len(m)
if __name__=='__main__':
    n=int(sys.argv[2]) if len(sys.argv)>2 else None; print(len(L),'gap',sum(len(m) for _,m in L),'harf')
    with ThreadPoolExecutor(3) as e: R=list(e.map(yasa,L[:n]))
    print(sum(x for x in R if isinstance(x,int)),'harf yuklandi',[x for x in R if isinstance(x,str)][:3])
