#!/bin/bash
#SBATCH --job-name=quast
#SBATCH --nodelist=bioinfo7
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=username@ucsb.edu
#SBATCH --nodes=1                   # One node per task
#SBATCH --ntasks=1                  # One task per job
#SBATCH --cpus-per-task=6          # Threads
#SBATCH --mem=120G
#SBATCH --time=72:00:00             # Extra time 
#SBATCH -e quast.err
#SBATCH -o quast.out

# 1 - Load any necessary conda environments

source ~/miniconda3/bin/activate quast

# 2 - Configure Paths [CHANGE THESE!!!]

OUTPUT_DIR=/home/bioinfo7/scratch/00_RAW_FILES/QUAST_OUTPUT
SPADES_DEFAULT=/home/bioinfo7/scratch/02_ASSEMBLIES/PMD005_spades_output/contigs.fasta
MEGAHIT_DEFAULT=/home/bioinfo7/scratch/02_ASSEMBLIES/PMD005_megahit_output/final.contigs.fa

# 3 - Pipeline

metaquast.py -o $OUTPUT_DIR \
-l "SPAdes_Assembly, Megahit_Assembly" \
-t 4 \
-m 1000 \
$SPADES_DEFAULT \
$MEGAHIT_DEFAULT \
--no-plots
