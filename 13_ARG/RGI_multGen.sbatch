#!/bin/bash
#SBATCH --job-name=ARGs
#SBATCH --nodelist=bioinfo7
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=username@marist.edu
#SBATCH --nodes=1                   # One node per task
#SBATCH --ntasks=1                  # One task per job
#SBATCH --cpus-per-task=2          # Threads
#SBATCH --time=6:00:00             # Extra time just in case
#SBATCH -e arg.err
#SBATCH -o arg.out

# 1 - Load any necessary conda environments

source ~/miniconda3/bin/activate rgi

# 2 - Configure Paths [CHANGE THESE!!!]

ARG_DIR=/home/bioinfo7/scratch/10_ARG
SAMPLE=/home/bioinfo7/scratch/05_BINNING/dastool
BIN_DIR=/home/bioinfo7/scratch/05_BINNING/dastool/PMD005_DASTool_DASTool_bins
SAMPLE_LIST=SAMPLE_LIST.txt

# 3 - Pipeline

cd $SAMPLE

for i in `cat $SAMPLE_LIST`; do
rgi main -i $BIN_DIR/${i}.fa -o $ARG_DIR/${i}_OUTPUT; done

