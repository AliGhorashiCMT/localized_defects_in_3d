## Fig. 3 revision: field cross-sections and directionally averaged decay

Data and code behind the revised Fig. 3(b) and 3(c), made in response to Referee B, points 3 and 4.

All runs are single Meep FDTD simulations (not scans) at defect radius r_d = 0.772a, ε = 11, rod radius 0.18a, resolution 16, absorber (`make absorber`) of thickness 9. The sources and run length match the original Fig. 3(b) run.

| Folder | Contents |
|---|---|
| `simulations/cell25/` | Meep input (`rscan.ctl`), SLURM script and harminv output for the 25×25×25 cell (7×7×7 absorber-free). Q ≈ 7.3k at ω = 0.33628. |
| `simulations/cell35/` | Same for the 35×35×35 cell with 35 unit cells (17×17×17 absorber-free). Q ≈ 50k–80k at ω = 0.33628. |
| `data/planes_cell{25,35}_ez_t1139.28.npz` | E_z on the x = 0, y = 0 and z = 0 planes at the last time step, as plotted in Fig. 3(b). Each zero plane is the mean of the two pixel planes either side of 0. `coord` gives positions in units of a. |
| `data/radial_profiles/diravg_*.csv` | Shell-averaged intensity I(r) against r/a for every averaging variant (see below). |
| `data/fits.json` | Power-law fits of log I against log r for each variant and fit range: γ (intensity exponent), α = γ/2 (field exponent), R². |
| `scripts/make_figures.py` | Rebuilds `fig3b_planes`, `fig3b_planes_35` and `fig3c_diravg` from `data/` alone. |
| `scripts/directional_avg.py`, `scripts/cfg.json` | Computes the radial profiles and fits from the raw Meep HDF5 output (not included: 110 GB for 25³, 300 GB for 35³). Paths in `cfg.json` point to the original run folders on SuperCloud. |
| `figures/` | `fig3b_planes` (25³), `fig3b_planes_35` (35³), `fig3c_diravg`, and the diagnostic `diravg_profiles`. |

### Directional averaging

At each radius r (steps of 0.05a), |E|² is interpolated at 6,000 quasi-uniform directions around the defect and averaged: I(r) = ⟨|E(r n̂)|²⟩ over the sphere. For the `*_tavg` variants this is also averaged over one optical period (19 snapshots). The fit is ordinary least squares of log I against log(r/a) over a stated window, with every sampled radius weighted equally; the field decays as E_rms ∼ r^−α with α = γ/2.

Variant names: `c25` / `c35` = 25³ / 35³ cell; `Ez_last` = E_z² at the last snapshot; `Ez_tavg` = E_z² averaged over one period; `E_tavg` = |E|² = E_x² + E_y² + E_z² averaged over one period. `f2_r772` / `f2_r774` are the original Fig. 3(b) runs at r_d = 0.772 and 0.774 (E_z only), kept for comparison.

### Headline result

35³ cell, |E|² averaged over one period, fit over 1.5 ≤ r/a ≤ 8.5 (the whole absorber-free region): **E_rms ∼ r^−2.89**, R² = 0.996. The 25³ cell over 1.5–3.5a gives r^−2.82. The local slope over the 35³ range varies between about −3.4 and −2.2, so 2.89 is an effective exponent over the absorber-free region rather than an asymptotic value.

To rebuild the figures: `python scripts/make_figures.py` (needs numpy and matplotlib; the Liberation Sans font is used to match the paper's figure style).
