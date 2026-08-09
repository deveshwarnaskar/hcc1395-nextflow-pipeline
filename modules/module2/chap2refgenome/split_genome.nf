// ============================================================
// Process: SPLIT_GENOME
// ============================================================
// Splits the reference FASTA by chromosome using faSplit,
// then indexes each split file with samtools faidx.
//
// Input:  ref_genome.fa
// Output: split FASTA files + .fai indexes
// ============================================================

process SPLIT_GENOME {

    tag "splitting=${fasta.name}"

    input:
        path fasta

    output:
        path "chr*.fa",  emit: split_fastas
        path "chr*.fai", emit: split_fai

    script:
        """
        set -euo pipefail
        export PATH="/home/dev/miniforge3/bin:\$PATH"

        echo "==> [1/3] Creating split directory..."
        mkdir -p ref_genome_split

        echo "==> [2/3] Splitting genome by chromosome with faSplit..."
        faSplit byname ${fasta} ref_genome_split/

        echo "==> [3/3] Indexing each split FASTA..."
        for fa in ref_genome_split/*.fa; do
            echo "    Indexing: \$fa"
            samtools faidx "\$fa"
        done

        echo "==> Copying to working directory..."
        cp ref_genome_split/*.fa .
        cp ref_genome_split/*.fai .

        echo "==> Done! Split and indexed."
        """

    stub:
        """
        mkdir -p ref_genome_split
        touch ref_genome_split/chr6.fa
        touch ref_genome_split/chr6.fa.fai
        touch ref_genome_split/chr17.fa
        touch ref_genome_split/chr17.fa.fai
        """
}
