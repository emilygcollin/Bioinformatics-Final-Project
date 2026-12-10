#!/bin/bash
#SBATCH --job-name=binning
#SBATCH --nodelist=bioinfo7
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=username@ucsb.edu
#SBATCH --nodes=1                   # One node per task
#SBATCH --ntasks=1                  # One task per job
#SBATCH --cpus-per-task=4          # Threads
#SBATCH --time=72:00:00             # Extra time bc of assembly methods
#SBATCH -e binning.err
#SBATCH -o binning.out

# 1 - Load any necessary conda environments

## Look below to see that we need to activate environments in sequential order

# 2 - Configure Paths [CHANGE THESE!!!]

ASSEMBLY_FILE=/home/bioinfo7/scratch/03_CONTIGS/PMD005_contigs.fa
BAM_FILE=/home/bioinfo7/scratch/04_MAPPING/PMD005.bam
OUTPUT_DIR=/home/bioinfo7/scratch/05_BINNING    # Output directory
SAMPLE=PMD005   # Change to sample name


# 3 - Pipeline

# Create directories for the sample
mkdir -p $OUTPUT_DIR/maxbin2
mkdir -p $OUTPUT_DIR/concoct
mkdir -p $OUTPUT_DIR/metabat2
mkdir -p $OUTPUT_DIR/semibin2
mkdir -p $OUTPUT_DIR/dastool

## Step 1 : Running Metabat2
source ~/miniconda3/bin/activate metabat2

## Setup the depth.txt file in line for a bam file
jgi_summarize_bam_contig_depths --outputDepth $OUTPUT_DIR/${SAMPLE}_depth.txt $BAM_FILE

DEPTH_FILE="$OUTPUT_DIR/${SAMPLE}_depth.txt"

## Running Metabat2 as the first binning program
metabat2 \
    -i $ASSEMBLY_FILE \
    -a $DEPTH_FILE \
    -o $OUTPUT_DIR/metabat2/${SAMPLE}_bin \
    --minContig 1500 \
    -t $SLURM_CPUS_PER_TASK

## Switch the environment
conda deactivate
source ~/miniconda3/bin/activate concoct


## Step 2 : Running Concoct
## Setup for Concoct
cut_up_fasta.py $ASSEMBLY_FILE -c 15000 -o 0 --merge_last -b $OUTPUT_DIR/concoct/${SAMPLE}_contigs_10K.bed > $OUTPUT_DIR/concoct/${SAMPLE}_contigs_10K.fa
concoct_coverage_table.py $OUTPUT_DIR/concoct/${SAMPLE}_contigs_10K.bed $BAM_FILE > $OUTPUT_DIR/concoct/${SAMPLE}_coverage_table.tsv

## Running Concoct
concoct \
    --composition_file $OUTPUT_DIR/concoct/${SAMPLE}_contigs_10K.fa \
    --coverage_file $OUTPUT_DIR/concoct/${SAMPLE}_coverage_table.tsv \
    -b $OUTPUT_DIR/concoct/output/ \
    -t $SLURM_CPUS_PER_TASK

merge_cutup_clustering.py $OUTPUT_DIR/concoct/output/clustering_gt1000.csv > $OUTPUT_DIR/concoct/output/clustering_merged.csv

mkdir -p $OUTPUT_DIR/concoct/output/fasta_bins

extract_fasta_bins.py $ASSEMBLY_FILE \
  $OUTPUT_DIR/concoct/output/clustering_merged.csv \
  --output_path $OUTPUT_DIR/concoct/output/fasta_bins


## Switch the environment again
conda deactivate
source ~/miniconda3/bin/activate maxbin2


## Step 3: Run Maxbin2
run_MaxBin.pl \
    -contig $ASSEMBLY_FILE \
    -abund $DEPTH_FILE \
    -out $OUTPUT_DIR/maxbin2/${SAMPLE} \
    -thread $SLURM_CPUS_PER_TASK


## Switch the environment again
conda deactivate
source ~/miniconda3/bin/activate maxbin2


## Step 3: Run Maxbin2
run_MaxBin.pl \
    -contig $ASSEMBLY_FILE \
    -abund $DEPTH_FILE \
    -out $OUTPUT_DIR/maxbin2/${SAMPLE} \
    -thread $SLURM_CPUS_PER_TASK


