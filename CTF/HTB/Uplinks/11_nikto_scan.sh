#!/bin/bash
# Scansione con Nikto del target (web server scanner)
# Uso: ./11_nikto_scan.sh [host] [porta]
HOST="${1:-154.57.164.78}"
PORT="${2:-39263}"
OUTPUT="nikto_results.txt"

if ! command -v nikto &> /dev/null; then
  echo "[-] nikto non installato. Installa con: sudo apt install nikto"
  exit 1
fi

echo "[*] Scansione Nikto su http://${HOST}:${PORT} ..."
echo "[*] Output salvato in ${OUTPUT}"
echo "-----------------------------------------------------------"

# -host/-port: target ; -o/-Format: salva anche su file di testo ; -Tuning per default completo
nikto -host "${HOST}" -port "${PORT}" -o "${OUTPUT}" -Format txt 2>&1 | tee -a "${OUTPUT}"

echo "-----------------------------------------------------------"
echo "[*] Completato. Risultati in ${OUTPUT}"
