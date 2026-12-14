# Ein Durchlauf zu Silvester: Stand rechnen, Datawrapper nachziehen.
# Die GitHub Action ruft das jede Minute auf, mit DW_KEY und CHART_ID.
# Von Hand: DW_KEY=$(cat ~/.ssh/datawrapper_dst) CHART_ID=LFsIF Rscript aktualisieren.R
#
# analysis/01 und 02 laufen nicht mit: Zeitzonen und Basiskarte stehen fest.

source("analysis/03_status.R")

upload <- system2(
  "grafiken/dw_aktualisieren.sh",
  c(Sys.getenv("CHART_ID"), "output/live/daten.tsv", "output/live/anmerkung.txt", "output/live/titel.txt")
)

# Fehler beim Hochladen an die Action weitergeben
quit(status = upload)
