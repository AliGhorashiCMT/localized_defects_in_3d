"""Rebuild the revised Fig. 3(b) (25^3 and 35^3) and Fig. 3(c) from the files in data/ only.
Revised Fig. 3(b) (Ez on z=0, x=0, y=0 planes) and Fig. 3(c) (directionally averaged decay),
styled to match Figure3-rev7: colormap sampled from the published (b) colorbar, 1.35-in square axes,
Arial-metric sans font, red/purple accents from (c)."""
import json, os, numpy as np, matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.colors import LinearSegmentedColormap
from matplotlib.ticker import FixedLocator, NullFormatter

plt.rcParams.update({'font.family': 'Liberation Sans', 'mathtext.fontset': 'custom',
                     'mathtext.rm': 'Liberation Sans', 'mathtext.it': 'Liberation Sans:italic',
                     'mathtext.bf': 'Liberation Sans:bold', 'font.size': 8, 'axes.linewidth': 0.6,
                     'xtick.labelsize': 7, 'ytick.labelsize': 7, 'xtick.major.width': 0.6,
                     'ytick.major.width': 0.6, 'xtick.major.size': 2.5, 'ytick.major.size': 2.5,
                     'xtick.minor.size': 1.5, 'ytick.minor.size': 1.5,
                     'pdf.fonttype': 42, 'savefig.dpi': 600})

# colormap sampled (33 points) across the published Fig. 3(b) colorbar
CB = [(0, 0, 71), (0, 0, 117), (0, 0, 168), (0, 0, 213), (0, 4, 250), (8, 24, 255), (20, 39, 255), (25, 50, 255),
      (30, 59, 255), (38, 62, 255), (52, 71, 255), (73, 88, 255), (111, 123, 255), (161, 165, 255), (199, 199, 255),
      (227, 227, 255), (255, 255, 255), (255, 220, 241), (255, 179, 220), (255, 137, 193), (255, 95, 159),
      (255, 58, 115), (255, 30, 67), (255, 11, 21), (255, 3, 0), (255, 0, 0), (241, 0, 0), (216, 0, 0), (195, 0, 0),
      (169, 0, 0), (142, 0, 0), (118, 0, 0), (89, 0, 0)]
CMAP = LinearSegmentedColormap.from_list('fig3b', np.array(CB) / 255, N=256)
RED, PURPLE, LILAC = '#F00000', '#A020F0', '#C070F0'
AX = 1.35  # inches, measured from the published panels

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA, OUT = os.path.join(ROOT, 'data'), os.path.join(ROOT, 'figures')

# ---------------- (b): three central planes, from data/planes_*.npz ----------------
def fig3b(L, npz, out):
    D = np.load(npz)
    planes = {'z': D['ez_z0'], 'x': D['ez_x0'], 'y': D['ez_y0']}
    spec = [('z', 'x/a', 'y/a'), ('x', 'y/a', 'z/a'), ('y', 'x/a', 'z/a')]
    VM = 1.5
    gap, lm, bm = 0.55, 0.45, 0.42
    fig = plt.figure(figsize=(lm + 3 * AX + 2 * gap + 0.15, bm + AX + 0.25))
    W, H = fig.get_size_inches()
    for k, (p, xl, yl) in enumerate(spec):
        x0 = lm + k * (AX + gap)
        ax = fig.add_axes([x0 / W, bm / H, AX / W, AX / H])
        ax.imshow(planes[p].T, origin='lower', extent=[-L / 2, L / 2, -L / 2, L / 2], cmap=CMAP,
                  vmin=-VM, vmax=VM, interpolation='bilinear')
        ax.set_xticks([-L / 2, L / 2]); ax.set_yticks([-L / 2, L / 2])
        ax.set_xticklabels([f'{-L/2:g}', f'{L/2:g}']); ax.set_yticklabels([f'{-L/2:g}', f'{L/2:g}'])
        ax.set_xlabel(xl, labelpad=-6); ax.set_ylabel(yl, labelpad=-12)
        # double-headed arrows alongside axis labels, as in the published panel
        ax.annotate('', xy=(0.82, -0.075), xytext=(0.18, -0.075), xycoords='axes fraction',
                    arrowprops=dict(arrowstyle='<->', lw=0.5, shrinkA=0, shrinkB=0), annotation_clip=False)
        ax.annotate('', xy=(-0.075, 0.82), xytext=(-0.075, 0.18), xycoords='axes fraction',
                    arrowprops=dict(arrowstyle='<->', lw=0.5, shrinkA=0, shrinkB=0), annotation_clip=False)
        ax.text(0.97, 0.97, f'${p}=0$', transform=ax.transAxes, ha='right', va='top', fontsize=7)
        if k == 0:
            ax.text(-0.2, 1.04, '(b)', transform=ax.transAxes, fontsize=8)
        # in-panel colorbar along the bottom (position measured from the published panel)
        cax = ax.inset_axes([0.0, 0.137, 1.0, 0.045])
        cb = fig.colorbar(ax.images[0], cax=cax, orientation='horizontal', ticks=[-1.5, 0, 1.5])
        cb.outline.set_visible(False); cax.tick_params(length=0, labelsize=6.5, pad=1)
        tl = cax.set_xticklabels(['-1.5', '0.0', '1.5']); tl[0].set_ha('left'); tl[2].set_ha('right')
        cax.text(0.5, 1.25, r'$E_z$(arb units)', transform=cax.transAxes, ha='center', va='bottom', fontsize=7)
    fig.savefig(f'{OUT}/{out}.pdf'); fig.savefig(f'{OUT}/{out}.png')


