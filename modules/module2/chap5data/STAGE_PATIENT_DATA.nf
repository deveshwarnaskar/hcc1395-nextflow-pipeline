// ============================================================
// Process: STAGE_PATIENT_DATA
// ============================================================
// Stages patient FASTQ data. Two modes:
//
// 1. USER INPUT (params.fastq_dir provided):
//    Stages FASTQs from the user's directory. Handles both
//    tar archives and pre-extracted FASTQ files.
//
// 2. DOWNLOAD (params.fastq_dir empty - default):
//    Downloads pre-built FASTQ tar files from the server.
//    Extracts and stages them automatically.
//
// Expected directory structure:
//   fastq_dir/
//   ├── Exome_Norm/
//   │   ├── Exome_Norm_R1.fastq.gz
//   │   └── Exome_Norm_R2.fastq.gz
//   ├── Exome_Tumor/
//   ├── RNAseq_Norm/
//   ├── RNAseq_Tumor/
//   ├── WGS_Norm/
//   └── WGS_Tumor/
//
// Input:  fastq_dir (string path, empty = download default)
// Output: FASTQ files grouped by sample type
// ============================================================

process STAGE_PATIENT_DATA {

    tag "stage_patient_data"

    input:
        val fastq_dir

    output:
        path "Exome_Norm/**/*.fastq.gz",    emit: exome_norm
        path "Exome_Tumor/**/*.fastq.gz",   emit: exome_tumor
        path "RNAseq_Norm/**/*.fastq.gz",   emit: rnaseq_norm
        path "RNAseq_Tumor/**/*.fastq.gz",  emit: rnaseq_tumor
        path "WGS_Norm/**/*.fastq.gz",      emit: wgs_norm
        path "WGS_Tumor/**/*.fastq.gz",     emit: wgs_tumor

    script:
        def useInput = fastq_dir && fastq_dir.trim() && file(fastq_dir).isDirectory()
        """
        set -euo pipefail

        if [ "${useInput}" = "true" ]; then
            echo "==> Staging patient data from: ${fastq_dir}"

            # Copy all files to work directory
            cp -r ${fastq_dir}/* .

            # Extract any tar files if present
            find . -name "*.tar" -exec tar -xf {} \\;

            # Remove tar files after extraction
            find . -name "*.tar" -delete

            echo "==> Done! Patient data staged."
        else
            echo "==> No input directory provided. Downloading from server..."
            echo "==> Downloading FASTQ tar files for: ${params.chrs}..."

            wget -c ${params.data_server}/../../fastqs/${params.chrs}/Exome_Norm.tar
            wget -c ${params.data_server}/../../fastqs/${params.chrs}/Exome_Tumor.tar
            wget -c ${params.data_server}/../../fastqs/${params.chrs}/RNAseq_Norm.tar
            wget -c ${params.data_server}/../../fastqs/${params.chrs}/RNAseq_Tumor.tar
            wget -c ${params.data_server}/../../fastqs/${params.chrs}/WGS_Norm.tar
            wget -c ${params.data_server}/../../fastqs/${params.chrs}/WGS_Tumor.tar

            echo "==> Extracting tar files..."
            tar -xf Exome_Norm.tar
            tar -xf Exome_Tumor.tar
            tar -xf RNAseq_Norm.tar
            tar -xf RNAseq_Tumor.tar
            tar -xf WGS_Norm.tar
            tar -xf WGS_Tumor.tar

            rm -f *.tar

            echo "==> Done! FASTQ files downloaded and extracted."
        fi
        """

    stub:
        """
        mkdir -p Exome_Norm Exome_Tumor RNAseq_Norm RNAseq_Tumor WGS_Norm WGS_Tumor
        touch Exome_Norm/Exome_Norm_R1.fastq.gz
        touch Exome_Norm/Exome_Norm_R2.fastq.gz
        touch Exome_Tumor/Exome_Tumor_R1.fastq.gz
        touch Exome_Tumor/Exome_Tumor_R2.fastq.gz
        touch RNAseq_Norm/RNAseq_Norm_Lane1_R1.fastq.gz
        touch RNAseq_Norm/RNAseq_Norm_Lane1_R2.fastq.gz
        touch RNAseq_Norm/RNAseq_Norm_Lane2_R1.fastq.gz
        touch RNAseq_Norm/RNAseq_Norm_Lane2_R2.fastq.gz
        touch RNAseq_Tumor/RNAseq_Tumor_Lane1_R1.fastq.gz
        touch RNAseq_Tumor/RNAseq_Tumor_Lane1_R2.fastq.gz
        touch RNAseq_Tumor/RNAseq_Tumor_Lane2_R1.fastq.gz
        touch RNAseq_Tumor/RNAseq_Tumor_Lane2_R2.fastq.gz
        touch WGS_Norm/WGS_Norm_Lane1_R1.fastq.gz
        touch WGS_Norm/WGS_Norm_Lane1_R2.fastq.gz
        touch WGS_Norm/WGS_Norm_Lane2_R1.fastq.gz
        touch WGS_Norm/WGS_Norm_Lane2_R2.fastq.gz
        touch WGS_Norm/WGS_Norm_Lane3_R1.fastq.gz
        touch WGS_Norm/WGS_Norm_Lane3_R2.fastq.gz
        touch WGS_Tumor/WGS_Tumor_Lane1_R1.fastq.gz
        touch WGS_Tumor/WGS_Tumor_Lane1_R2.fastq.gz
        touch WGS_Tumor/WGS_Tumor_Lane2_R1.fastq.gz
        touch WGS_Tumor/WGS_Tumor_Lane2_R2.fastq.gz
        touch WGS_Tumor/WGS_Tumor_Lane3_R1.fastq.gz
        touch WGS_Tumor/WGS_Tumor_Lane3_R2.fastq.gz
        touch WGS_Tumor/WGS_Tumor_Lane4_R1.fastq.gz
        touch WGS_Tumor/WGS_Tumor_Lane4_R2.fastq.gz
        touch WGS_Tumor/WGS_Tumor_Lane5_R1.fastq.gz
        touch WGS_Tumor/WGS_Tumor_Lane5_R2.fastq.gz
        """
}
