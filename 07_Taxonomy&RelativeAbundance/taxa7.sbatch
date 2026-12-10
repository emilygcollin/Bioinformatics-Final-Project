#!/bin/bash
#SBATCH --job-name=taxonomy
#SBATCH --nodelist=bioinfo7
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=username@marist.edu
#SBATCH --nodes=1                   # One node per task
#SBATCH --ntasks=1                  # One task per job
#SBATCH --cpus-per-task=8          # Threads
#SBATCH --time=12:00:00             # Extra time just in case
#SBATCH -e taxa.err
#SBATCH -o taxa.out

# 1 - Load any necessary conda environments

source ~/miniconda3/bin/activate coverm

# 2 - Configure Paths [CHANGE THESE!!!]

GENOMES=/home/bioinfo7/scratch/05_BINNING/dastool/PMD005_DASTool_DASTool_bins
OUTPUT_DIR=/home/bioinfo7/scratch/07_GTDB_CHECKM2
BAM_FILE=/home/bioinfo7/scratch/04_MAPPING/PMD005.bam

# 3 - Pipeline

## CoverM to calculate relative abundance from read mapping results

coverm genome \
-b $BAM_FILE \
-d $GENOMES \
-x fa \
-t 8 \
-o $OUTPUT_DIR/coverm_output_relabund.tsv

coverm genome \
-b $BAM_FILE \
-d $GENOMES \
-x fa \
-t 8 \
-o $OUTPUT_DIR/coverm_output_coverage.tsv \
-m mean

## Switch environments
conda deactivate
source ~/miniconda3/bin/activate gtdbtk-2.6.1

## GTDB-tk for taxonomic identification

gtdbtk classify_wf \
--genome_dir $GENOMES \
--out_dir $OUTPUT_DIR/GTDB_OUTPUT \
--scratch_dir $OUTPUT_DIR \
--skip_ani_screen \
-x fa
