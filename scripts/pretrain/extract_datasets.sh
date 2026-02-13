#!/usr/bin/env bash
set -euo pipefail

RAW_DIR=${1:-/data/kimi_pretrain/raw}
OUT_DIR=${2:-/data/kimi_pretrain/extracted}

mkdir -p "${OUT_DIR}"

extract_tar() {
  local archive="$1"
  local target="$2"
  if [[ ! -f "${archive}" ]]; then
    echo "[skip] Missing archive: ${archive}"
    return
  fi
  mkdir -p "${target}"
  echo "[extract] ${archive} -> ${target}"
  tar -xzf "${archive}" -C "${target}"
}

# AISHELL-1
extract_tar "${RAW_DIR}/data_aishell.tgz" "${OUT_DIR}/aishell"
extract_tar "${RAW_DIR}/resource_aishell.tgz" "${OUT_DIR}/aishell_resource"

# THCHS-30
extract_tar "${RAW_DIR}/data_thchs30.tgz" "${OUT_DIR}/thchs30"
extract_tar "${RAW_DIR}/resource.tgz" "${OUT_DIR}/thchs30_resource"
extract_tar "${RAW_DIR}/test-noise.tgz" "${OUT_DIR}/thchs30_noise"

# ST-CMDS
extract_tar "${RAW_DIR}/ST-CMDS-20170001_1-OS.tar.gz" "${OUT_DIR}/st_cmds"

# Primewords
extract_tar "${RAW_DIR}/primewords_md_2018_set1.tar.gz" "${OUT_DIR}/primewords"

# MAGICDATA
extract_tar "${RAW_DIR}/train_set.tar.gz" "${OUT_DIR}/magicdata/train"
extract_tar "${RAW_DIR}/dev_set.tar.gz" "${OUT_DIR}/magicdata/dev"
extract_tar "${RAW_DIR}/test_set.tar.gz" "${OUT_DIR}/magicdata/test"
extract_tar "${RAW_DIR}/metadata.tar.gz" "${OUT_DIR}/magicdata/metadata"

echo "Extraction complete under ${OUT_DIR}"
