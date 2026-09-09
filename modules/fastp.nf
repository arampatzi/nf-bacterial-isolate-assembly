process FASTP {
    tag "$meta.id"
    label 'process_medium'
    conda 'bioconda::fastp=1.3.6'
    container 'quay.io/biocontainers/fastp:1.3.6--h43da1c4_0'
    
    publishDir(
        path: { "${params.outdir}/fastp/${meta.id}" },
        mode: 'copy'
    )

    input:
    tuple val(meta), path(reads)

    output:
    tuple val(meta), path("${meta.id}_{1,2}.trim.fastq.gz"), emit: reads
    tuple val(meta), path("${meta.id}.fastp.json"), emit: json
    path "${meta.id}.fastp.html"

    script:
    """
    fastp \\
        --in1 ${reads[0]} \\
        --in2 ${reads[1]} \\
        --out1 ${meta.id}_1.trim.fastq.gz \\
        --out2 ${meta.id}_2.trim.fastq.gz \\
        --json ${meta.id}.fastp.json \\
        --html ${meta.id}.fastp.html \\
        --thread ${task.cpus}
    """
}
