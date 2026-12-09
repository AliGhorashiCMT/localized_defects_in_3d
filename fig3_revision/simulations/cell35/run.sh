#!/bin/bash

#SBATCH -N 1
#SBATCH --exclusive
#SBATCH -n 16
#SBATCH -o rscan_%j.out
export OMP_NUM_THREADS=1

source /etc/profile
module load mpi/openmpi-4.1.5

# single run at r_defect = .772, 35x35x35 cell (copy of field_allcomp/rscan.ctl, all E and B components output)
echo .772
mpirun -np 16 meep rscan.ctl
