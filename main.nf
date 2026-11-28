#!/usr/bin/env nextflow

include { SETUP_REFERENCE_GENOME } from './modules/module2/chap2refgenome/setup_genome'
include { INDEX_REFERENCE_GENOME } from './modules/module2/chap2refgenome/index_reference'
include { SPLIT_GENOME           } from './modules/module2/chap2refgenome/split_genome'

include { DOWNLOAD_GATK_RESOURCES      } from './modules/module2/chap3annotation/download_gatk_resources'
include { DOWNLOAD_EXOME_ANNOTATION    } from './modules/module2/chap3annotation/download_exome_annotation'
include { LIFTOVER_EXOME_COORDS        } from './modules/module2/chap3annotation/liftover_exome_coords'
include { CREATE_EXOME_INTERVAL_LISTS  } from './modules/module2/chap3annotation/create_exome_interval_lists'
include { DOWNLOAD_TRANSCRIPTOME       } from './modules/module2/chap3annotation/download_transcriptome'

include { BWA_INDEX        } from './modules/module2/chap4indexing/bwa_index'
include { HISAT2_INDEX     } from './modules/module2/chap4indexing/hisat2_index'
include { KALLISTO_INDEX   } from './modules/module2/chap4indexing/kallisto_index'
include { GATK_INDEX       } from './modules/module2/chap4indexing/gatk_index'

include { STAGE_PATIENT_DATA } from './modules/module2/chap5data/STAGE_PATIENT_DATA'

include { FASTQC  } from './modules/module2/chap6prealignmentqc/fastqc'
include { MULTIQC } from './modules/module2/chap6prealignmentqc/multiqc'

workflow {

    main:
    chrs_ch = channel.of( params.chrs.split(',') ).map { v -> v.trim() }

    // ── Chapter 2: Reference Genome ──────────────────────────
    SETUP_REFERENCE_GENOME( chrs_ch )
    INDEX_REFERENCE_GENOME( SETUP_REFERENCE_GENOME.out.fasta )
    SPLIT_GENOME( SETUP_REFERENCE_GENOME.out.fasta )

    // ── Chapter 3: Annotation Resources ──────────────────────
    DOWNLOAD_GATK_RESOURCES()
    DOWNLOAD_EXOME_ANNOTATION()
    LIFTOVER_EXOME_COORDS( DOWNLOAD_EXOME_ANNOTATION.out.exome_dir )
    CREATE_EXOME_INTERVAL_LISTS( LIFTOVER_EXOME_COORDS.out.exome_regions, LIFTOVER_EXOME_COORDS.out.probe_regions, LIFTOVER_EXOME_COORDS.out.full_exome_bed, LIFTOVER_EXOME_COORDS.out.full_capture_bed )
    DOWNLOAD_TRANSCRIPTOME( chrs_ch )

    // ── Chapter 4: Indexing ──────────────────────────────────
    BWA_INDEX( SETUP_REFERENCE_GENOME.out.fasta )
    HISAT2_INDEX( SETUP_REFERENCE_GENOME.out.fasta, DOWNLOAD_TRANSCRIPTOME.out.gtf )
    KALLISTO_INDEX( DOWNLOAD_TRANSCRIPTOME.out.fasta )
    GATK_INDEX( DOWNLOAD_GATK_RESOURCES.out.gatk_resources )

    // ── Chapter 5: Patient Data ──────────────────────────────
    STAGE_PATIENT_DATA( channel.of(params.fastq_dir) )

    // ── Chapter 6: Pre-alignment QC ─────────────────────────
    fastq_all = STAGE_PATIENT_DATA.out.exome_norm
        .mix(STAGE_PATIENT_DATA.out.exome_tumor)
        .mix(STAGE_PATIENT_DATA.out.rnaseq_norm)
        .mix(STAGE_PATIENT_DATA.out.rnaseq_tumor)
        .mix(STAGE_PATIENT_DATA.out.wgs_norm)
        .mix(STAGE_PATIENT_DATA.out.wgs_tumor)
        .collect()

    FASTQC( fastq_all )
    MULTIQC( FASTQC.out.html.mix(FASTQC.out.zip).collect() )

    publish:
    // Chapter 2 outputs
    reference_fasta = SETUP_REFERENCE_GENOME.out.fasta
    reference_fai   = INDEX_REFERENCE_GENOME.out.fai
    reference_dict  = INDEX_REFERENCE_GENOME.out.dict
    split_fastas    = SPLIT_GENOME.out.split_fastas
    split_fai       = SPLIT_GENOME.out.split_fai
    // Chapter 3 outputs
    gatk_resources          = DOWNLOAD_GATK_RESOURCES.out.gatk_resources
    exome_regions           = LIFTOVER_EXOME_COORDS.out.exome_regions
    probe_regions           = LIFTOVER_EXOME_COORDS.out.probe_regions
    exome_interval_list     = CREATE_EXOME_INTERVAL_LISTS.out.exome_interval_list
    probe_interval_list     = CREATE_EXOME_INTERVAL_LISTS.out.probe_interval_list
    full_exome_interval     = CREATE_EXOME_INTERVAL_LISTS.out.full_exome_interval_list
    full_capture_interval   = CREATE_EXOME_INTERVAL_LISTS.out.full_capture_interval_list
    transcriptome_gtf       = DOWNLOAD_TRANSCRIPTOME.out.gtf
    transcriptome_fa        = DOWNLOAD_TRANSCRIPTOME.out.fasta
    // Chapter 4 outputs
    bwa_index               = BWA_INDEX.out.bwa_index
    hisat2_index            = HISAT2_INDEX.out.hisat2_index
    clean_transcriptome     = KALLISTO_INDEX.out.clean_fasta
    kallisto_index          = KALLISTO_INDEX.out.kallisto_index
    gatk_indexed            = GATK_INDEX.out.gatk_indexed
    // Chapter 5 outputs
    exome_norm_fastqs       = STAGE_PATIENT_DATA.out.exome_norm
    exome_tumor_fastqs      = STAGE_PATIENT_DATA.out.exome_tumor
    rnaseq_norm_fastqs      = STAGE_PATIENT_DATA.out.rnaseq_norm
    rnaseq_tumor_fastqs     = STAGE_PATIENT_DATA.out.rnaseq_tumor
    wgs_norm_fastqs         = STAGE_PATIENT_DATA.out.wgs_norm
    wgs_tumor_fastqs        = STAGE_PATIENT_DATA.out.wgs_tumor
    // Chapter 6 outputs
    fastqc_html             = FASTQC.out.html
    fastqc_zip              = FASTQC.out.zip
    multiqc_report          = MULTIQC.out.report
    multiqc_data            = MULTIQC.out.data
}

