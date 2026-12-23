"""Material Maker (MIT) bilan devor, g'isht, yog'och va loy bo'rtmalari. python3 asbob/material.py <material-maker papkasi> <chiqish papkasi>
Tayyor grafiklar o'yin o'lchamiga moslanadi, keyin asbob/qala.py ularni atlasga va rasm/mayda.png ga joylaydi"""
import sys,json,subprocess,os
M,O=map(os.path.abspath,sys.argv[1:3]); os.makedirs(O,exist_ok=True); E=M+'/material_maker/examples/'
# nom: (manba grafik, {tugun: {parametr: qiymat}})
N={'gisht':('stone_wall',{'Bricks':dict(rows=32,columns=12,mortar=.07,bevel=.16),'Warp':dict(amount=.007,eps=.02),'perlin_0':dict(scale_x=24,scale_y=24),'Perlin':dict(scale_x=16,scale_y=16)}),
   'loy':('dry_earth',{'voronoi_0':dict(scale_x=5,scale_y=5),'warp_0':dict(amount=.12),'normal_map_0':dict(param1=.5),'perlin_0':dict(scale_x=8,scale_y=8),'perlin_1':dict(scale_x=6,scale_y=6)}),
   'yogoch':('wood',{'perlin_0':dict(scale_x=48),'perlin_2':dict(scale_x=64)})}
F=[]
for k,(m,p) in N.items():
    j=json.load(open(E+m+'.ptex')); t={n['name']:n for n in j['nodes']}
    for a,b in p.items(): t[a]['parameters'].update(b)
    json.dump(j,open(f'{O}/{k}.ptex','w')); F.append(f'{O}/{k}.ptex')
subprocess.run(['xvfb-run','-a','godot','--rendering-driver','vulkan','--audio-driver','Dummy','--path',M,'--export-material','--size','1024','-o',O,*F],check=True,timeout=110,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
for k in N: assert os.path.exists(f'{O}/{k}_normal.png'),k
