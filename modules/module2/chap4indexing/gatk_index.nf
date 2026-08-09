// ============================================================
// Process: GATK_INDEX
// ============================================================
// Creates indexes for GATK VCF resource files using
// GATK IndexFeatureFile.
//
// Indexes: dbsnp138, hapmap, omni, 1000G, known_indels, Mills
//
// WARNING: Requires -Xmx24g (24GB Java heap). Ensure the
// execution environment has sufficient memory (~32GB total).
//
// Input:  gatk/ directory with VCF files
// Output: gatk/ directory with VCF + .tbi index files
// ============================================================

process GATK_INDEX {

    tag "gatk_index"

    input:
        path gatk_dir

    output:
        path "${gatk_dir}", emit: gatk_indexed

    script:
        """
        set -euo pipefail

        echo "==> Indexing GATK VCF resource files..."

        for vcf in ${gatk_dir}/*.vcf.gz; do
            echo "    Indexing: \$(basename \$vcf)"
            gatk --java-options '-Xmx24g' IndexFeatureFile --feature-file \$vcf
        done

        echo "==> Done! All GATK VCF files indexed."
        """

    stub:
        """
        touch ${gatk_dir}/Homo_sapiens_assembly38.dbsnp138.vcf.gz.tbi
        touch ${gatk_dir}/hapmap_3.3.hg38.vcf.gz.tbi
        touch ${gatk_dir}/1000G_omni2.5.hg38.vcf.gz.tbi
        touch ${gatk_dir}/1000G_phase1.snps.high_confidence.hg38.vcf.gz.tbi
        touch ${gatk_dir}/Homo_sapiens_assembly38.known_indels.vcf.gz.tbi
        touch ${gatk_dir}/Mills_and_1000G_gold_standard.indels.hg38.vcf.gz.tbi
        """
}
