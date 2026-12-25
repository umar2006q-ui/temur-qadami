"""Ovozlar -> ovoz/*. python3 asbob/ovoz.py <papka>: musiqa va tabiat
ElevenLabs sound-generation dan olingan mp3 lardan (papkada: mk mk2 mt mj ks tn gx qa qo fx1 nf)"""
import numpy as np, wave, sys, subprocess, os
# musiqa va tabiat: ogg, uzluksiz aylanadi
P=sys.argv[1]
for a,n,q in(('mk','kuy1',3),('mk2','kuy2',3),('mt','kuy_tun',3),('mj','jang',3),('ks','kunduz',2),('tn','tun',2),('gx','gulxan',2)):
    subprocess.run(['ffmpeg','-y','-v','error','-i',f'{P}/{a}.mp3','-af','loudnorm=I=-18:TP=-2','-ar','44100','-c:a','libvorbis','-q:a',str(q),f'ovoz/{n}.ogg'],check=True)
# o'yin egasi bergan musiqalar: 45-soniyadan, balandligi boshqa kuylarga teng (-18 LUFS)
for a,n,g in(('Steppe_Destiny','dasht',-4.1),('Dignified_March_of_Central_1','yurish',-4.9)):
    subprocess.run(['ffmpeg','-y','-v','error','-ss','45','-i',f'{P}/{a}.mp3','-vn','-map_metadata','-1','-af',f'volume={g}dB,afade=in:d=0.03','-ar','44100','-c:a','libvorbis','-q:a','1',f'ovoz/{n}.ogg'],check=True)
