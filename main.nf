/*
 * Bacterial isolate short-read assembly and QC
 * Pipeline: fastp -> SPAdes -> QUAST -> MultiQC
 */

include { FASTP   } from './modules/fastp.nf'
include { SPADES  } from './modules/spades.nf'
include { QUAST   } from './modules/quast.nf'
include { MULTIQC } from './modules/multiqc.nf'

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

    FASTP(ch_reads)
    SPADES(FASTP.out.reads)
    QUAST(SPADES.out.scaffolds)

    ch_multiqc_input = FASTP.out.json
        .map { meta, json -> json }
        .mix(QUAST.out.results.map { meta, dir -> dir })
        .collect()

    MULTIQC(ch_multiqc_input)
}