## Switch the environment again
conda deactivate
source ~/miniconda3/bin/activate semibin

## Step 4: Run Semibin2
SemiBin2 single_easy_bin \
        --compression=none \
        --environment global \
        -i $ASSEMBLY_FILE \
        -b $BAM_FILE \
        -o $OUTPUT_DIR/semibin2


## Switch environment
conda deactivate
source ~/miniconda3/bin/activate dastool


## Intermediate Step : Converting all of the binned contigs into readable files for DasTool
## Some of these steps may fail, that is okay! We are going to create conditionals so that if the file does not exist then it will not be included downstream in DASTool

Fasta_to_Contig2Bin.sh -e fasta -i $OUTPUT_DIR/maxbin2 > $OUTPUT_DIR/maxbin2/maxbin2_bins.tsv
Fasta_to_Contig2Bin.sh -e fa -i $OUTPUT_DIR/concoct/output/fasta_bins > $OUTPUT_DIR/concoct/output/concoct_bins.tsv
Fasta_to_Contig2Bin.sh -e fa -i $OUTPUT_DIR/metabat2 > $OUTPUT_DIR/metabat2/metabat2_bins.tsv
Fasta_to_Contig2Bin.sh -e fa -i $OUTPUT_DIR/semibin2/output_bins > $OUTPUT_DIR/semibin2/semibin2_bins.tsv

## Initialize variables
MAXBIN2_OUTPUT=""
CONCOCT_OUTPUT=""
METABT2_OUTPUT=""
SEMIBIN2_OUTPUT=""

## Conditional checks
if [ -s "$OUTPUT_DIR/maxbin2/maxbin2_bins.tsv" ]; then
    MAXBIN2_OUTPUT="$OUTPUT_DIR/maxbin2/maxbin2_bins.tsv"
fi

if [ -s "$OUTPUT_DIR/concoct/output/concoct_bins.tsv" ]; then
    CONCOCT_OUTPUT="$OUTPUT_DIR/concoct/output/concoct_bins.tsv"
fi

if [ -s "$OUTPUT_DIR/metabat2/metabat2_bins.tsv" ]; then
    METABT2_OUTPUT="$OUTPUT_DIR/metabat2/metabat2_bins.tsv"
fi

if [ -s "$OUTPUT_DIR/semibin2/semibin2_bins.tsv" ]; then
    SEMIBIN2_OUTPUT="$OUTPUT_DIR/semibin2/semibin2_bins.tsv"
fi

## Step 4 : Run DASTool to consolidate bins, but also with conditionals

## Setup the conditionals
DAS_INPUTS=""
DAS_LABELS=""

if [ -s "$MAXBIN2_OUTPUT" ]; then
    DAS_INPUTS="$DAS_INPUTS,$MAXBIN2_OUTPUT"
    DAS_LABELS="$DAS_LABELS,maxbin2"
fi

if [ -s "$CONCOCT_OUTPUT" ]; then
    DAS_INPUTS="$DAS_INPUTS,$CONCOCT_OUTPUT"
    DAS_LABELS="$DAS_LABELS,concoct"
fi

if [ -s "$METABAT2_OUTPUT" ]; then
    DAS_INPUTS="$DAS_INPUTS,$METABAT2_OUTPUT"
    DAS_LABELS="$DAS_LABELS,metabat2"
fi

if [ -s "$SEMIBIN2_OUTPUT" ]; then
    DAS_INPUTS="$DAS_INPUTS,$SEMIBIN2_OUTPUT"
    DAS_LABELS="$DAS_LABELS,semibin2"
fi

## Removing the leading comma from the labels
DAS_INPUTS=${DAS_INPUTS#,}
DAS_LABELS=${DAS_LABELS#,}

## Running DASTool (as long as there are valid inputs)
if [ -n "$DAS_INPUTS" ]; then
DAS_Tool \
    -i $DAS_INPUTS \
    -l $DAS_LABELS \
    -c $ASSEMBLY_FILE \
    -o $OUTPUT_DIR/dastool/${SAMPLE}_DASTool \
    --write_bins \
    --write_bin_evals \
    --threads $SLURM_CPUS_PER_TASK

else
    echo "No valid bins for sample $SAMPLE. Skipping DASTool."
fi

# All done! Check that you have the appropriate bin sets now!
