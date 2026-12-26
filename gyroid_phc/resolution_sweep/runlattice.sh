#!/bin/bash
export OPENBLAS_NUM_THREADS=1
IFS=$'\n';
mpb res=$resolution lattice.ctl 2>&1 | tee dispersion-res$resolution.log
unset IFS;
