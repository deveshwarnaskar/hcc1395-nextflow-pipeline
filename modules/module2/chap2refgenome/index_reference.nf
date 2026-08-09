// ============================================================
// Process: INDEX_REFERENCE_GENOME
// ============================================================
// Generates:
//   - ref_genome.fa.fai  (samtools faidx)
//   - ref_genome.dict    (picard CreateSequenceDictionary)
//
// Skips if .fai and .dict already exist.
// ============================================================

process INDEX_REFERENCE_GENOME {

    tag "indexing=${fasta.name}"

    input:
        path fasta

    output:
        path "${fasta}.fai", emit: fai
        path "*.dict",      emit: dict

    script:
        """
        set -euo pipefail
        export PATH="/home/dev/miniforge3/pkgs/picard-3.4.0-hdfd78af_0/bin:\$PATH"

        if [ -f "${params.ref_dir}/${fasta}.fai" ] && [ -f "${params.ref_dir}/${fasta.baseName}.dict" ]; then
            echo "==> .fai and .dict already exist, copying from ${params.ref_dir}..."
            cp "${params.ref_dir}/${fasta}.fai" ${fasta}.fai
            cp "${params.ref_dir}/${fasta.baseName}.dict" ${fasta.baseName}.dict
        else
            echo "==> [1/3] Creating FASTA index with samtools..."
            samtools faidx ${fasta}

            echo "==> [2/3] Creating sequence dictionary with picard..."
            picard CreateSequenceDictionary \\
                R=${fasta} \\
                O=${fasta.baseName}.dict

            echo "==> [3/3] Done! Index and dictionary created."
        fi
        """

    stub:
        """
        touch ${fasta}.fai
        touch ${fasta.baseName}.dict
        """
}
