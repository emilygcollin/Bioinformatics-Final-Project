#!/bin/bash
#SBATCH --job-name=assembly
#SBATCH --nodelist=bioinfo7
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=username@marist.edu
#SBATCH --nodes=1                   # One node per task
#SBATCH --ntasks=1                  # One task per job
#SBATCH --cpus-per-task=4          # Threads
#SBATCH --mem=80G                  # Adjust based on dataset size
#SBATCH --time=72:00:00             # Extra time bc of assembly methods
#SBATCH -e assembly7.err
#SBATCH -o assembly7.out

# 1 - Load any necessary conda environments

source ~/miniconda3/bin/activate anvio-9

# 2 - Configure Paths [CHANGE THESE!!!]

INPUT_DIR=/home/bioinfo7/scratch/00_RAW_FILES
OUTPUT_DIR=/home/bioinfo7/scratch/02_ASSEMBLIES
SAMPLE_LIST=/home/bioinfo7/scratch/sample_list.txt


# 3 - Pipeline creating a loop to run all of the assemblies

while read SAMPLE; do

R1=$INPUT_DIR/${SAMPLE}_R1.fastq.gz
R2=$INPUT_DIR/${SAMPLE}_R2.fastq.gz

# Run all the different assemblies
# Need to decide if you are running in meta, isolate, or regular mode

spades.py \
    --meta \
    -t 4 \
    -1 $R1 \
    -2 $R2 \
    -o $OUTPUT_DIR/${SAMPLE}_spades_output \
    -k 33,55,77,99,121 \
    --only-assembler \
    --tmp-dir /mnt/classroom_shared/assignments

#megahit \
#	-1 $R1 \
#	-2 $R2 \
#	--k-min 33 \
#	--k-max 121 \
#	--k-step 22 \
#	-o $OUTPUT_DIR/${SAMPLE}_megahit_output

done < $SAMPLE_LIST
