// ============================================================
// Process: KALLISTO_INDEX
// ============================================================
// Creates a Kallisto index for transcript pseudoalignment.
//
// Steps:
//   1. Clean FASTA headers to include only Ensembl transcript IDs
//   2. Build k-mer index from cleaned transcript sequences
//
// Input:  ref_transcriptome.fa
// Output: ref_transcriptome_clean.fa, ref_transcriptome_kallisto_index
// ============================================================

process KALLISTO_INDEX {

    tag "kallisto_index"

    input:
        path fasta

    output:
        path "ref_transcriptome_clean.fa",          emit: clean_fasta
        path "ref_transcriptome_kallisto_index",    emit: kallisto_index

    script:
        """
        set -euo pipefail

        echo "==> [1/2] Cleaning FASTA headers..."
        cat ${fasta} | perl -ne 'if ($_ =~ /\\d+\\s+(ENST\\d+)/){print ">\$1\\n"}else{print $_}' > ref_transcriptome_clean.fa

        echo "==> [2/2] Building Kallisto index..."
        kallisto index --index=ref_transcriptome_kallisto_index ref_transcriptome_clean.fa

        echo "==> Done! Kallisto index created."
        """

    stub:
        """
        touch ref_transcriptome_clean.fa
        touch ref_transcriptome_kallisto_index
        """
}
