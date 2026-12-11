#!/bin/bash
# Adattato da ch04/curl_banner_grab.sh: legge gli header HTTP (Server, X-Powered-By...)
TARGET="${1:-http://154.57.164.82:30146}"

echo "[*] Header di ${TARGET}"
headers=$(curl -sk --head "${TARGET}")
if [[ -z "${headers}" ]]; then
  echo "[-] Nessuna risposta (prova http:// invece di https://)"
  exit 1
fi
echo "${headers}"
echo
echo "[+] Server: $(echo "${headers}" | grep -i '^Server:' | cut -d':' -f2- | xargs)"
echo "[+] X-Powered-By: $(echo "${headers}" | grep -i '^X-Powered-By:' | cut -d':' -f2- | xargs)"
