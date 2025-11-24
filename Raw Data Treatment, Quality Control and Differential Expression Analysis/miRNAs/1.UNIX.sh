##############################################
# Trim raw samples example
##############################################

## Cutadapt
docker pull quay.io/biocontainers/cutadapt:5.1--py39hbcbf7aa_0

# Loop through all .fastq files in the directory
for R1 in ${INPUT_DIR}/*_R1.fastq; do
    base=$(basename "$R1" _R1.fastq)
    R2=${INPUT_DIR}/${base}_R2.fastq

    docker run --rm -v ${INPUT_DIR}:/in -v ${OUT_TRIM_DIR}:/out quay.io/biocontainers/cutadapt:5.1--py39hbcbf7aa_0 \
        cutadapt \
        --pair-adapters \
        --quality-cutoff 20 \
        -a TGGAATTCTCGGGTGCCAAGG \
        -A AGATCGGAAGAGCGTGTGTAGGGAA \
        -m 18 \
        --trim-n \
        -o /out/${base}_R1.trimmed.fastq \
        -p /out/${base}_R2.trimmed.fastq \
        /in/${base}_R1.fastq \
        /in/${base}_R2.fastq

    docker run --rm -v ${OUT_TRIM_DIR}:/data -v ${FASTQC_DIR}:/out quay.io/biocontainers/fastqc:0.11.9--0 \
        fastqc /data/${base}_R1.trimmed.fastq --outdir=/out

    docker run --rm -v ${OUT_TRIM_DIR}:/data -v ${FASTQC_DIR}:/out quay.io/biocontainers/fastqc:0.11.9--0 \
        fastqc /data/${base}_R2.trimmed.fastq --outdir=/out
done

#######################################
# Extract mouse-specific miRNA sequences
#######################################

# Extract mouse mature miRNAs
grep -A1 '^>mmu-' mature.fa > mature_mouse.fa

# Extract mouse hairpin miRNAs
grep -A1 '^>mmu-' hairpin.fa > hairpin_mouse.fa


#######################################
# miRNA quantification 
#######################################

## miRDeep2
docker pull jdselwyn/mirdeep2

# Genome Indexing 

## Bowtie
docker run --rm \
    -v $(pwd):/data \
    jdselwyn/mirdeep2 \
    bowtie-build /data/GRCm39.genome.fa /data/mmu_grcm39


# miRDeep2 mapper (collapsing + alignment)
mapper.pl XXX_mi_R1.trimmed.fastq \
  -e -h -i -j -m \
  -s XXX_reads_collapsed.fa \
  -t XXX_reads_collapsed_vs_genome.arf \
  -p mmu_grcm39 -v

# miRDeep2 quantifier
quantifier.pl -p hairpin_mouse.filtered.fa \
              -m mature_mouse.filtered.fa \
              -r XXX_reads_collapsed.fa \
              -t mmu