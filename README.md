# nf-bacterial-isolate-assembly

A small Nextflow (DSL2) pipeline for bacterial isolate assembly and QC from paired-end Illumina reads.

## Scope

This pipeline performs four steps:

1. **fastp**: adapter/quality trimming, emits JSON + HTML QC reports
2. **SPAdes** (`--isolate` mode): _de novo_ assembly from trimmed reads
3. **QUAST**: reference-free assembly quality metrics
4. **MultiQC**: combines fastp + QUAST reports into one HTML report

**Out of scope**: annotation, MLST, AMR calling, taxonomic classification, long-read support.

## Requirements

- [Nextflow](https://www.nextflow.io/) ≥ 23.10.0 (Java 17+)
- One of: [Docker](https://www.docker.com/), [Singularity](https://sylabs.io/singularity/) or [Conda](https://docs.conda.io/)/[Miniforge](https://github.com/conda-forge/miniforge)

No other local tool installs are required as every process runs in a container (or Conda environment) pinned to a specific version.

## Quickstart

Run the bundled test profile with a sub-sampled public dataset:

```bash
git clone https://github.com/arampatzi/nf-bacterial-isolate-assembly.git
cd nf-bacterial-isolate-assembly
nextflow run main.nf -profile test,docker
```

Run on your own data:

```bash
nextflow run main.nf --input samplesheet.csv --outdir results -profile docker
```

## Input format

A CSV samplesheet with a header row and one line per sample:

```csv
sample,fastq_1,fastq_2
sample1,/path/to/sample1_R1.fastq.gz,/path/to/sample1_R2.fastq.gz
sample2,/path/to/sample2_R1.fastq.gz,/path/to/sample2_R2.fastq.gz
```

- `sample`: sample ID, used to tag and name every output file
- `fastq_1` / `fastq_2`: absolute or relative paths to paired-end FASTQ files (gzipped or not)

## Parameters

| Parameter  | Required | Default   | Description                    |
| ---------- | -------- | --------- | ------------------------------ |
| `--input`  | yes      | _(none)_  | Path to the samplesheet CSV    |
| `--outdir` | no       | `results` | Directory for pipeline outputs |

You can select the preferred execution profile separately via `-profile` (see below).

## Execution profiles

| Profile       | Use case                                                 |
| ------------- | -------------------------------------------------------- |
| `docker`      | Run all processes in Docker containers                   |
| `singularity` | Run all processes in Singularity containers              |
| `conda`       | Run all processes in per-process Conda environments      |
| `test`        | Small resource footprint + bundled sub-sampled test data |

Profiles combine, e.g. `-profile test,docker` (test data + Docker) or `-profile test,conda` (test data + Conda). Exactly one of `docker`/`singularity`/`conda` should be given per run.

## Resources and retry behaviour

Each process carries a `process_low` / `process_medium` / `process_high` label (`conf/base.config`).

On failure with an exit code typical of an OOM-kill or scheduler timeout (128+signal range, plus SGE's 104), a task is automatically retried up to twice, with memory scaling per attempt (`memory * task.attempt`) (Note: a retry always gets more memory than the attempt that failed).

## Output

```
results/
├── fastp/<sample>/
│   ├── <sample>_1.trim.fastq.gz
│   ├── <sample>_2.trim.fastq.gz
│   ├── <sample>.fastp.json
│   └── <sample>.fastp.html
├── spades/<sample>/
│   ├── <sample>.scaffolds.fasta
│   ├── <sample>.contigs.fasta
│   └── <sample>.spades.log
├── quast/<sample>/<sample>_quast/
│   ├── report.tsv / report.html / report.pdf
│   └── ...(plots, Icarus viewer, logs)
└── multiqc/
    ├── multiqc_report.html
    └── multiqc_data/
```

## Example

```bash
nextflow run main.nf -profile test,docker
```

completes in ~1 minute (Docker, single sample, `conf/test.config` resource limits) and produces:

```
results/
├── fastp/sample1/
│   ├── sample1_1.trim.fastq.gz
│   ├── sample1_2.trim.fastq.gz
│   ├── sample1.fastp.json
│   └── sample1.fastp.html
├── spades/sample1/
│   ├── sample1.scaffolds.fasta
│   ├── sample1.contigs.fasta
│   └── sample1.spades.log
├── quast/sample1/sample1_quast/
│   └── report.tsv   (# contigs: 1763, N50: 1260, GC: 32.66%)
└── multiqc/
    └── multiqc_report.html
```

The test dataset (`test_data/`, see its own [README](test_data/README.md) for full provenance) is a real-data, low-coverage (~2.5x) sub-sample of a public _S. aureus_ MiSeq run, which is suffecient for SPAdes to build a valid assembly graph, but too shallow for a complete genome. The GC content (32.66%) corresponds to _S. aureus_, while the fragmentation (1763 contigs) is expected as a direct consequence of the coverage.

## License

MIT — see [LICENSE](LICENSE).
