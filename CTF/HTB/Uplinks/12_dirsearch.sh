#!/bin/bash
# Enumerazione contenuti con dirsearch
# Uso: ./12_dirsearch.sh [url]
TARGET="${1:-http://154.57.164.78:39263}"
OUTPUT="dirsearch_results.txt"

if ! command -v dirsearch &> /dev/null; then
  echo "[-] dirsearch non trovato. Installa: pipx install dirsearch   (oppure: sudo apt install dirsearch)"
  echo "[i] In alternativa: git clone https://github.com/maurosoria/dirsearch"
  exit 1
fi

echo "[*] dirsearch su ${TARGET}"
dirsearch -u "${TARGET}" \
  -e php,html,js,txt,json,zip,bak,old \
  -t 30 \
  --full-url \
  -o "${OUTPUT}"
echo "[*] Risultati in ${OUTPUT}"
