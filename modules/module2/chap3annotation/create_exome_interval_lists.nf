// ============================================================
// Process: CREATE_EXOME_INTERVAL_LISTS
// ============================================================
// Creates interval lists from BED files using Picard BedToIntervalList.
//
// For full exome BED files: downloads full genome dict (all chrs)
// For chr6/chr17 subset: uses existing ref_genome.dict from chapter 2
//
// Input:  exome_regions.bed, probe_regions.bed (subset)
//         full_exome_bed, full_capture_bed (full genome)
// Output: 4 interval list files
// ============================================================

process CREATE_EXOME_INTERVAL_LISTS {

    tag "exome_interval_lists"

    input:
        path exome_regions_bed
        path probe_regions_bed
        path full_exome_bed
        path full_capture_bed

    output:
        path "exome_regions.bed.interval_list",                 emit: exome_interval_list
        path "probe_regions.bed.interval_list",                 emit: probe_interval_list
        path "full_exome.interval_list",                        emit: full_exome_interval_list
        path "full_capture.interval_list",                      emit: full_capture_interval_list

    script:
        """
        set -euo pipefail
        export PATH="/home/dev/miniforge3/pkgs/picard-3.4.0-hdfd78af_0/bin:\$PATH"

        echo "==> [1/5] Downloading full genome dictionary..."
        mkdir -p temp
        wget -q -P temp http://genomedata.org/pmbio-workshop/references/genome/all/ref_genome.dict

        echo "==> [2/5] Creating interval list for exome regions (chr6/chr17)..."
        picard BedToIntervalList \\
            I=${exome_regions_bed} \\
            O=exome_regions.bed.interval_list \\
            SD=${params.ref_dir}/ref_genome.dict

        echo "==> [3/5] Creating interval list for probe regions (chr6/chr17)..."
        picard BedToIntervalList \\
            I=${probe_regions_bed} \\
            O=probe_regions.bed.interval_list \\
            SD=${params.ref_dir}/ref_genome.dict

        echo "==> [4/5] Creating interval list for full exome targets..."
        picard BedToIntervalList \\
            I=${full_exome_bed} \\
            O=full_exome.interval_list \\
            SD=temp/ref_genome.dict

        echo "==> [5/5] Creating interval list for full capture targets..."
        picard BedToIntervalList \\
            I=${full_capture_bed} \\
            O=full_capture.interval_list \\
            SD=temp/ref_genome.dict

        echo "==> Cleaning up temporary files..."
        rm -rf temp/

        echo "==> Done! All interval lists created."
        """

    stub:
        """
        touch exome_regions.bed.interval_list
        touch probe_regions.bed.interval_list
        touch full_exome.interval_list
        touch full_capture.interval_list
        """
}
