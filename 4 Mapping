#!/bin/bash
#SBATCH --job-name=mapping
#SBATCH --nodelist=bioinfo7
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=username@marist.edu
#SBATCH --nodes=1                 # One node per task
#SBATCH --ntasks=1                # One task per job
#SBATCH --cpus-per-task=1         # Threads
#SBATCH --time=72:00:00           # Extra time
#SBATCH -e mapping.err
#SBATCH -o mapping.out

# 1 - Load any necessary conda environments

source ~/miniconda3/bin/activate anvio-9

# 2 - Configure Paths [CHANGE THESE!!!]

ASSEMBLY_FILE=/home/bioinfo7/scratch/03_CONTIGS/PMD005_contigs.fa  # Path to assembly file
OUTPUT_DIR=/home/bioinfo7/scratch/04_MAPPING      # Output directory
R1=/home/bioinfo7/scratch/00_RAW_FILES/PMD005_R1.fastq.gz       # Path leading to R1 file
R2=/home/bioinfo7/scratch/00_RAW_FILES/PMD005_R2.fastq.gz      # Path leading to R2 file
SAMPLE=PMD005            # Fill in the correct Sample Name

# 3 - Pipeline

## Step 1 - Bowtie2 Build Assembly

bowtie2-build $ASSEMBLY_FILE $OUTPUT_DIR/assembly

## Step 2 - Convert to a SAM file

bowtie2 -x $OUTPUT_DIR/assembly -q -1 $R1 -2 $R2 --no-unal -S $OUTPUT_DIR/${SAMPLE}.sam

## Step 3 - Convert to a Raw BAM file

samtools view -b -o $OUTPUT_DIR/${SAMPLE}_raw.bam $OUTPUT_DIR/${SAMPLE}.sam

## Step 4 - Sort and Index into a complete BAM and bai file

samtools sort -o $OUTPUT_DIR/${SAMPLE}.bam $OUTPUT_DIR/${SAMPLE}_raw.bam
samtools index $OUTPUT_DIR/${SAMPLE}.bam

## Step 5 - Get rid of the excess files because of space

rm $OUTPUT_DIR/${SAMPLE}.sam
rm $OUTPUT_DIR/${SAMPLE}_raw.bam
