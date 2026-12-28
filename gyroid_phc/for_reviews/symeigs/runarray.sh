#!/bin/bash
#SBATCH --exclusive
#SBATCH -a 1-40
##SBATCH -n 16
#SBATCH -o mpb-calculation-32.o ## Make one output file for all members of job array since otherwise file management becomes cumbersome
source /etc/profile
#module load mpi/openmpi-4.1.5
module load julia
export n=$SLURM_ARRAY_TASK_ID
export m=$SLURM_ARRAY_TASK_COUNT
#export m=40
export supercell=5
export resolution=16

./runlattice.sh $n $m $supercell $resolution
