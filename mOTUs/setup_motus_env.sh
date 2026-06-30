#!/usr/bin/env bash
# setup_motus_env.sh — One-time setup for the mOTUs v4.0.4 conda environment
#
# This script:
#   1. Creates the conda environment from mOTUs4-conda.yaml
#   2. Replaces vsearch v2.31.0 (AVX2) with v2.22.1 (non-AVX2) for compute node compatibility
#   3. Installs polars[rtcompat] for CPU compatibility on older nodes (no AVX2)
#   4. Creates a symlink to the mOTUs marker gene database
#
# Usage:
#   bash mOTUs/setup_motus_env.sh
#
# Prerequisites:
#   - mamba or conda installed
#   - qiime2-amplicon-2024.5 environment with vsearch 2.22.1 (for the binary swap)
#   - mOTUs database already downloaded at the DB_PATH below
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_NAME="motus"
DB_PATH="/DCEG/Projects/Microbiome/Metagenomics/database/mOTUs/db_mOTU"
VSEARCH_SOURCE="/home/wany/.conda/envs/qiime2-amplicon-2024.5/bin/vsearch"

echo "=== Step 1: Creating conda environment '${ENV_NAME}' ==="
mamba create -n "${ENV_NAME}" -y --override-channels -c conda-forge -c bioconda \
    python=3.12 bwa=0.7.19 vsearch pip

echo ""
echo "=== Step 2: Installing motus-tool via pip ==="
conda run -n "${ENV_NAME}" pip install motus-tool==4.0.4

echo ""
echo "=== Step 3: Installing polars[rtcompat] for CPU compatibility ==="
conda run -n "${ENV_NAME}" pip install "polars[rtcompat]"

echo ""
echo "=== Step 4: Replacing vsearch binary (AVX2 → non-AVX2) ==="
VSEARCH_DEST="$(conda run -n "${ENV_NAME}" which vsearch)"
if [[ -f "${VSEARCH_SOURCE}" ]]; then
    mv "${VSEARCH_DEST}" "${VSEARCH_DEST}.avx2.bak"
    ln -s "${VSEARCH_SOURCE}" "${VSEARCH_DEST}"
    echo "Replaced vsearch with non-AVX2 version from: ${VSEARCH_SOURCE}"
else
    echo "WARNING: ${VSEARCH_SOURCE} not found. You may need to manually provide a non-AVX2 vsearch binary."
fi

echo ""
echo "=== Step 5: Creating database symlink ==="
SITE_PACKAGES="$(conda run -n "${ENV_NAME}" python -c 'import site; print(site.getsitepackages()[0])')"
MOTUS_PKG_DIR="${SITE_PACKAGES}/motus"
if [[ -d "${DB_PATH}" ]]; then
    ln -sf "${DB_PATH}" "${MOTUS_PKG_DIR}/db_mOTU"
    echo "Linked database: ${MOTUS_PKG_DIR}/db_mOTU → ${DB_PATH}"
else
    echo "WARNING: Database not found at ${DB_PATH}."
    echo "         Download it with: conda run -n ${ENV_NAME} motus downloadMGDB"
fi

echo ""
echo "=== Setup complete ==="
echo "Verify with: conda run -n ${ENV_NAME} motus profile --help"
