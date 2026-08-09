// ============================================================
// Process: LIFTOVER_EXOME_COORDS
// ============================================================
// Converts exome coordinates from hg19 to hg38 using UCSC liftOver.
//
// Steps:
//   1. Download hg19->hg38 chain file
//   2. Run liftOver on primary and capture targets
//   3. Create standard BED format (chr, start, stop)
//   4. Sort and merge BED files
//   5. Subset to target chromosomes (chr6, chr17)
//
// Input:  exome_dir (extracted annotation files from Roche)
// Output: full + subset BED files, unmapped files
// ============================================================

process LIFTOVER_EXOME_COORDS {

    tag "liftover_exome"

    input:
        path exome_dir

    output:
        path "exome_regions.bed",                                    emit: exome_regions
        path "probe_regions.bed",                                    emit: probe_regions
        path "SeqCap_EZ_Exome_v3_hg38_primary_targets.v2.sort.merge.bed", emit: full_exome_bed
        path "SeqCap_EZ_Exome_v3_hg38_capture_targets.v2.sort.merge.bed", emit: full_capture_bed
        path "unMapped.bed",                                         emit: unmapped_primary
        path "unMapped1.bed",                                        emit: unmapped_capture

    script:
        """
        set -euo pipefail

        echo "==> [1/7] Downloading hg19->hg38 chain file..."
        wget -c http://hgdownload.cse.ucsc.edu/goldenPath/hg19/liftOver/hg19ToHg38.over.chain.gz

        echo "==> [2/7] Running liftOver on primary targets..."
        liftOver \
            ${exome_dir}/SeqCap_EZ_Exome_v3_hg19_primary_targets.bed \
            hg19ToHg38.over.chain.gz \
            SeqCap_EZ_Exome_v3_hg38_primary_targets.bed \
            unMapped.bed

        echo "==> [3/7] Running liftOver on capture targets..."
        liftOver \
            ${exome_dir}/SeqCap_EZ_Exome_v3_hg19_capture_targets.bed \
            hg19ToHg38.over.chain.gz \
            SeqCap_EZ_Exome_v3_hg38_capture_targets.bed \
            unMapped1.bed

        echo "==> [4/7] Creating standard BED format (chr, start, stop)..."
        cut -f 1-3 SeqCap_EZ_Exome_v3_hg38_primary_targets.bed > SeqCap_EZ_Exome_v3_hg38_primary_targets.v2.bed
        cut -f 1-3 SeqCap_EZ_Exome_v3_hg38_capture_targets.bed > SeqCap_EZ_Exome_v3_hg38_capture_targets.v2.bed

        echo "==> [5/7] Sorting BED files..."
        bedtools sort -i SeqCap_EZ_Exome_v3_hg38_primary_targets.v2.bed > SeqCap_EZ_Exome_v3_hg38_primary_targets.v2.sort.bed
        bedtools sort -i SeqCap_EZ_Exome_v3_hg38_capture_targets.v2.bed > SeqCap_EZ_Exome_v3_hg38_capture_targets.v2.sort.bed

        echo "==> [6/7] Merging overlapping regions..."
        bedtools merge -i SeqCap_EZ_Exome_v3_hg38_primary_targets.v2.sort.bed > SeqCap_EZ_Exome_v3_hg38_primary_targets.v2.sort.merge.bed
        bedtools merge -i SeqCap_EZ_Exome_v3_hg38_capture_targets.v2.sort.bed > SeqCap_EZ_Exome_v3_hg38_capture_targets.v2.sort.merge.bed

        echo "==> [7/7] Subsetting to ${params.chrs}..."
        grep -w -P "^chr6|^chr17" SeqCap_EZ_Exome_v3_hg38_primary_targets.v2.sort.merge.bed > exome_regions.bed
        grep -w -P "^chr6|^chr17" SeqCap_EZ_Exome_v3_hg38_capture_targets.v2.sort.merge.bed > probe_regions.bed

        echo "==> Done! Exome coordinates converted and subsetted."
        """

    stub:
        """
        touch exome_regions.bed
        touch probe_regions.bed
        touch SeqCap_EZ_Exome_v3_hg38_primary_targets.v2.sort.merge.bed
        touch SeqCap_EZ_Exome_v3_hg38_capture_targets.v2.sort.merge.bed
        touch unMapped.bed
        touch unMapped1.bed
        """
}
