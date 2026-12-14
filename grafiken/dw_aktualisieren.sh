#!/usr/bin/env bash
# Schiebt den Live-Stand, die Überschrift und die Anmerkung in das Datawrapper-Chart.
# Veröffentlicht nur, was schon einmal veröffentlicht wurde: Das erste Mal
# passiert im Editor.
#
# Aufruf: grafiken/dw_aktualisieren.sh <chart_id> <daten.tsv> <anmerkung.txt> <titel.txt>
# Braucht den API-Key in DW_KEY. Mit DW_DRY_RUN=1 nur zeigen, was sich ändert.
set -euo pipefail

chart_id="$1"
daten="$2"
anmerkung="$3"
titel="$4"

api="https://api.datawrapper.de/v3/charts/$chart_id"
auth="Authorization: Bearer $DW_KEY"

# Vergleich mit dem Chart, nicht mit dem letzten Lauf: So holt ein Lauf
# nach, was ein fehlgeschlagener liegen gelassen hat.
chart=$(curl --fail --silent --show-error "$api" --header "$auth")
titel_jetzt=$(printf "%s" "$chart" | jq --raw-output '.title')
titel_neu=$(cat "$titel")

daten_gleich=0
if curl --fail --silent --show-error "$api/data" --header "$auth" | cmp --silent - "$daten"; then
  daten_gleich=1
fi

if [ "$daten_gleich" = "1" ] && [ "$titel_jetzt" = "$titel_neu" ]; then
  echo "$chart_id: Stand unverändert, nichts zu tun"
  exit 0
fi

if [ "${DW_DRY_RUN:-}" = "1" ]; then
  echo "$chart_id: Probelauf, im Chart würde sich ändern:"
  echo "Titel: $titel_jetzt"
  echo "    -> $titel_neu"
  curl --fail --silent --show-error "$api/data" --header "$auth" | diff - "$daten" || true
  exit 0
fi

curl --fail --silent --show-error --output /dev/null --request PUT "$api/data" \
  --header "$auth" \
  --header "content-type: text/csv" \
  --data-binary "@$daten"

texte=$(jq --null-input --rawfile titel "$titel" --rawfile notiz "$anmerkung" \
  '{title: ($titel | rtrimstr("\n")), metadata: {annotate: {notes: ($notiz | rtrimstr("\n"))}}}')
curl --fail --silent --show-error --output /dev/null --request PATCH "$api" \
  --header "$auth" \
  --header "content-type: application/json" \
  --data "$texte"

veroeffentlicht=$(printf "%s" "$chart" | jq --raw-output '.publishedAt // empty')
if [ -z "$veroeffentlicht" ]; then
  echo "$chart_id: Entwurf aktualisiert. Noch nie veröffentlicht, bleibt so."
  exit 0
fi

curl --fail --silent --show-error --output /dev/null --request POST "$api/publish" --header "$auth"
echo "$chart_id: aktualisiert und neu veröffentlicht"
