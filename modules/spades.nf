process SPADES {
    tag "$meta.id"
    label 'process_high'
    conda 'bioconda::spades=4.3.0'
    container 'quay.io/biocontainers/spades:4.3.0--hde4eca7_1'

    publishDir(
        path: { "${params.outdir}/spades/${meta.id}" },
        mode: 'copy'
    )

    input:
    tuple val(meta), path(reads)

    output:
    tuple val(meta), path("${meta.id}.scaffolds.fasta"), emit: scaffolds
    path "${meta.id}.contigs.fasta"
    path "${meta.id}.spades.log"

    script:
    def mem = task.memory ? task.memory.toGiga() : 4
    """
    spades.py \\
        --isolate \\
        -1 ${reads[0]} \\
        -2 ${reads[1]} \\
        -o spades_${meta.id} \\
        -t ${task.cpus} \\
        -m ${mem}

    mv spades_${meta.id}/scaffolds.fasta ${meta.id}.scaffolds.fasta
    mv spades_${meta.id}/contigs.fasta ${meta.id}.contigs.fasta
    mv spades_${meta.id}/spades.log ${meta.id}.spades.log
    """
}
