process QUAST {
    tag "$meta.id"
    label 'process_low'
    container 'quay.io/biocontainers/quast:5.3.0--py313pl5321h5ca1c30_2'

    publishDir(
        path: { "${params.outdir}/quast/${meta.id}" },
        mode: 'copy'
    )

    input:
    tuple val(meta), path(assembly)

    output:
    tuple val(meta), path("quast_results"), emit: results

    script:
    """
    quast.py \\
        --output-dir quast_results \\
        --threads ${task.cpus} \\
        --labels ${meta.id} \\
        ${assembly}
    """
}
