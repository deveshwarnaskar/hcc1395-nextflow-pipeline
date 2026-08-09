// ============================================================
// Process: DOWNLOAD_TRANSCRIPTOME
// ============================================================
// Downloads reference transcriptome annotation files (GTF + FASTA)
// for the specified chromosomes.
//
// Input:  chrs (e.g. "chr6_and_chr17")
// Output: ref_transcriptome.gtf, ref_transcriptome.fa
// ============================================================

process DOWNLOAD_TRANSCRIPTOME {

    tag "transcriptome=${chrs}"

    input:
        val chrs

    output:
        path "ref_transcriptome.gtf", emit: gtf
        path "ref_transcriptome.fa",  emit: fasta

    script:
        """
        set -euo pipefail

        echo "==> [1/3] Downloading transcriptome GTF for: ${chrs}"
        wget -q http://genomedata.org/pmbio-workshop/references/transcriptome/${chrs}/ref_transcriptome.gtf

        echo "==> [2/3] Downloading transcriptome FASTA for: ${chrs}"
        wget -q http://genomedata.org/pmbio-workshop/references/transcriptome/${chrs}/ref_transcriptome.fa

        echo "==> [3/3] Done! Transcriptome files ready."
        """

    stub:
        """
        touch ref_transcriptome.gtf
        touch ref_transcriptome.fa
        """
}
