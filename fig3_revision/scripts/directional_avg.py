#!/usr/bin/env python
"""Directional (spherical-shell) averaging of field intensity around the defect.

I(r) = (1/4pi) \int |F(r n)|^2 dOmega, sampled with N_DIR quasi-uniform directions
(Fibonacci sphere: z=cos(theta) uniform in [-1,1], phi golden-angle), radii in steps of DR.
Fields are trilinearly interpolated per component, then squared and summed.
Fit: OLS of log I vs log(r/a) on [r1, r2], every sampled radius weighted equally.
gamma = -slope (intensity exponent), alpha_RMS = gamma/2, beta = gamma - 2 (Q ~ L^beta).

Grid: N = 16*L points per axis, pixel i at x = (i+0.5)/16 - L/2, so the origin sits
between pixels at fractional index N/2 - 0.5.
"""
import sys, glob, os, json
import numpy as np, h5py
from scipy.ndimage import map_coordinates

RES = 16
N_DIR = 6000
DR = 0.05


def fib_dirs(n):
    i = np.arange(n) + 0.5
    z = 1 - 2 * i / n
    phi = np.pi * (1 + 5 ** 0.5) * i
    s = np.sqrt(1 - z * z)
    return np.stack([s * np.cos(phi), s * np.sin(phi), z], 1)


def load_sub(fn, half):
    with h5py.File(fn, 'r') as h:
        d = h[list(h.keys())[0]]
        N = d.shape[0]
        c = N // 2
        lo, hi = max(c - half, 0), min(c + half, N)
        return d[lo:hi, lo:hi, lo:hi], (N / 2 - 0.5) - lo, N


def shell_intensity(groups, rmax):
    """groups: list of lists of files; each inner list = components at one time.
    Returns radii, time-averaged shell-mean of sum_c |F_c|^2."""
    half = int(np.ceil(rmax * RES)) + 3
    radii = np.arange(DR, rmax + 1e-9, DR)
    dirs = fib_dirs(N_DIR)
    I = np.zeros(len(radii))
    for files in groups:
        for fn in files:
            a, c0, N = load_sub(fn, half)
            pts = radii[:, None, None] * dirs[None, :, :] * RES + c0  # (R, D, 3)
            v = map_coordinates(a, pts.reshape(-1, 3).T, order=1, mode='nearest')
            I += (v.reshape(len(radii), N_DIR) ** 2).mean(1)
    return radii, I / len(groups), N


def fit(r, I, r1, r2):
    m = (r >= r1 - 1e-9) & (r <= r2 + 1e-9)
    x, y = np.log(r[m]), np.log(I[m])
    p = np.polyfit(x, y, 1)
    yhat = np.polyval(p, x)
    R2 = 1 - ((y - yhat) ** 2).sum() / ((y - y.mean()) ** 2).sum()
    g = -p[0]
    return dict(window=[r1, r2], n=int(m.sum()), gamma=g, alpha=g / 2, beta=g - 2, R2=R2,
                logC=p[1])


if __name__ == '__main__':
    cfg = json.loads(sys.argv[1])
    out = cfg['out']
    res = {}
    for name, spec in cfg['cases'].items():
        r, I, N = shell_intensity(spec['groups'], spec['rmax'])
        fits = [fit(r, I, *w) for w in spec['windows']]
        res[name] = dict(N=N, nsnap=len(spec['groups']), comps=len(spec['groups'][0]), fits=fits)
        np.savetxt(f'{out}_{name}.csv', np.c_[r, I], delimiter=',', header='r_over_a,I_shell', comments='')
        print(name, json.dumps(res[name]), flush=True)
    json.dump(res, open(f'{out}_fits.json', 'w'), indent=1)
