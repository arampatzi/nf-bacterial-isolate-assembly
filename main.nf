/*
 * Bacerial isolate short-read assembly and QC
 * Pipeline: fastp -> SPAdes -> QUAST -> MultiQC
 */

// Placeholder process
process CHECK_READS {
    tag "$meta.id"

    input:
    tuple val(meta), path(reads)

    output:
    tuple val(meta), path(reads), emit: reads

    script:
    """
    echo "Sample: ${meta.id}"
    ls -la ${reads}
    """
}

def parseSamplesheet(row) {
    if (!row.sample || !row.fastq_1 || !row.fastq_2) {
        error "The samplesheet row is not formed properly. Expected columns [sample,fastq_1,fastq_2]: ${row}"
    }
    def meta  = [id: row.sample]
    def reads = [file(row.fastq_1, checkIfExists: true), file(row.fastq_2, checkIfExists: true)]
    return [meta, reads]
}

workflow {

    if (!params.input) {
        error "Forgot something? Point me to the data. Missing required parameter --input <samplesheet.csv>"
    }

    ch_reads = Channel
        .fromPath(params.input, checkIfExists: true)
        .splitCsv(header: true)
        .map { row -> parseSamplesheet(row) }

    CHECK_READS(ch_reads)
    CHECK_READS.out.reads.view { meta, reads -> "Checked sample: ${meta.id}" }
}
