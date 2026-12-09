#!/bin/bash
#SBATCH --job-name=pangenome
#SBATCH --nodelist=bioinfo7
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=username@marist.edu
#SBATCH --nodes=1                   # One node per task
#SBATCH --ntasks=1                  # One task per job
#SBATCH --cpus-per-task=4          # Threads
#SBATCH --time=6:00:00             # Extra time just in case
#SBATCH -e pangenome.err
#SBATCH -o pangenome.out

# 1 - Load any necessary conda environments

source ~/miniconda3/bin/activate anvio-9

# 2 - Configure Paths [CHANGE THESE!!!]

PAN_DIR=/home/bioinfo7/scratch/09_ANVIO/PANGENOME
SAMPLE=Minisyncoccia

# 3 - Pipeline

cd $PAN_DIR

for i in `cat SAMPLE_LIST`; do anvi-gen-contigs-database -f ${i}.fa \
	-o ${i}_CONTIGS.db \
	--num-threads $SLURM_CPUS_PER_TASK \
	-n ${i}; done

for i in `cat SAMPLE_LIST`; do
anvi-run-hmms -c ${i}_CONTIGS.db -T $SLURM_CPUS_PER_TASK
anvi-run-scg-taxonomy -c ${i}_CONTIGS.db -T $SLURM_CPUS_PER_TASK
anvi-run-ncbi-cogs -c ${i}_CONTIGS.db -T $SLURM_CPUS_PER_TASK; done

anvi-script-gen-genomes-file --input-dir $PAN_DIR -o external-genomes.txt

anvi-gen-genomes-storage -e external-genomes.txt -o ${SAMPLE}-GENOMES.db

anvi-pan-genome -g ${SAMPLE}-GENOMES.db --project-name ${SAMPLE} -T $SLURM_CPUS_PER_TASK
