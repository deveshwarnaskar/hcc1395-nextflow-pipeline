# Docker Tools Required

List of tools that must be installed in the Docker image for this pipeline.

## Currently Required

| Tool | Version | Purpose | Installed At |
|------|---------|---------|--------------|
| samtools | >=1.17 | FASTA indexing (`faidx`) | `/usr/bin/samtools` |
| picard | >=3.0 | Sequence dictionary creation | conda (bioconda picard) |
| wget | any | Downloading reference files | `/usr/bin/wget` |
| tar | any | Extracting reference archives | `/usr/bin/tar` |
| gunzip | any | Decompressing `.fa.gz` files | `/usr/bin/gunzip` |

## Installation Notes

- **samtools**: Install via `apt-get install samtools` or bioconda
- **picard**: Install via `conda install -c bioconda picard` (wrapper script, not jar)
- **wget/tar/gunzip**: Usually available in base Ubuntu/Debian images

## Future Tools (not yet implemented)

- bwa / hisat2 (alignment)
- gatk4 (variant calling)
- bcftools (variant manipulation)
- fastqc / multiqc (QC)
- trimmomatic (trimming)
