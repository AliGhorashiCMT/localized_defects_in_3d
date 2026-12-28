### All code in this directory concerns variations on the geometry reported in the (double) gyroid **PhC** reported here: https://www.nature.com/articles/nphoton.2013.42

### Description of notebooks and subdirectories: 

**resolution_sweep.ipynb**: For the double gyroid structure, we expect a perfect three-fold degeneracy (involving bands 3, 4, and 5) at the $\Gamma$ point. However, in reality, we see a small frequency splitting between bands 4 and 5. Thus, we sweep the resolution of the unit cell to determine whether the small frequency splitting between bands 4 and 5 at the Gamma point is an artifact of finite spatial resolution (it is). This python notebook loads data from the subdirectory **./resolution_sweep/**.

