#!/bin/bash
export n=$1
export m=$2
export resolution=$4
export supercell=$3
echo "n=$n, m=$m, supercell=$supercell, resolution=$resolution"

defectr=$(echo "round(0.1 + 0.05*($n/$m), digits=3)" | julia)
export OPENBLAS_NUM_THREADS=1
IFS=$'\n';
mpb prefix=\"supercell-${supercell}-${n}-${m}-${resolution}\" res=$resolution supercell=$supercell defectr=$defectr lattice.ctl 2>&1 | tee dispersion-${supercell}-${n}-${m}-$resolution.log
unset IFS;
