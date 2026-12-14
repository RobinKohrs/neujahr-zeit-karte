# Wo hat 2027 schon begonnen? Rechnet den Stand für den Moment des Laufs.
# Läuft zu Silvester in der GitHub Action jede Minute, darum nur Base R.
# Schreibt output/live/daten.tsv und output/live/anmerkung.txt. Beide hängen
# nur vom Stand ab, nicht von der Minute: Ändert sich nichts, bleiben sie gleich.
#
# Starten mit: Rscript analysis/03_status.R
# Andere Uhrzeit (UTC): SILVESTER_JETZT="2026-12-31 18:20" Rscript analysis/03_status.R

# Lesen ----

# aus analysis/01_zeitzonen_holen.R, eine Zeile je Gruppe
gruppen <- read.csv("output/gruppen.csv", encoding = "UTF-8")


# Rechnen ----

jetzt <- Sys.time()
if (nzchar(Sys.getenv("SILVESTER_JETZT"))) {
  jetzt <- as.POSIXct(Sys.getenv("SILVESTER_JETZT"), tz = "UTC")
}

mitternacht <- as.POSIXct(gruppen$mitternacht_utc, format = "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
minuten_seit_mitternacht <- as.numeric(difftime(jetzt, mitternacht, units = "mins"))

gruppen$status <- "Noch 2026"
gruppen$status[minuten_seit_mitternacht >= 0] <- "Schon 2027"
gruppen$status[minuten_seit_mitternacht >= 0 & minuten_seit_mitternacht < 60] <- "Gerade Mitternacht"

gruppen$wann <- paste0(gruppen$tag_wien, ", ", gruppen$uhrzeit_wien)

# Anmerkung unter der Karte: wer zuletzt dran war, wer als Nächstes kommt.
# gruppen.csv ist nach Mitternacht sortiert.
vorbei <- which(minuten_seit_mitternacht >= 0)
kommend <- which(minuten_seit_mitternacht < 0)

zuletzt <- ""
if (length(vorbei) > 0) {
  i <- max(vorbei)
  zuletzt <- paste0("<b>Zuletzt</b> um ", gruppen$uhrzeit_wien[i], ": ", gruppen$laender[i], ". ")
}

naechstes <- "<b>Überall hat 2027 begonnen.</b> "
if (length(kommend) > 0) {
  i <- min(kommend)
  naechstes <- paste0("<b>Als Nächstes</b> um ", gruppen$uhrzeit_wien[i], ": ", gruppen$laender[i], ". ")
}

methodik <- paste0(
  "<details><summary>Methodik</summary>",
  "Je Fläche die Zeitzonen, in denen das neue Jahr im selben Moment beginnt, ",
  "samt Sommerzeit auf der Südhalbkugel. Grundlage sind die IANA-Zeitzonendatenbank ",
  "und die Grenzen des Projekts timezone-boundary-builder (Stand 2026f). ",
  "In Xinjiang gilt offiziell die Pekinger Zeit, viele Menschen vor Ort leben nach der ",
  "Xinjiang-Zeit zwei Stunden später; die Karte zeigt die offizielle Zeit. ",
  "Die Antarktis fehlt.</details>"
)


# Ausgeben ----

dir.create("output/live", showWarnings = FALSE)

# Tabulator statt Komma: Die Länderlisten enthalten Kommas
write.table(
  gruppen[, c("id", "status", "wann", "utc", "laender")],
  "output/live/daten.tsv",
  sep = "\t",
  quote = FALSE,
  row.names = FALSE,
  fileEncoding = "UTF-8"
)

writeLines(paste0(zuletzt, naechstes, methodik), "output/live/anmerkung.txt", useBytes = TRUE)
