// ============================================================
// Process: SETUP_REFERENCE_GENOME
// ============================================================
// Downloads and extracts the human reference genome (GRCh38)
// from the course data server.
//
// Input:  chrs (e.g. "chr6_and_chr17")
// Output: ref_genome.fa
//
// Skips download if ref_genome.fa already exists.
// ============================================================

process SETUP_REFERENCE_GENOME {

    tag "chrs=${chrs}"

    input:
        val chrs

    output:
        path "ref_genome.fa", emit: fasta

    script:
        """
        set -euo pipefail

        if [ -f "${params.ref_dir}/ref_genome.fa" ]; then
            echo "==> ref_genome.fa already exists, copying from ${params.ref_dir}..."
            cp "${params.ref_dir}/ref_genome.fa" ref_genome.fa
        else
            echo "==> [1/5] Creating reference directory..."
            mkdir -p ${params.ref_dir}

            echo "==> [2/5] Downloading reference genome for: ${chrs}"
            wget -q --show-progress \\
                ${params.data_server}/${chrs}/ref_genome.tar \\
                -O ref_genome.tar

            echo "==> [3/5] Extracting archive..."
            tar -xf ref_genome.tar

            echo "==> [4/5] Removing archive..."
            rm -f ref_genome.tar

            echo "==> [5/5] Decompressing FASTA..."
            gunzip ref_genome.fa.gz
        fi

        echo "==> Done! ref_genome.fa is ready."
        """

    stub:
        """
        touch ref_genome.fa
        """
}
