"""Temurning jangovar zirhi: temur.res shakliga moslab o'raladigan ustki qavat (plastinkali sovut, qirrali dubulg'a, zanjir yoqa, bilaklik, boldir to'sig'i).
Namuna: Ibrohim Sultonga nisbat berilgan zirh (Sheroz, 1420-1434) va temuriy miniatyuralardagi tasmali plastinka sovut. Ishga tushirish: zirh_ol.gd -> zirh.py -> zirh_yig.gd (papka argument)"""
import sys, json, numpy as np
from scipy.spatial import cKDTree
from scipy.ndimage import gaussian_filter, gaussian_filter1d
from PIL import Image
D = sys.argv[1]; h = json.load(open(D + '/t.json')); n = h['n']; b = open(D + '/t.bin', 'rb').read()
V = np.frombuffer(b, np.float32, n * 3).reshape(-1, 3).astype(float); C = np.frombuffer(b, np.uint8, n * 4, n * 12).reshape(-1, 4) & 127; W = np.frombuffer(b, np.uint8, n * 4, n * 16).reshape(-1, 4) / 255.
A = np.array(h['asos']); d = C[np.arange(n), W.argmax(1)]
P, U, B, Wt, I = [], [], [], [], []
def qosh(p, uv, c, w, yop=False):
    """p: (qator, ustun, 3) to'r"""
    r, k = p.shape[:2]; o = sum(map(len, P)); P.append(p.reshape(-1, 3)); U.append(uv.reshape(-1, 2)); B.append(c.reshape(-1, 4)); Wt.append(w.reshape(-1, 4))
    for i in range(r - 1):
        for j in range(k - 1): a = o + i * k + j; I.extend([a, a + 1, a + k, a + 1, a + k + 1, a + k])
def vazn(p, faqat):
    m = np.isin(d, faqat); t = cKDTree(V[m]); q, i = t.query(p.reshape(-1, 3), k=6); c, w = C[m][i], W[m][i]; q = 1 / (q + .01); T = np.zeros((len(q), 32))
    for x in range(6):
        for y in range(4): np.add.at(T, (np.arange(len(q)), c[:, x, y]), w[:, x, y] * q[:, x])
    T[:, [x for x in range(32) if x not in faqat]] = 0; s = np.argsort(-T, 1)[:, :4]; w = np.take_along_axis(T, s, 1); return s, w / w.sum(1, keepdims=True)
def bir(p, s): N = p.shape[0] * p.shape[1]; return np.tile([s, 0, 0, 0], (N, 1)), np.tile([1., 0, 0, 0], (N, 1))
def quvur(kat, burchak, y0, y1, faqat, ortiq, markaz, silliq=2.):
    """har balandlik va burchakda eng tashqi nuqta; ustiga qalinlik"""
    m = np.isin(d, faqat); q = V[m] - markaz; an = np.arctan2(q[:, 0], q[:, 2]); r = np.hypot(q[:, 0], q[:, 2]); ys = np.linspace(y0, y1, kat); R = np.zeros((kat, len(burchak)))
    for i, y in enumerate(ys):
        a = np.abs(V[m][:, 1] - y) < abs(y1 - y0) / kat * 1.6 + .012
        for j, t in enumerate(burchak):
            z = a & (np.abs((an - t + np.pi) % (2 * np.pi) - np.pi) < .22); R[i, j] = np.quantile(r[z], .97) if z.any() else np.nan
        k = np.isnan(R[i]); R[i, k] = np.interp(np.flatnonzero(k), np.flatnonzero(~k), R[i, ~k]) if (~k).any() else R[i - 1]
    R = gaussian_filter(R, [1.2, silliq], mode=['nearest', 'nearest']) + ortiq; return np.stack([markaz[0] + R * np.sin(burchak), np.repeat(ys[:, None], len(burchak), 1), markaz[2] + R * np.cos(burchak)], -1), R
