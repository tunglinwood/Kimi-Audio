#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=${1:-/data/kimi_pretrain}
PASSWORD=${WENETSPEECH_PASSWORD:-}
SESSION=${WENETSPEECH_TMUX_SESSION:-wenetspeech_dl}

if [[ -z "${PASSWORD}" ]]; then
  echo "WENETSPEECH_PASSWORD is required. Export it before running."
  exit 1
fi

REPO_DIR="${ROOT_DIR}/WenetSpeech"
RAW_DIR="${ROOT_DIR}/wenetspeech_raw"
OUT_DIR="${ROOT_DIR}/wenetspeech"

if [[ ! -d "${REPO_DIR}" ]]; then
  git clone https://github.com/wenet-e2e/WenetSpeech.git "${REPO_DIR}"
fi

mkdir -p "${REPO_DIR}/SAFEBOX"
echo "${PASSWORD}" > "${REPO_DIR}/SAFEBOX/password"

if tmux has-session -t "${SESSION}" 2>/dev/null; then
  echo "tmux session '${SESSION}' already exists. Attach with: tmux attach -t ${SESSION}"
  exit 0
fi

tmux new-session -d -s "${SESSION}" "cd \"${REPO_DIR}\" && bash utils/download_wenetspeech.sh \"${RAW_DIR}\" \"${OUT_DIR}\""

echo "Started WenetSpeech download in tmux session '${SESSION}'."
echo "Attach with: tmux attach -t ${SESSION}"