fig3b(25, f'{DATA}/planes_cell25_ez_t1139.28.npz', 'fig3b_planes')
fig3b(35, f'{DATA}/planes_cell35_ez_t1139.28.npz', 'fig3b_planes_35')

# ---------------- (c): directionally averaged RMS field ----------------
F = json.load(open(f'{DATA}/fits.json'))
fig = plt.figure(figsize=(0.55 + AX + 0.15, 0.42 + AX + 0.25))
W, H = fig.get_size_inches()
ax = fig.add_axes([0.55 / W, 0.42 / H, AX / W, AX / H])
for key, rmax, wi, ls, fc, lab in [('c35_E_tavg', 8.5, 1, '-', PURPLE, r'$35^3$'),
                                   ('c25_E_tavg', 3.5, 0, (0, (1.2, 0.8)), LILAC, r'$25^3$')]:
    r, I = np.loadtxt(f'{DATA}/radial_profiles/diravg_{key}.csv', delimiter=',', skiprows=1).T
    A = np.sqrt(I); A0 = A.max()
    m = (r >= 1.0) & (r <= rmax)
    ax.loglog(r[m], A[m] / A0, color='k', lw=0.6, ls=ls)
    f = F[key]['fits'][wi]
    rr = np.linspace(1.2, 10, 50)
    ax.loglog(rr, np.exp(f['logC'] / 2) * rr ** (-f['alpha']) / A0 * 1.6, '--', color=fc, lw=0.6,
              label=lab + r': $E_{\rm rms}\sim|\mathbf{r}/a|^{-%.2f}$' % f['alpha'])
    ax.plot([f['window'][0], f['window'][1]],
            np.interp([f['window'][0], f['window'][1]], r, A) / A0, 'o', color=RED, ms=2.2, mec='none')
ax.set_xlim(1.3, 10); ax.set_ylim(1e-4, 1)
ax.xaxis.set_major_locator(FixedLocator([2, 3, 4, 5, 6, 7, 8]))
ax.xaxis.set_major_formatter(matplotlib.ticker.FixedFormatter(['2', '3', '4', '5', '6', '7', '8']))
ax.xaxis.set_minor_formatter(NullFormatter())
ax.set_xlabel(r'Position (|$\mathbf{r}$|/a)', labelpad=1)
ax.set_ylabel(r'$E_{\rm rms}/E_{\rm rms,0}$', labelpad=1)
ax.legend(fontsize=5.5, frameon=False, loc='upper right', handlelength=1.8)
ax.text(-0.33, 1.04, '(c)', transform=ax.transAxes, fontsize=8)
fig.savefig(f'{OUT}/fig3c_diravg.pdf'); fig.savefig(f'{OUT}/fig3c_diravg.png')
print('done')
