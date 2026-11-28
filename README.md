# HCC1395 Cancer Genomics — Nextflow workflow

A learning-oriented bioinformatics workflow implementation for the matched HCC1395/HCC1395BL breast cancer cell-line datasets. The workflow follows the reference preparation and input-data modules of the Griffith Lab Precision Medicine Bioinformatics workshop.

## Workflow scope

- Reference genome setup, sequence dictionaries and indexing.
- Exome annotation, coordinate lift-over and transcriptome resources.
- BWA, HISAT2, Kallisto and GATK resource indexing.
- WGS, WES and RNA-seq FASTQ staging, then FastQC and MultiQC.
- Docker profiles and workflow execution reports.

This repository contains workflow source, not patient sequencing data. Docker image names are placeholders and local paths must be configured before execution. End-to-end execution and downstream alignment, variant calling and biological conclusions are not established by this repository.

## Attribution and rights

- Griffith Lab Precision Medicine Bioinformatics: https://pmbio.org/
- Workshop source: https://github.com/griffithlab/pmbio.org
- Dataset background: https://pmbio.org/module-02-inputs/0002/05/01/Data/

The workshop source is MIT-licensed; its notice is preserved in `LICENSE-UPSTREAM`. Original contributions are subject to the repository `LICENSE`; upstream and third-party rights are unaffected. Obtain data from the original providers under their applicable terms.
