"""Import qilingan etc2 teksturalarni siqadi: siqiq/<nom>.z (kod/siqiq.gd ochadi). chiqar.sh ishlatadi; ro'yxat export_presets.cfg dagi exclude_filter bilan bir xil"""
import glob,os,re,struct,brotli # pip install brotli: zlib'dan 15% kichik, sifat o'zgarmaydi
from multiprocessing import Pool
os.makedirs('siqiq',exist_ok=True) # bori (asl_import.gd oldingi paketlardan olgani) qoladi, faqat yetishmagani siqiladi
FL=re.search(r'exclude_filter="(.*?)"',open('export_presets.cfg').read())[1]; nomlar=re.findall(r'rasm/([\w.]+)',FL); ish=[]
for n in [n for n in re.findall(r'malumot/([\w.]+)',FL) if not os.path.exists(f'siqiq/{n}.z')]: x=open(f'malumot/{n}','rb').read(); open(f'siqiq/{n}.z','wb').write(struct.pack('<I',len(x))+brotli.compress(x,quality=11,lgwin=24))
for f in glob.glob('*.gd')+glob.glob('kod/*.gd')+glob.glob('*.tscn')+glob.glob('shader/*'): # paketda asl fayl yo'q: to'g'ridan-to'g'ri murojaat o'yinni ochilmay qo'yadi
    assert not [n for n in nomlar if f'res://rasm/{n}' in open(f).read()],f
for n in [n for n in nomlar if not os.path.exists(f'siqiq/{n}.z')]:
    imp=open(f'rasm/{n}.import').read(); b=open(re.search(r'path\.etc2="res://(.*?)"',imp)[1],'rb').read(); L=[]
    assert b[:4] in(b'GST2',b'GSTL'); o=36; q=1 if b[:4]==b'GST2' else struct.unpack('<I',b[8:12])[0]
    for i in range(q):
        d,w,h,m,f=struct.unpack('<IHHII',b[o:o+16]); assert d==0; o+=16; W,H=w,h; s=0
        kb={30:8,31:16}[f] # 4x4 blok: ETC2 RGB, RGBA. Godot create_from_data mip zanjiri 1x1 gacha
        for _ in range(m+1): s+=((W+3)//4)*((H+3)//4)*kb; W,H=max(1,W//2),max(1,H//2)
        L.append(b[o:o+s]); assert len(L[-1])==s,(n,len(L[-1]),s); o+=s
    assert o==len(b),(n,o,len(b)); x=b''.join(L); ish.append((n,struct.pack('<5I',w,h,f,q,len(x)),x))
def yoz(a): z=brotli.compress(a[2],quality=11,lgwin=24); assert brotli.decompress(z)==a[2]; open(f'siqiq/{a[0]}.z','wb').write(a[1]+z); return len(z)
with Pool() as p: print('siqiq:',len(ish),'tekstura',sum(len(a[2]) for a in ish)>>10,'KB ->',sum(p.map(yoz,ish,chunksize=1))>>10,'KB')