# atlas: v 0-.55 plastinka, .55-.75 zanjir, .75-1 dubulg'a po'lati (chap 3/4) va oltin (o'ng 1/4)
def uvl(p, u0, u1, v0, v1): r, k = p.shape[:2]; return np.stack(np.broadcast_arrays(np.linspace(u0, u1, k)[None], np.linspace(v0, v1, r)[:, None]), -1)
mz = np.array([0, 0, -.045])
# gavda: old va orqada tik kesik (etak otda ikki yonga ajraladi), belgacha butun
for yon in (-1, 1):
    t = np.linspace(0.015, np.pi - .015, 19) * yon; bon = [0, 1] + ([19, 20, 23, 24] if yon < 0 else [21, 22, 25, 26]); p, _ = quvur(26, t, 1.40, .60, bon, np.where(np.abs(t) < 1.35, -.014, .014), mz)  # orqasi plash ostida qoladi
    c, w = vazn(p, bon); u = uvl(p, 0, .5, .0, .53); qosh(p if yon > 0 else p, u, c, w)
    e = p[-1:].repeat(2, 0).copy(); e[1, :, 1] -= .02; c, w = vazn(e, bon); qosh(e, uvl(e, .76, .99, .80, .86), c, w)
# bel tasmasi oltin to'g'a bilan
t = np.linspace(-np.pi, np.pi, 37); p, _ = quvur(4, t, 1.0, .955, [0, 1, 19, 21, 23, 25], .021, mz); c, w = vazn(p, [0, 1]); qosh(p, uvl(p, .76, .99, .76, .84), c, w)
def oq(a, bb, s0, s1, kat, suyak, ortiq, eng, uv, nk=15, yengil=0.):
    """qo'l-oyoq o'qi bo'ylab quvur"""
    o = bb - a; L = np.linalg.norm(o); o = o / L; x = np.cross(o, [0, 0, 1.]); x /= np.linalg.norm(x); z = np.cross(o, x); q = V[np.isin(d, suyak)] - a; l = q @ o; an = np.arctan2(q @ x, q @ z); r = np.hypot(q @ x, q @ z); T = np.linspace(-np.pi, np.pi, nk); R = np.zeros((kat, nk)); S = np.linspace(s0, s1, kat) * L
    for i, s in enumerate(S):
        for j, t in enumerate(T):
            k = (np.abs(l - s) < .03) & (np.abs((an - t + np.pi) % (2 * np.pi) - np.pi) < .45); R[i, j] = np.quantile(r[k], .95) if k.any() else .04
    R[:, -1] = R[:, 0]; R = np.clip(gaussian_filter(R, [1, 1.2], mode=['nearest', 'wrap']), .03, eng) + ortiq + yengil * np.linspace(0, 1, kat)[:, None]; R[:, -1] = R[:, 0]
    p = a + S[:, None, None] * o + R[..., None] * (np.sin(T)[:, None] * x + np.cos(T)[:, None] * z); c, w = vazn(p, suyak); qosh(p, uvl(p, *uv), c, w); return p
for s in (3, 6):
    oq(A[s], A[s + 1], -.10, .80, 9, [s, 1, s + 1], .012, .085, (0, .25, 0, .26), yengil=.012)  # yelka plastinkalari
    oq(A[s + 1], A[s + 2], .12, .84, 6, [s + 1], .008, .055, (.05, .45, .78, .98))  # bilaklik
