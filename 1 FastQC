#!/bin/bash
#SBATCH --job-name=fastqc
#SBATCH --nodelist=bioinfo7         # Change this to your actual number!
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=username@marist.edu
#SBATCH --nodes=1                   # One node per task
#SBATCH --ntasks=1                  # One task per job
#SBATCH --cpus-per-task=1          # How many cores to request
#SBATCH --time=2:00:00             # Time alloted to allow script to run
#SBATCH -e fastqc.err
#SBATCH -o fastqc.out


# 1 - Load any necessary conda environments

source ~/miniconda3/bin/activate fastqc


# 2 - Configure Paths [CHANGE THESE!!!]

R1=/home/bioinfo7/scratch/00_RAW_FILES/PMD005_R1.fastq.gz
R2=/home/bioinfo7/scratch/00_RAW_FILES/PMD005_R2.fastq.gz

OUT_DIR=/home/bioinfo7/scratch/01_QC

# 3 - Pipeline

fastqc \
	$R1 \
	$R2 \
	-o $OUT_DIR
