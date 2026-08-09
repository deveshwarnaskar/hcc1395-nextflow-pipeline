// ============================================================
// Process: FASTQC
// ============================================================
// Runs FastQC on all input FASTQ files to produce per-sample
// quality metrics (HTML reports + ZIP data files).
//
// Input:  all FASTQ files (collected from STAGE_PATIENT_DATA)
// Output: FastQC HTML reports, FastQC ZIP data files
// ============================================================

process FASTQC {

    tag "fastqc"

    input:
        path fastqs

    output:
        path "*_fastqc.html", emit: html
        path "*_fastqc.zip",  emit: zip

    script:
        """
        set -euo pipefail

        fastqc ${fastqs}
        """
}
