#!/bin/bash
# Phage genome assembly, annotation and visualisation
# Run: SRR6764339 

set -euo pipefail

# reads
fastp -i reads/SRR0000000_1.fastq.gz -I reads/SRR0000000_2.fastq.gz \
  -o reads/trimmed_1.fastq.gz -O reads/trimmed_2.fastq.gz \
  --detect_adapter_for_pe --length_required 50 --thread 4

# assembly
shovill --outdir assembly --R1 reads/trimmed_1.fastq.gz \
  --R2 reads/trimmed_2.fastq.gz --gsize 50000 --depth 150 --cpus 4

# checks
minimap2 -ax sr phage.fasta reads/trimmed_1.fastq.gz reads/trimmed_2.fastq.gz \
  | samtools sort -o mapped.bam -
samtools index mapped.bam
checkv end_to_end phage.fasta checkv_out -t 4

# annotation
pharokka run -i phage.fasta -o pharokka -d ~/phage_db/pharokka -p phage -t 4
phold run -i pharokka/phage.gbk -o phold -t 4

# figure
phold plot -i phold/phold.gbk -o plots --dpi 600
