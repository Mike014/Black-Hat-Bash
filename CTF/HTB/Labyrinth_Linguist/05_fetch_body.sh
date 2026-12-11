#!/bin/bash
# Scarica e mostra il corpo della pagina principale (utile per capire l'app)
TARGET="${1:-http://154.57.164.82:30146}"
echo "[*] Corpo di ${TARGET}"
curl -sk "${TARGET}"
echo
