## Test Data Provenance

The data files `sample1_R1.fastq.gz` / `sample1_R2.fastq.gz` are the first 12,500 read pairs
taken from a real public paired-end Illumina MiSeq run:

- Accession: [DRR107079](https://www.ebi.ac.uk/ena/browser/view/DRR107079) (ENA)
- Organism: _Staphylococcus aureus_
- Original run: 546,821 read pairs, ~313 Mbp

I sub-sampled by streaming the first N records directly from the ENA FTP source:

```bash
curl -s "https://ftp.sra.ebi.ac.uk/vol1/fastq/DRR107/DRR107079/DRR107079_1.fastq.gz" \
    | gzcat | head -n 50000 | gzip > sample1_R1.fastq.gz
curl -s "https://ftp.sra.ebi.ac.uk/vol1/fastq/DRR107/DRR107079/DRR107079_2.fastq.gz" \
    | gzcat | head -n 50000 | gzip > sample1_R2.fastq.gz
```

### In scope:

Show the pipeline runs correctly end-to-end.

### Out of Scope:

Produce a usable genome assembly.

### Comments

- This setup gives ~2.5x genome coverage (7.14 Mbp of sequence across both mates, against a ~2.8 Mbp _S. aureus_ genome).
- At ~1x coverage (5,000 pairs), SPAdes' `--isolate` mode failed outright with "Invalid kmer coverage histogram".
- 2.5x is enough to build a valid coverage model, but still far short of real assembly depth.
- The resulting assembly is therefore expected to be fragmented.
