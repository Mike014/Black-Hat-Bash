#!/bin/bash
# Registrazione + login + ricognizione autenticata su Uplinks (Express)
# Modifica USER/PASS/EMAIL se vuoi. I campi del form sono configurabili sotto.
B="${B:-http://154.57.164.78:39263}"
COOKIES="cookies.txt"

USER="${USER:-pentest$RANDOM}"
PASS="${PASS:-Passw0rd!123}"
ACCOUNT="${ACCOUNT:-Pine Street Cafe}"

# nomi dei campi del form (visti dallo step 0)
F_USER="username"
F_PASS="password"
F_ACCOUNT="account"

line(){ echo "-----------------------------------------------------------"; }

line
echo "[0] Form di /register e /login (per vedere i campi reali)"
echo ">> REGISTER"; curl -s "$B/register" | grep -ioE '<input[^>]*|<form[^>]*|name="[^"]*"|action="[^"]*"|method="[^"]*"'
echo ">> LOGIN";    curl -s "$B/login"    | grep -ioE '<input[^>]*|<form[^>]*|name="[^"]*"|action="[^"]*"|method="[^"]*"'

line
echo "[1] Registrazione come ${USER} / ${PASS} (account: ${ACCOUNT})"
curl -s -i -c "$COOKIES" "$B/register" \
  --data-urlencode "${F_USER}=${USER}" \
  --data-urlencode "${F_PASS}=${PASS}" \
  --data-urlencode "${F_ACCOUNT}=${ACCOUNT}" \
  | head -20

line
echo "[2] Login (cookie salvati in ${COOKIES})"
curl -s -i -c "$COOKIES" "$B/login" \
  --data-urlencode "${F_USER}=${USER}" \
  --data-urlencode "${F_PASS}=${PASS}" \
  | head -20
echo ">> cookie ottenuti:"; cat "$COOKIES" 2>/dev/null | grep -v '^#'

line
echo "[3] Ricognizione AUTENTICATA"
echo ">> X-Debug-Info da autenticato (il token/percorso cambia?)"
curl -s -D - -o /dev/null -b "$COOKIES" "$B/" | grep -i "x-debug-info"
echo ">> /dashboard"
curl -s -b "$COOKIES" "$B/dashboard" | grep -oiE '<h1[^>]*>.*</h1>|<a [^>]*href="[^"]+"|src="[^"]+"|<form[^>]*|name="[^"]+"' | sort -u | head -40
echo ">> /support"
curl -s -o /dev/null -w "   HTTP %{http_code}\n" -b "$COOKIES" "$B/support"
echo ">> openapi.json (autenticato)"
curl -s -b "$COOKIES" "$B/css/.well-known/qa/07b2141270/openapi.json"; echo
line
echo "[i] Se i campi del form sono diversi (es. 'user' invece di 'username'),"
echo "    modifica F_USER/F_PASS/F_ACCOUNT in cima allo script e rilancia."
