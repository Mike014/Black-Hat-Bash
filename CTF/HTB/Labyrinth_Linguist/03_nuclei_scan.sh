#!/bin/bash
# Adattato da ch05/nuclei-notifier.sh: niente email, tutte le severita', output su file
TARGET="${1:-http://154.57.164.82:30146}"
OUTPUT="nuclei_results.txt"

if ! command -v nuclei &> /dev/null; then
  echo "[-] nuclei non installato"
  exit 1
fi

echo "[*] Scansione Nuclei su ${TARGET}..."
nuclei -u "${TARGET}" -silent -no-color | tee "${OUTPUT}"
echo "[*] Risultati salvati in ${OUTPUT}"