output {
    // Chapter 2 outputs
    reference_fasta {
        path 'reference_genome'
        mode 'copy'
    }
    reference_fai {
        path 'reference_genome'
        mode 'copy'
    }
    reference_dict {
        path 'reference_genome'
        mode 'copy'
    }
    split_fastas {
        path 'reference_genome/split'
        mode 'copy'
    }
    split_fai {
        path 'reference_genome/split'
        mode 'copy'
    }
    // Chapter 3 outputs
    gatk_resources {
        path 'references/gatk'
        mode 'copy'
    }
    exome_regions {
        path 'references/exome'
        mode 'copy'
    }
    probe_regions {
        path 'references/exome'
        mode 'copy'
    }
    exome_interval_list {
        path 'references/exome'
        mode 'copy'
    }
    probe_interval_list {
        path 'references/exome'
        mode 'copy'
    }
    full_exome_interval {
        path 'references/exome'
        mode 'copy'
    }
    full_capture_interval {
        path 'references/exome'
        mode 'copy'
    }
    transcriptome_gtf {
        path 'references/transcriptome'
        mode 'copy'
    }
    transcriptome_fa {
        path 'references/transcriptome'
        mode 'copy'
    }
    // Chapter 4 outputs
    bwa_index {
        path 'reference_genome/bwa_index'
        mode 'copy'
    }
    hisat2_index {
        path 'reference_genome/hisat2_index'
        mode 'copy'
    }
    clean_transcriptome {
        path 'references/transcriptome'
        mode 'copy'
    }
    kallisto_index {
        path 'references/transcriptome/kallisto'
        mode 'copy'
    }
    gatk_indexed {
        path 'references/gatk_indexed'
        mode 'copy'
    }
    // Chapter 5 outputs
    exome_norm_fastqs {
        path 'data/fastq/exome_norm'
        mode 'copy'
    }
    exome_tumor_fastqs {
        path 'data/fastq/exome_tumor'
        mode 'copy'
    }
    rnaseq_norm_fastqs {
        path 'data/fastq/rnaseq_norm'
        mode 'copy'
    }
    rnaseq_tumor_fastqs {
        path 'data/fastq/rnaseq_tumor'
        mode 'copy'
    }
    wgs_norm_fastqs {
        path 'data/fastq/wgs_norm'
        mode 'copy'
    }
    wgs_tumor_fastqs {
        path 'data/fastq/wgs_tumor'
        mode 'copy'
    }
    // Chapter 6 outputs
    fastqc_html {
        path 'qc/fastqc'
        mode 'copy'
    }
    fastqc_zip {
        path 'qc/fastqc'
        mode 'copy'
    }
    multiqc_report {
        path 'qc/multiqc'
        mode 'copy'
    }
    multiqc_data {
        path 'qc/multiqc'
        mode 'copy'
    }
}

// Original-contribution provenance: DN-2026-NF-62B1; see repository LICENSE.
