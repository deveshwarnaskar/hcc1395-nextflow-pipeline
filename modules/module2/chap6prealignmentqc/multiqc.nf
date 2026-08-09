// ============================================================
// Process: MULTIQC
// ============================================================
// Aggregates all FastQC HTML/ZIP results into a single
// combined MultiQC report for easy visualization.
//
// Input:  all FastQC HTML and ZIP files
// Output: multiqc_report.html, multiqc_data/
// ============================================================

process MULTIQC {

    tag "multiqc"

    input:
        path fastqc_results

    output:
        path "multiqc_report.html", emit: report
        path "multiqc_data",        emit: data

    script:
        """
        set -euo pipefail

        multiqc .
        """
}
