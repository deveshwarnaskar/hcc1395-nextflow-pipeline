// ============================================================
// Process: HISAT2_INDEX
// ============================================================
// Creates a HISAT2 index for splice-aware RNA alignment.
//
// Steps:
//   1. Extract splice sites from reference transcriptome GTF
//   2. Extract exon regions from reference transcriptome GTF
//   3. Build genome index with splice site + exon information
//
// Runtime: ~5 minutes
//
// Input:  ref_genome.fa, ref_transcriptome.gtf
// Output: HISAT2 index files (ref_genome.*.ht2*)
// ============================================================

process HISAT2_INDEX {

    tag "hisat2_index"

    input:
        path fasta
        path gtf

    output:
        path "ref_genome.*.ht2*", emit: hisat2_index

    script:
        """
        set -euo pipefail

        echo "==> [1/3] Extracting splice sites from ${gtf}..."
        hisat2_extract_splice_sites.py ${gtf} > splicesites.tsv

        echo "==> [2/3] Extracting exon regions from ${gtf}..."
        hisat2_extract_exons.py ${gtf} > exons.tsv

        echo "==> [3/3] Building HISAT2 genome index..."
        hisat2-build -p ${task.cpus} \\
            --ss splicesites.tsv \\
            --exon exons.tsv \\
            ${fasta} \\
            ref_genome

        echo "==> Done! HISAT2 index created."
        """

    stub:
        """
        touch ref_genome.1.ht2
        touch ref_genome.2.ht2
        touch ref_genome.3.ht2
        touch ref_genome.4.ht2
        touch ref_genome.5.ht2
        touch ref_genome.6.ht2
        touch ref_genome.7.ht2
        touch ref_genome.8.ht2
        """
}
