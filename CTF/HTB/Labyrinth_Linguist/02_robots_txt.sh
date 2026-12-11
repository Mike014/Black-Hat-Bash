#!/bin/bash
# Adattato da ch05/curl_fetch_robots_txt.sh
TARGET_URL="${1:-http://154.57.164.82:30146}"

robots=$(curl -sk "${TARGET_URL}/robots.txt")
if [[ -z "${robots}" ]] || echo "${robots}" | grep -qi "<html"; then
  echo "[-] robots.txt assente o non valido"
  exit 0
fi

while read -r line; do
  path=$(echo "${line}" | awk -F'Disallow: ' '{print $2}' | tr -d '\r')
  if [[ -n "${path}" ]]; then
    url="${TARGET_URL}${path}"
    status_code=$(curl -sk -o /dev/null -w "%{http_code}" "${url}")
    echo "URL: ${url} -> ${status_code}"
  fi
done <<< "${robots}"
