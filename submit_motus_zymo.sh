#!/usr/bin/env bash
set -euo pipefail

# Navigation to the script's directory is not needed because Cwd is set by the task runner,
# but we expect to run this from Combined_Study or 16S-and-SM-data-integration.
WORKSPACE_DIR="/DCEG/Projects/Microbiome/Metagenomics/Combined_Study"
cd "${WORKSPACE_DIR}"

DATA_DIR="DataSets/Zymobiomics_Data"
OUT_DIR="16S-and-SM-data-integration/results/zymo/motus"
LOG_DIR="${OUT_DIR}/logs"
mkdir -p "${OUT_DIR}" "${LOG_DIR}"

# Zymobiomics MGS samples (4 samples)
declare -A SAMPLES
SAMPLES["SC718268_CCGGAATT-ACCGAATG_L001"]="${DATA_DIR}/NP0084-HE41/SC718268_CCGGAATT-ACCGAATG_L001_R1_001.fastq.gz ${DATA_DIR}/NP0084-HE41/SC718268_CCGGAATT-ACCGAATG_L001_R2_001.fastq.gz"
SAMPLES["SC718268_TGGATCAC-GCATTGGT_L001"]="${DATA_DIR}/NP0084-HE41/SC718268_TGGATCAC-GCATTGGT_L001_R1_001.fastq.gz ${DATA_DIR}/NP0084-HE41/SC718268_TGGATCAC-GCATTGGT_L001_R2_001.fastq.gz"
SAMPLES["SC718268_CAACCTAG-AGGTCTGT_L001"]="${DATA_DIR}/NP0084-HE42/SC718268_CAACCTAG-AGGTCTGT_L001_R1_001.fastq.gz ${DATA_DIR}/NP0084-HE42/SC718268_CAACCTAG-AGGTCTGT_L001_R2_001.fastq.gz"
SAMPLES["SC718268_TCTAACGC-CGCCTTAT_L001"]="${DATA_DIR}/NP0084-HE42/SC718268_TCTAACGC-CGCCTTAT_L001_R1_001.fastq.gz ${DATA_DIR}/NP0084-HE42/SC718268_TCTAACGC-CGCCTTAT_L001_R2_001.fastq.gz"

MEM="40g"
THREADS=16
WALLTIME="12:00:00"

JOB_IDS=()

echo "=== Submitting mOTUs Profiling Jobs ==="

for name in "SC718268_CCGGAATT-ACCGAATG_L001" "SC718268_TGGATCAC-GCATTGGT_L001" "SC718268_CAACCTAG-AGGTCTGT_L001" "SC718268_TCTAACGC-CGCCTTAT_L001"; do
    reads=(${SAMPLES[$name]})
    r1="${reads[0]}"
    r2="${reads[1]}"
    
    JOB_NAME="motus_${name}"
    
    JOB_OUT=$(sbatch \
      --partition=cgrq \
      --job-name="${JOB_NAME}" \
      --mem="${MEM}" \
      --cpus-per-task="${THREADS}" \
      --time="${WALLTIME}" \
      --output="${LOG_DIR}/${JOB_NAME}_%j.out" \
      --error="${LOG_DIR}/${JOB_NAME}_%j.err" \
      <<SBATCH_EOF
#!/bin/bash
conda run -n motus motus profile \\
  -f "${r1}" \\
  -r "${r2}" \\
  -n "${name}" \\
  -t ${THREADS} \\
  -o "${OUT_DIR}/${name}.motus"
SBATCH_EOF
)
    
    JOB_ID=$(echo "${JOB_OUT}" | awk '{print $NF}')
    echo "Submitted profiling job for ${name} (Job ID: ${JOB_ID})"
    JOB_IDS+=("${JOB_ID}")
done

# Now submit the merge job with dependency on all profiling jobs
DEP_STR=$(IFS=:; echo "${JOB_IDS[*]}")

echo "=== Submitting mOTUs Merge Job (Dependency: afterok:${DEP_STR}) ==="

sbatch \
  --partition=cgrq \
  --job-name="motus_merge" \
  --mem="8g" \
  --cpus-per-task=2 \
  --time="01:00:00" \
  --dependency=afterok:${DEP_STR} \
  --output="${LOG_DIR}/motus_merge_%j.out" \
  --error="${LOG_DIR}/motus_merge_%j.err" \
  <<SBATCH_EOF
#!/bin/bash
conda run -n motus motus merge \\
  -i "${OUT_DIR}/SC718268_CCGGAATT-ACCGAATG_L001.motus" \\
     "${OUT_DIR}/SC718268_TGGATCAC-GCATTGGT_L001.motus" \\
     "${OUT_DIR}/SC718268_CAACCTAG-AGGTCTGT_L001.motus" \\
     "${OUT_DIR}/SC718268_TCTAACGC-CGCCTTAT_L001.motus" \\
  -o "${OUT_DIR}/merged_zymo_motus.tsv"
SBATCH_EOF

echo ""
echo "All jobs submitted. Monitor queue with: squeue -u \$USER"
