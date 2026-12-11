#!/bin/bash
# Fuzzing con ffuf sul target Uplinks (Express API)
# Uso: ./14_ffuf.sh [modo]   modi: files | params | api | all   (default: all)
B="${B:-http://154.57.164.78:39263}"
TOKENDIR="/css/.well-known/qa/07b2141270"
MODE="${1:-all}"
HERE="$(cd "$(dirname "$0")" && pwd)"

if ! command -v ffuf &> /dev/null; then
  echo "[-] ffuf non trovato. Installa: sudo apt install ffuf"
  exit 1
fi

# --- scelta wordlist: prova percorsi noti, poi fallback locale ---
pick_wl(){
  for p in "$@"; do [[ -f "$p" ]] && { echo "$p"; return; }; done
}
WL_DIR=$(pick_wl \
  /usr/share/seclists/Discovery/Web-Content/common.txt \
  /usr/share/seclists/Discovery/Web-Content/raft-medium-files.txt \
  /usr/share/wordlists/dirb/common.txt \
  /usr/share/wordlists/dirbuster/directory-list-2.3-medium.txt \
  "${HERE}/wordlist.txt")
WL_PARAMS=$(pick_wl \
  /usr/share/seclists/Discovery/Web-Content/burp-parameter-names.txt \
  "${HERE}/params.txt")

echo "[*] Target: ${B}"
echo "[*] Wordlist file:   ${WL_DIR}"
echo "[*] Wordlist params: ${WL_PARAMS}"
echo

if [[ "$MODE" == "files" || "$MODE" == "all" ]]; then
  echo "=== [1] FILE nella cartella del token ==="
  ffuf -u "${B}${TOKENDIR}/FUZZ" -w "${WL_DIR}" \
       -e .json,.txt,.js,.bak,.old,.zip -mc 200,301,302,401,403 -ac -c -ic
  echo
fi

if [[ "$MODE" == "params" || "$MODE" == "all" ]]; then
  echo "=== [2] PARAMETRI GET su openapi.json (esca = 37 byte) ==="
  ffuf -u "${B}${TOKENDIR}/openapi.json?FUZZ=1" -w "${WL_PARAMS}" \
       -mc all -ac -c -ic -fs 37
  echo
fi

if [[ "$MODE" == "api" || "$MODE" == "all" ]]; then
  echo "=== [3] ROTTE /api/ ==="
  ffuf -u "${B}/api/FUZZ" -w "${WL_DIR}" \
       -mc 200,301,302,401,403,405 -ac -c -ic
  echo
fi
