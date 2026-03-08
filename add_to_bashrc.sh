#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASHRC="${HOME}/.bashrc"
LINE="source \"${SCRIPT_DIR}/linux-cheat.sh\""

if [[ ! -f "${BASHRC}" ]]; then
  touch "${BASHRC}"
fi

if ! grep -Fxq "${LINE}" "${BASHRC}"; then
  echo "${LINE}" >> "${BASHRC}"
  echo "Строка добавлена в ${BASHRC}: ${LINE}"
else
  echo "Строка уже есть в ${BASHRC}, ничего не делаю."
fi
