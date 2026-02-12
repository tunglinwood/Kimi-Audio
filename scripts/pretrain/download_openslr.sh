#!/usr/bin/env bash
set -euo pipefail

DEST_DIR=${1:-/data/kimi_pretrain/raw}
mkdir -p "${DEST_DIR}"

ARIA2=$(command -v aria2c || true)

fetch() {
  local url="$1"
  local file
  file=$(basename "${url}")
  if [[ -n "${ARIA2}" ]]; then
    "${ARIA2}" -x 8 -s 8 -c -d "${DEST_DIR}" -o "${file}" "${url}"
  else
    wget -c -O "${DEST_DIR}/${file}" "${url}"
  fi
}

# AISHELL-1 (Apache-2.0)
fetch "https://openslr.elda.org/resources/33/data_aishell.tgz"
fetch "https://openslr.elda.org/resources/33/resource_aishell.tgz"

# THCHS-30 (Apache-2.0)
fetch "https://openslr.elda.org/resources/18/data_thchs30.tgz"
fetch "https://openslr.elda.org/resources/18/resource.tgz"
fetch "https://openslr.elda.org/resources/18/test-noise.tgz"

# ST-CMDS (CC BY-NC-ND)
fetch "https://openslr.elda.org/resources/38/ST-CMDS-20170001_1-OS.tar.gz"

# Primewords (CC BY-NC-ND)
fetch "https://openslr.elda.org/resources/47/primewords_md_2018_set1.tar.gz"

# MAGICDATA (CC BY-NC-ND)
fetch "https://openslr.elda.org/resources/68/train_set.tar.gz"
fetch "https://openslr.elda.org/resources/68/dev_set.tar.gz"
fetch "https://openslr.elda.org/resources/68/test_set.tar.gz"
fetch "https://openslr.elda.org/resources/68/metadata.tar.gz"

echo "OpenSLR downloads complete in ${DEST_DIR}"
