// ============================================================
// Process: BWA_INDEX
// ============================================================
// Creates a BWA index for the reference genome FASTA.
// This index is required for DNA alignment with BWA-MEM.
//
// Runtime: ~4 minutes for human genome
//
// Input:  ref_genome.fa
// Output: ref_genome.fa.{amb,ann,bwt,pac,sa} (BWA index files)
// ============================================================

process BWA_INDEX {

    tag "bwa_index"

    input:
        path fasta

    output:
        path "${fasta}.*", emit: bwa_index

    script:
        """
        set -euo pipefail

        echo "==> Creating BWA index for ${fasta}..."
        bwa index ${fasta}

        echo "==> Done! BWA index created."
        """

    stub:
        """
        touch ${fasta}.amb
        touch ${fasta}.ann
        touch ${fasta}.bwt
        touch ${fasta}.pac
        touch ${fasta}.sa
        """
}