for s in (10, 13): oq(A[s], A[s + 1], .30, .88, 7, [s], .010, .07, (.05, .45, .78, .98))  # boldir
# dubulg'a: qirrali gumbaz, uchi nayza; old tomonda yuz ochiq
bo = np.array([0, 0, -.052]); t = np.linspace(-np.pi, np.pi, 49); pr = [(1.612, .112), (1.640, .113), (1.665, .110), (1.700, .100), (1.730, .086), (1.757, .066), (1.780, .043), (1.800, .022), (1.822, .010), (1.850, .0055), (1.880, .001)]
p = np.stack([np.stack([bo[0] + r * np.sin(t), np.full_like(t, y + (.012 * np.cos(t) if i == 0 else 0)), bo[2] + r * 1.13 * np.cos(t)], -1) for i, (y, r) in enumerate(pr)]); qosh(p[::-1], uvl(p, .0, .74, .76, .995), *bir(p, 2))
# burunto'siq va oldidagi oltin tasma
p = np.stack([[np.array([x, y, -.052 - .1135 * 1.13 - z]) for x in (-w_, 0, w_)] for y, w_, z in ((1.66, .012, .004), (1.625, .010, .008), (1.59, .008, .012), (1.565, .011, .013))]); p[:, 1, 2] -= .003; qosh(p, uvl(p, .78, .97, .87, .98), *bir(p, 2))
# zanjir yoqa: quloqdan quloqqa orqadan aylanib, yelkaga tushadi
t = np.linspace(-2.02, 2.02, 33); q = []
for y, r, k in ((1.625, .109, 0.), (1.57, .108, 0.), (1.52, .112, .1), (1.475, .125, .35), (1.435, .150, .75), (1.405, .178, 1.)): q.append(np.stack([r * 1.0 * np.sin(t), np.full_like(t, y) - .02 * k * np.abs(np.sin(t)), -.045 + r * (1.10 - .25 * k) * np.cos(t) + .015 * k], -1))
p = np.array(q); c, w = bir(p, 2); k = np.repeat([0., 0, .1, .4, .8, 1.], len(t)); c[:, 1] = 1; w[:, 0] = 1 - k; w[:, 1] = k; qosh(p, uvl(p, 0, 1, .56, .74), c, w)
P, U, B, Wt, I = np.vstack(P), np.vstack(U), np.vstack(B), np.vstack(Wt), np.array(I).reshape(-1, 3)
# yuzalar tashqariga qarasin
f = np.cross(P[I[:, 1]] - P[I[:, 0]], P[I[:, 2]] - P[I[:, 0]]); N = np.zeros_like(P)
kalit = np.round(P, 4); _, tk = np.unique(kalit, axis=0, return_inverse=True); tk = tk.ravel()
m = P[I].mean(1); mark = np.zeros_like(m); s = B[I[:, 0], 0]; mark = np.where(np.abs(m[:, :1]) > .165, A[np.clip(s, 0, 27)], np.c_[np.zeros(len(m)), m[:, 1], np.full(len(m), -.045)]); mark[:, 1] = np.where(np.abs(m[:, 0]) > .165, m[:, 1], mark[:, 1])
to = (f * (m - mark)).sum(1) < 0; f[to] *= -1; I[~to] = I[~to][:, ::-1]  # Godot: soat mili bo'yicha old tomon
S = np.zeros((tk.max() + 1, 3))
for j in range(3): np.add.at(S, tk[I[:, j]], f)
N = S[tk]; N /= np.linalg.norm(N, axis=1, keepdims=True) + 1e-12; T = np.cross(np.array([0, 1., 0]), N); T /= np.linalg.norm(T, axis=1, keepdims=True) + 1e-9
print('nuqta', len(P), 'uchburchak', len(I))
w8 = np.round(Wt * 255).astype(int); w8[:, 0] += 255 - w8.sum(1)
open(D + '/z.bin', 'wb').write(P.astype(np.float32).tobytes() + N.astype(np.float32).tobytes() + np.c_[T, np.ones(len(T))].astype(np.float32).tobytes() + U.astype(np.float32).tobytes() + B.astype(np.uint8).tobytes() + w8.astype(np.uint8).tobytes() + I.astype(np.int32).tobytes())
json.dump({'n': len(P), 'i': int(I.size)}, open(D + '/z.json', 'w'))
# ---------- tekstura ----------
R = 2048; g = np.random.default_rng(3); X, Y = np.meshgrid((np.arange(R) + .5) / R, (np.arange(R) + .5) / R); H = np.zeros((R, R)); rang = np.zeros((R, R, 3)); ro = np.full((R, R), .5); me = np.ones((R, R)); pol = np.array([.40, .41, .42]); olt = np.array([.78, .55, .22])
shov = gaussian_filter(g.standard_normal((R, R)), 3, mode='wrap'); shov /= shov.std(); dog = gaussian_filter(g.standard_normal((R, R)), 24, mode='wrap'); dog /= dog.std()
a = Y < .55; qn, un = 22, 80; v = Y / .55 * qn; i = np.floor(v); fv = v - i; u = X * un + (i % 2) * .5; j = np.floor(u); fu = u - j
chet = np.minimum(np.minimum(fu, 1 - fu) * 1.0, np.minimum(1 - fv, .5) * 1.4); yoy = np.clip(1 - np.hypot((fu - .5) * 2, np.clip(.28 - fv, 0, 1) / .28), 0, 1); pl = np.clip(np.minimum(chet / .10, np.where(fv < .28, yoy * 5, 9)), 0, 1); h_ = pl * (.7 + .3 * np.sin(np.pi * fu)) * (.55 + .45 * fv); ip = np.minimum(np.hypot((fu - .5) * 1., (fv - .40) * 2.2), np.hypot((fu - .5) * 1., (fv - .72) * 2.2)) < .11
tn = ((j * 73 + i * 151) % 17) / 17.; c = pol * (.72 + .4 * tn[..., None]) * (1 + .05 * shov[..., None]); c = np.where((((i.astype(int) % 5) == 4) & (fv > .3))[..., None], olt * .85, c); c = np.where(pl[..., None] < .35, np.array([.09, .02, .02]), c); c = np.where(ip[..., None], np.array([.34, .035, .03]), c)
H[a] = (h_ + ip * .25)[a]; rang[a] = c[a]; ro[a] = np.where(ip | (pl < .35), .85, .33 + .06 * shov + .05 * dog)[a]; me[a] = np.where(ip | (pl < .35), 0., 1.)[a]
a = (Y >= .55) & (Y < .75); k = 110; x = X * k; y = Y * k * 1.25; hz = np.zeros((R, R))
for dx, dy in ((0, 0), (.5, .5)): fx, fy = (x + dx) % 1 - .5, (y + dy) % 1 - .5; hz = np.maximum(hz, np.clip(1 - np.abs(np.hypot(fx, fy) - .36) / .13, 0, 1))
H[a] = hz[a] * .8; rang[a] = (np.array([.36, .37, .38]) * (.15 + .95 * hz[..., None]))[a]; ro[a] = (.62 - .25 * hz)[a]; me[a] = (hz > .25)[a]
a = (Y >= .75) & (X < .75); v = (Y - .75) / .25; qirr = np.abs(np.sin(np.pi * X / .74 * 24)); band = (v > .74) | ((v > .60) & (v < .63))
s = np.sin(X * 2 * np.pi * 40 + 2.5 * np.sin(v * 60)) * np.sin(v * 75 + 2 * np.cos(X * 2 * np.pi * 20)); nq = (v > .77) & (v < .95) & (s > .25); H[a] = (np.where(v < .60, qirr ** .5 * .8, .6) + band * .2 + nq * .25)[a]
c = pol * 1.15 * (1 + .04 * shov[..., None]) * (.8 + .25 * qirr[..., None]); c = np.where(band[..., None], np.array([.13, .15, .2]), c); c = np.where((nq | (band & ((v < .76) | (v > .965))))[..., None], olt, c); rang[a] = c[a]; ro[a] = (.26 + .05 * dog + .15 * (band & ~nq))[a]
a = (Y >= .75) & (X >= .75); s = np.sin(X * 700) * np.sin(Y * 700); rang[a] = (olt * (.85 + .2 * (s[..., None] > .2)))[a]; H[a] = (.3 * (s > .2))[a]; ro[a] = .34
H = gaussian_filter(H, .8); gx = np.gradient(H, axis=1) * 5; gy = np.gradient(H, axis=0) * 5; N = np.stack([-gx, gy, np.ones_like(H)], -1); N /= np.linalg.norm(N, axis=-1, keepdims=True); kir = np.clip(1 - .12 * np.clip(dog, 0, 2), .6, 1)[..., None]
q = lambda x: Image.fromarray((np.clip(x, 0, 1) * 255).astype(np.uint8)); q(rang * kir * (.75 + .25 * gaussian_filter(H, 3)[..., None] / .8)).save(D + '/o_zirh.jpg', quality=90)
q(N * .5 + .5).resize((1024, 1024), 1).save(D + '/o_zirh_n.jpg', quality=92); q(np.stack([np.zeros_like(ro), ro, me], -1)).resize((1024, 1024), 1).save(D + '/o_zirh_o.jpg', quality=88)
