// ============================================================
// Process: DOWNLOAD_GATK_RESOURCES
// ============================================================
// Downloads GATK resource files from Google Cloud Storage:
//   SNP calibration: dbsnp138, hapmap, omni, 1000G
//   Indel calibration: known_indels, Mills
//   Interval lists: wgs_calling_regions, scattered_calling_intervals
//
// Also compresses dbsnp138.vcf with bgzip.
//
// Input:  output directory name
// Output: gatk/ directory with all resource files
// ============================================================

process DOWNLOAD_GATK_RESOURCES {

    tag "gatk_resources"

    output:
        path "gatk", emit: gatk_resources

    script:
        """
        set -euo pipefail

        mkdir -p gatk
        cd gatk

        echo "==> [1/8] Downloading dbsnp138..."
        gsutil cp gs://genomics-public-data/resources/broad/hg38/v0/Homo_sapiens_assembly38.dbsnp138.vcf .

        echo "==> [2/8] Compressing dbsnp138 with bgzip..."
        bgzip --threads ${task.cpus} Homo_sapiens_assembly38.dbsnp138.vcf

        echo "==> [3/8] Downloading hapmap..."
        gsutil cp gs://genomics-public-data/resources/broad/hg38/v0/hapmap_3.3.hg38.vcf.gz .

        echo "==> [4/8] Downloading 1000G omni..."
        gsutil cp gs://genomics-public-data/resources/broad/hg38/v0/1000G_omni2.5.hg38.vcf.gz .

        echo "==> [5/8] Downloading 1000G high-confidence SNPs..."
        gsutil cp gs://genomics-public-data/resources/broad/hg38/v0/1000G_phase1.snps.high_confidence.hg38.vcf.gz .

        echo "==> [6/8] Downloading known indels..."
        gsutil cp gs://genomics-public-data/resources/broad/hg38/v0/Homo_sapiens_assembly38.known_indels.vcf.gz .

        echo "==> [7/8] Downloading Mills indels..."
        gsutil cp gs://genomics-public-data/resources/broad/hg38/v0/Mills_and_1000G_gold_standard.indels.hg38.vcf.gz .

        echo "==> [8/8] Downloading interval lists..."
        gsutil cp gs://genomics-public-data/resources/broad/hg38/v0/wgs_calling_regions.hg38.interval_list .
        gsutil cp -r gs://genomics-public-data/resources/broad/hg38/v0/scattered_calling_intervals/ .

        echo "==> Done! All GATK resources downloaded."
        """

    stub:
        """
        mkdir -p gatk
        touch gatk/Homo_sapiens_assembly38.dbsnp138.vcf.gz
        touch gatk/hapmap_3.3.hg38.vcf.gz
        touch gatk/1000G_omni2.5.hg38.vcf.gz
        touch gatk/1000G_phase1.snps.high_confidence.hg38.vcf.gz
        touch gatk/Homo_sapiens_assembly38.known_indels.vcf.gz
        touch gatk/Mills_and_1000G_gold_standard.indels.hg38.vcf.gz
        touch gatk/wgs_calling_regions.hg38.interval_list
        mkdir -p gatk/scattered_calling_intervals
        """
}
