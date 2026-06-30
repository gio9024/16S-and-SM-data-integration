# mOTUs v4.0.4 — Marker Gene-Based Taxonomic Profiling Pipeline

## Overview

This directory contains scripts for running [mOTUs v4.0.4](https://github.com/motu-tool/mOTUs) (marker gene-based Operational Taxonomic Units) on the CCAD-CGR HPC cluster. mOTUs profiles microbial communities by aligning reads to 10 universal single-copy marker gene families, providing species-level taxonomic resolution.

### Pipeline Summary

```
Paired FASTQ → bwa mem (marker gene alignment) → MGC counting → mOTU profiling → merge
```

## Tool Versions

| Tool | Version | Source |
|---|---|---|
| mOTUs (motus-tool) | 4.0.4 | pip (PyPI) |
| bwa | 0.7.19 | bioconda |
| vsearch | 2.22.1 | Symlinked from qiime2 env (non-AVX2 binary) |
| polars | 1.42.1 + rtcompat | pip (CPU-compatible runtime) |
| Python | 3.12 | conda-forge |

## Database

| Property | Value |
|---|---|
| Database name | mOTUs Marker Gene Database (MGDB) |
| Database version | 4.0 |
| Database date | 2024-08-09 |
| Taxonomy | GTDB |
| Marker genes | 3,436,254 |
| Marker gene clusters (MGCs) | 2,075,157 |
| mOTUs (species-level OTUs) | 124,295 |
| Reference genomes | 3,161,841 |
| Size on disk | ~9.1 GB |

### Database Location

```
/DCEG/Projects/Microbiome/Metagenomics/database/mOTUs/db_mOTU
```

> **Note:** The database is NOT committed to this repository. It is accessed via a symlink created during environment setup (see below).

## Environment Setup

### Prerequisites

- `mamba` or `conda` installed
- Access to the CCAD-CGR cluster (compute nodes use Intel Xeon E5-2670 v2 — Ivy Bridge, **no AVX2 support**)

### Installation

```bash
bash mOTUs/setup_motus_env.sh
```

This script handles the following:

1. Creates conda env `motus` with Python 3.12, bwa 0.7.19, vsearch, and pip
2. Installs `motus-tool==4.0.4` via pip
3. Installs `polars[rtcompat]` for CPU compatibility (polars default requires AVX2)
4. Replaces the vsearch 2.31.0 binary (requires AVX2) with vsearch 2.22.1 (no AVX2)
5. Creates a symlink from the motus package to the shared database

### Known Issues & Workarounds

| Issue | Root Cause | Fix Applied |
|---|---|---|
| `vsearch: Illegal instruction` on compute nodes | vsearch 2.31.0 compiled with AVX2; Ivy Bridge nodes lack AVX2 | Symlink to vsearch 2.22.1 from `qiime2-amplicon-2024.5` env |
| `polars: Missing required CPU features (avx2)` | polars-runtime-32 requires AVX2 | Install `polars[rtcompat]` to add `polars-runtime-compat` |
| `mOTUs marker gene database not downloaded` | pip-installed motus looks for `db_mOTU` in `site-packages/motus/` | Symlink from package dir to shared database path |
| `defaults` channel 403 Forbidden | Cluster network blocks Anaconda defaults channel | Use `--override-channels -c conda-forge -c bioconda` only |

## Running the Pipeline

### Zymobiomics Benchmark Samples (4 samples)

```bash
bash submit_motus_zymo.sh
```

This submits:
- **4 profiling jobs** (one per sample, 16 threads, 40 GB RAM each)
- **1 merge job** (depends on all 4 profiling jobs completing)

### Input Data Location

```
/DCEG/Projects/Microbiome/Metagenomics/Combined_Study/DataSets/Zymobiomics_Data/
├── NP0084-HE41/
│   ├── SC718268_CCGGAATT-ACCGAATG_L001_R{1,2}_001.fastq.gz
│   └── SC718268_TGGATCAC-GCATTGGT_L001_R{1,2}_001.fastq.gz
└── NP0084-HE42/
    ├── SC718268_CAACCTAG-AGGTCTGT_L001_R{1,2}_001.fastq.gz
    └── SC718268_TCTAACGC-CGCCTTAT_L001_R{1,2}_001.fastq.gz
```

### Output Locations

Results are written to (not committed to this repository):

```
16S-and-SM-data-integration/results/zymo/motus/
├── SC718268_CCGGAATT-ACCGAATG_L001.motus          # Per-sample profile
├── SC718268_TGGATCAC-GCATTGGT_L001.motus
├── SC718268_CAACCTAG-AGGTCTGT_L001.motus
├── SC718268_TCTAACGC-CGCCTTAT_L001.motus
├── merged_zymo_motus.tsv                           # Merged table (all 4 samples)
├── *.motus.bam                                     # BWA alignment files
├── *.motus.mgc                                     # MGC count intermediates
├── *.motus.relab                                   # Relative abundance profiles
├── *.motus.inserts.gz                              # Insert count files
└── logs/                                           # SLURM job logs
    ├── motus_SC718268_*_%j.out
    ├── motus_SC718268_*_%j.err
    └── motus_merge_%j.{out,err}
```

### SLURM Job Parameters

| Parameter | Profiling Jobs | Merge Job |
|---|---|---|
| Partition | cgrq | cgrq |
| Memory | 40 GB | 8 GB |
| CPUs | 16 | 2 |
| Wall time | 12 hours | 1 hour |
| Typical runtime | 54–83 min | <1 min |

## Zymobiomics Benchmark Results

### Species Detected (all 4 replicates)

All 8 expected bacterial species from the ZymoBIOMICS Microbial Community Standard were detected:

| Expected Species | mOTU ID | Avg Counts | Status |
|---|---|---|---|
| *Limosilactobacillus fermentum* | mOTUv4.0_001567 | 5,029 | ✅ |
| *Staphylococcus aureus* | mOTUv4.0_002558 | 4,191 | ✅ |
| *Enterococcus faecalis* | mOTUv4.0_000730 | 4,152 | ✅ |
| *Listeria monocytogenes* (B+D) | mOTUv4.0_089271 + 000755 | 3,622 | ✅ |
| *Escherichia coli* | mOTUv4.0_000063 | 3,548 | ✅ |
| *Bacillus spizizenii* | mOTUv4.0_015645 | 3,240 | ✅ |
| *Salmonella enterica* | mOTUv4.0_000472 | 3,047 | ✅ |
| *Pseudomonas aeruginosa* | mOTUv4.0_002594 | 3,051 | ✅ |

### Minor False Positives (<1% of total counts)

| Species | Total Counts (all 4 samples) | Likely Cause |
|---|---|---|
| *Pseudomonas paraeruginosa* | 96 | Close relative of *P. aeruginosa* |
| *Salmonella houtenae* | 73 | Cross-mapping with *S. enterica* |
| *Listeria innocua* | 3 | Close relative of *L. monocytogenes* |
| Various *Bacillus* spp. | 10 | Close relatives of *B. subtilis* |

## Comparison with Kraken2/Bracken (Pipeline 2)

| Metric | Kraken2/Bracken | mOTUs v4.0.4 |
|---|---|---|
| All 8 Zymo species detected | ✅ | ✅ |
| Taxonomic resolution | Genus | **Species** |
| False positives | *Shigella* (0.35%), *Homo* (0.27%) | Minor (<1% total) |
| Taxonomy system | NCBI | GTDB |
| Database source | NCBI RefSeq (Jan 2024) | mOTUs MGDB v4.0 (Aug 2024) |
| Database size | 148 GB | 9.1 GB |
| Quantification method | k-mer read counts | Marker gene insert-scaled counts |
| RAM requirement | ~100 GB | ~40 GB |

### Key Advantages of mOTUs over Kraken2/Bracken

- **Species-level resolution**: Identifies *B. spizizenii*, *S. aureus*, *P. aeruginosa* vs. genus-level *Bacillus*, *Staphylococcus*, *Pseudomonas*
- **No *Shigella* false positive**: Kraken2 reports *Shigella* due to *E. coli*/*Shigella* cross-mapping
- **No host contamination artifacts**: mOTUs ignores non-microbial reads
- **Smaller database footprint**: 9.1 GB vs. 148 GB

## File Structure

```
mOTUs/
├── mOTUs4-conda.yaml       # Conda environment specification
├── setup_motus_env.sh       # One-time environment setup script
└── README.md                # This file

submit_motus_zymo.sh         # SLURM job submission script for Zymobiomics samples
```

## References

- Ruscheweyh, Milanese et al. (2022). *Cultivation-independent genomes greatly expand taxonomic-profiling capabilities of mOTUs across various environments.* Microbiome. [DOI: 10.1186/s40168-022-01410-z](https://doi.org/10.1186/s40168-022-01410-z)
- Dmitrijeva, Ruscheweyh et al. (2025). *The mOTUs online database provides web-accessible genomic context to taxonomic profiling of microbial communities.* Nucleic Acids Research. [DOI: 10.1093/nar/gkae1004](https://doi.org/10.1093/nar/gkae1004)
