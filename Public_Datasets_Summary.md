# Public Datasets Summary

**Last updated:** 2026-05-19  
**Source:** NCBI SRA (queried via Entrez eUtils API)

---

## Overview

This project includes **one locally available dataset (Patrick/BCH)** and five external public datasets identified for potential inclusion in the Combined Study analysis, all providing paired 16S amplicon and shotgun metagenomics (MGS/WGS) data from human gut microbiome studies.

---

## Dataset Stats

### Locally Available Dataset

| # | Author | BioProject | Total Samples | 16S Samples | MGS Samples | Sample Types |
|---|--------|------------|:-------------:|:-----------:|:-----------:|:------------:|
| 0 | **Patrick (BCH)** \* | PRJNA906201 | **107** | **107** | **107** | 43 fecal (BCH-F) + 64 healthy (BCH-h) |

\* Already downloaded and processed locally in `DataSets/Patrick_SRA_Data/`

### Public Datasets (External SRA)

| # | Author | BioProject | Total Runs | 16S (AMPLICON) | MGS (WGS) | Other |
|---|--------|------------|:----------:|:--------------:|:---------:|:-----:|
| 1 | Barker-Tejeda | PRJNA991269 | 256 | 0 | 128 | 128 (WXS = host exome) |
| 2 | Nagata | PRJNA832909 | 1,118 | 558 | 560 | 0 |
| 3 | Peters | PRJNA541981 | 113 | 48 | 48 | 17 |
| 4 | Peterson | PRJNA695570 | 2,380 | 613 | 1,767 | 0 |
| 5 | Wastyk | PRJNA743361 | 437 | 311 | 126 | 0 |
| | **Total** | | **4,304** | **1,530** | **2,629** | **145** |

---

## Per-Dataset Details

### 0. Patrick (BCH) — PRJNA906201 ⭐ *Locally Available*
- **Publication:** Boston Children's Hospital (BCH) microbiome cohort
- **SRA Study:** SRP410329
- **16S samples:** 107 (AMPLICON, paired-end; SRR22438056–SRR22438216 range)
- **MGS samples:** 107 (WGS, paired-end; SRR22438003–SRR22438258 range)
- **All samples are fully paired (1:1 16S ↔ WGS)**
- **Sample breakdown:**
  - `BCH-F` (fecal / colorectal cancer): **43 samples**
  - `BCH-h` (healthy controls): **64 samples**
- **Local paths:**
  - 16S: `DataSets/Patrick_SRA_Data/16S_RAW/` (107 × R1+R2 fastq.gz)
  - MGS: `DataSets/Patrick_SRA_Data/WGS_RAW/` (107 × R1+R2 fastq.gz)
  - Mapping: `DataSets/Patrick_SRA_Data/16S_WGS_sample_name_mappings.csv`
- **Note:** This is the primary dataset already processed through the full pipeline.

---

### 1. Barker-Tejeda — PRJNA991269
- **Publication:** [Nature Communications (2024)](https://www.nature.com/articles/s41467-024-47182-y)
- **16S runs:** 0 — no 16S data in SRA
- **MGS runs:** 128 (SRR25176xxx; `WGS`, `LibrarySource=METAGENOMIC`, SINGLE-end, Illumina MiSeq)
- **Other:** 128 runs (SRR25213xxx; `WXS`, `LibrarySource=GENOMIC`, SINGLE-end) — these are **host whole-exome sequencing**, not microbiome data
- **Platform:** Illumina MiSeq
- **Institution:** SAN PABLO CEU (Spain)
- **Note:** ⚠️ **MGS-only** dataset. The 128 WXS runs are host exome data (same subjects) and should be excluded from microbiome analysis. Only 128 WGS runs are usable for MGS. No 16S pairing possible.

---

### 2. Nagata — PRJNA832909
- **Publication:** [Gastroenterology (2022)](https://www.sciencedirect.com/science/article/pii/S0016508522003547?via%3Dihub)
- **16S runs:** 558 (AMPLICON, paired-end, Illumina MiSeq)
- **MGS runs:** 560 (WGS, paired-end, Illumina MiSeq)
- **Platform:** Illumina MiSeq
- **Institution:** Waseda University (Japan)
- **Note:** Well-balanced dataset with nearly equal 16S and WGS counts. Good candidate for paired analysis.

---

### 3. Peters — PRJNA541981
- **Publication:** [Genome Medicine (2019)](https://link.springer.com/article/10.1186/s13073-019-0672-4)
- **16S runs:** 48 (AMPLICON, paired-end, Illumina MiSeq)
- **MGS runs:** 48 (WGS, paired-end, Illumina MiSeq)
- **Other:** ~17 runs with unclassified/other strategies
- **Platform:** Illumina MiSeq
- **Institution:** NYU School of Medicine
- **Note:** Smaller but well-paired dataset (melanoma patients). LibraryName indicates explicit "16S" labeling.

---

### 4. Peterson — PRJNA695570
- **Publication:** [Frontiers in Microbiology (2021)](https://www.frontiersin.org/journals/microbiology/articles/10.3389/fmicb.2021.670336/full)
- **16S runs:** 613 (AMPLICON, `v4v5` region, paired-end)
- **MGS runs:** 1,767 (WGS, `RANDOM` selection, `METAGENOMIC` source, paired-end)
- **Platform:** Illumina NextSeq 550
- **Institution:** Klepac-Ceraj Lab, Wellesley College
- **Paired sample analysis (verified from full SRA runinfo):**
  - Samples with **both** 16S + WGS: **613** (fully paired)
  - Samples with **WGS only** (no 16S): **1,154**
  - Samples with **16S only**: **0**
  - Total unique sample names: **1,767**
- **Note:** ⚠️ The dataset contains multiple submission batches (2021–2024). Only **613 of 1,767 WGS samples** have a matching 16S run. The claimed figure of 1,190 16S + 1,190 MGS in the paper **does not match** the current SRA deposit — the paper may describe a larger collection than what was fully released. Verify against the paper's supplementary table before use.

---

### 5. Wastyk — PRJNA743361
- **Publication:** [Cell (2021)](https://www.cell.com/cell/fulltext/S0092-8674(21)00754-6)
- **16S runs:** 311 (AMPLICON)
- **MGS runs:** 126 (WGS, Illumina NovaSeq 6000)
- **Platform:** NovaSeq 6000 (WGS), MiSeq (16S)
- **Institution:** Sonnenburg Lab, Stanford
- **Note:** Fermented food diet intervention study. 16S data is the majority (~71%). WGS runs are high-depth (NovaSeq).

---

## Data Type Counts by Strategy (SRA LibraryStrategy field)

| SRA Strategy | Equivalent | Datasets with this type |
|---|---|---|
| `AMPLICON` | 16S rRNA amplicon | Nagata, Peters, Peterson, Wastyk |
| `WGS` | Shotgun metagenomics | All 5 (Barker-Tejeda, Nagata, Peters, Peterson, Wastyk) |
| `WXS` | Whole exome (flagged) | Barker-Tejeda only |

---

## Notes on Patrick SRA Data

The datasets above are **separate** from the existing Patrick SRA data already processed in this project.
Before downloading, cross-check sample IDs against:
- `DataSets/Patrick_SRA_Data/`
- `DataSets/16S_WGS_sample_name_mappings.csv`

to avoid duplication.
