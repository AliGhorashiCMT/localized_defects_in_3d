#!/bin/bash
export n=$1
export resolution=$3
export supercell=$2
echo "n=$n, supercell=$supercell, resolution=$resolution"
defectr=0.13
export OPENBLAS_NUM_THREADS=1
IFS=$'\n';
mpb prefix=\"supercell-${supercell}-${n}-${resolution}\" kidx=$n res=$resolution supercell=$supercell defectr=$defectr lattice.ctl 2>&1 | tee dispersion-${supercell}-${n}-$resolution.log
unset IFS;
