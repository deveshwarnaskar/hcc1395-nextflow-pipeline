// ============================================================
// Process: DOWNLOAD_EXOME_ANNOTATION
// ============================================================
// Downloads the SeqCapEZ_Exome_v3.0 Design Annotation files
// from Roche Nimblegen (hg19 coordinates).
// Removes the zip after extraction.
//
// Input:  none
// Output: extracted annotation directory
// ============================================================

process DOWNLOAD_EXOME_ANNOTATION {

    tag "exome_annotation"

    output:
        path "SeqCapEZ_Exome_v3.0_Design_Annotation_files", emit: exome_dir

    script:
        """
        set -euo pipefail

        echo "==> [1/4] Downloading SeqCapEZ Exome v3.0 annotation files..."
        wget -c https://sequencing.roche.com/content/dam/rochesequence/worldwide/resources/SeqCapEZ_Exome_v3.0_Design_Annotation_files.zip

        echo "==> [2/4] Extracting archive..."
        unzip -o SeqCapEZ_Exome_v3.0_Design_Annotation_files.zip

        echo "==> [3/4] Removing zip..."
        rm -f SeqCapEZ_Exome_v3.0_Design_Annotation_files.zip

        echo "==> [4/4] Done! Exome annotation files ready."
        """

    stub:
        """
        mkdir -p SeqCapEZ_Exome_v3.0_Design_Annotation_files
        """
}
