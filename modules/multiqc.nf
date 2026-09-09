process MULTIQC {
    label 'process_low'
    conda 'bioconda::multiqc=1.27.1'
    container 'quay.io/biocontainers/multiqc:1.27.1--pyhdfd78af_0'

    publishDir(
        path: { "${params.outdir}/multiqc" },
        mode: 'copy'
    )

    input:
    path '*'

    output:
    path "multiqc_report.html"
    path "multiqc_data"

    script:
    """
    multiqc .
    """
}
