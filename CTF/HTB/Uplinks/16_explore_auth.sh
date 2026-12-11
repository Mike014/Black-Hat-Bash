#!/bin/bash
# Esplora le pagine autenticate (richiede cookies.txt da 15_auth_recon.sh)
# Uso: ./16_explore_auth.sh
B="${B:-http://154.57.164.78:39263}"
COOKIES="cookies.txt"

if [[ ! -f "$COOKIES" ]]; then
  echo "[-] ${COOKIES} non trovato. Esegui prima ./15_auth_recon.sh"
  exit 1
fi

line(){ echo "==========================================================="; }

# pagine da ispezionare
PAGES=(/support /dashboard /dashboard/ /account /me /profile /settings /export /provisioning /router /tickets)

for pg in "${PAGES[@]}"; do
  code=$(curl -s -L -o /dev/null -w "%{http_code}" -b "$COOKIES" "$B$pg")
  echo ">> ${pg} -> HTTP ${code}"
done

for pg in /support /dashboard; do
  line
  echo "# TESTO di ${pg}"
  curl -s -L -b "$COOKIES" "$B$pg" | sed 's/<[^>]*>//g' | grep -vE '^\s*$' | sed 's/^[[:space:]]*//' | head -50
  echo
  echo "# FORM / INPUT / LINK / BOTTONI di ${pg}"
  curl -s -L -b "$COOKIES" "$B$pg" \
    | grep -ioE '<form[^>]*|<input[^>]*|<textarea[^>]*|<button[^>]*|<select[^>]*|<a [^>]*href="[^"]+"|action="[^"]+"|name="[^"]+"|placeholder="[^"]+"' \
    | sort -u | head -60
done

line
echo "# JS referenziati nelle pagine autenticate (spesso contengono le rotte API)"
curl -s -L -b "$COOKIES" "$B/dashboard" "$B/support" | grep -oiE 'src="[^"]+\.js[^"]*"' | sort -u
