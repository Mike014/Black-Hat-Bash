#!/bin/bash
# Adattato da ch05/directory_indexing_scanner.sh (fix grep: ricerca letterale con -F)
FILE="${1}"
OUTPUT_FOLDER="${2:-data}"

if [[ ! -s "${FILE}" ]]; then
  echo "Uso: ${0} <file_con_url> [cartella_output]"
  echo "Esempio di riga: https://154.57.164.82:30146/static/"
  exit 1
fi

while read -r line; do
  url=$(echo "${line}" | xargs)
  if [[ -n "${url}" ]]; then
    echo "Testing ${url} for Directory indexing..."
    if curl -skL "${url}" | grep -q -F -e "Index of /" -e "[PARENTDIR]"; then
      echo -e "\t -!- Directory indexing trovato su ${url}, download in \"${OUTPUT_FOLDER}\"..."
      mkdir -p "${OUTPUT_FOLDER}"
      wget -q --no-check-certificate -r -np -R "index.html*" "${url}" -P "${OUTPUT_FOLDER}"
    fi
  fi
done < "${FILE}"
