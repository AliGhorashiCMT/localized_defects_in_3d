#!/bin/bash
#SBATCH --exclusive
#SBATCH -a 128,256
#SBATCH -o mpb-calculation.o ## Make one output file for all members of job array since otherwise file management becomes cumbersome
source /etc/profile
#module load mpi/openmpi-4.1.5
module load julia
export resolution=$SLURM_ARRAY_TASK_ID
./runlattice.sh
