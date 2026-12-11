#!/bin/bash
# Raccoglie X-Debug-Info (header) e commenti HTML / percorsi trapelati su tutte le pagine.
B="${B:-http://154.57.164.78:39263}"
C="cookies.txt"
[[ -f "$C" ]] || echo "[!] cookies.txt mancante: le pagine autenticate daranno redirect"

PAGES=(/ /login /register /support /dashboard /tickets/10042 /logout /nope404 \
       /robots.txt /sitemap.xml)

for pg in "${PAGES[@]}"; do
  echo "=========================================================="
  echo "## ${pg}"
  # header X-Debug-Info
  curl -s -D - -o /dev/null -b "$C" "$B$pg" | grep -i "x-debug-info" | sed 's/^/   [hdr] /'
  # body: commenti HTML + percorsi /staging /.well-known + token hex
  body=$(curl -s -b "$C" "$B$pg")
  echo "$body" | grep -oE '<!--.*-->' | sed 's/^/   [cmt] /'
  echo "$body" | grep -oE '/(staging|css/.well-known|exports?|debug|qa)/[A-Za-z0-9._/-]+' | sort -u | sed 's/^/   [path] /'
  echo "$body" | grep -oiE '[a-f0-9]{10}' | sort -u | sed 's/^/   [hex10] /'
done
echo "=========================================================="
echo "[i] Cerco: percorsi gia' popolati (non 'export pending'), o token nuovi da provare."
