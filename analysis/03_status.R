# Wo hat 2027 schon begonnen? Rechnet den Stand für den Moment des Laufs.
# Läuft zu Silvester in der GitHub Action jede Minute, darum nur Base R.
# Schreibt output/live/daten.tsv, anmerkung.txt und titel.txt. Alle hängen nur
# vom Stand ab, nicht von der Minute: Ändert sich nichts, bleiben sie gleich.
#
# Starten mit: Rscript analysis/03_status.R
# Andere Uhrzeit (UTC): SILVESTER_JETZT="2026-12-31 18:20" Rscript analysis/03_status.R
# Heute so tun, als wäre Silvester: SILVESTER_TAGE_VOR=17 Rscript analysis/03_status.R

# Lesen ----

# aus analysis/01_zeitzonen_holen.R, eine Zeile je Fläche der Karte (Land und Gruppe)
flaechen <- read.csv("output/flaechen.csv", encoding = "UTF-8", colClasses = "character")

# aus analysis/01_zeitzonen_holen.R, eine Zeile je Gruppe, für die Anmerkung
gruppen <- read.csv("output/gruppen.csv", encoding = "UTF-8")

# von Hand geschrieben: Überschriften der Nacht, je mit der Wiener Zeit, ab der sie gilt
titel <- read.csv("titel.csv", encoding = "UTF-8")

# aus grafiken/dw_silvester_karte.R, die Kartenfarben aus der Palette
farben <- read.csv("output/farben.csv", encoding = "UTF-8")


# Rechnen ----

jetzt <- Sys.time()
if (nzchar(Sys.getenv("SILVESTER_JETZT"))) {
  jetzt <- as.POSIXct(Sys.getenv("SILVESTER_JETZT"), tz = "UTC")
}

# Probelauf vor Silvester: Die Uhr läuft normal, nur um so viele Tage vorgestellt
if (nzchar(Sys.getenv("SILVESTER_TAGE_VOR"))) {
  jetzt <- jetzt + as.numeric(Sys.getenv("SILVESTER_TAGE_VOR")) * 24 * 60 * 60
}

minuten_seit <- function(mitternacht_utc) {
  mitternacht <- as.POSIXct(mitternacht_utc, format = "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  as.numeric(difftime(jetzt, mitternacht, units = "mins"))
}

minuten_flaeche <- minuten_seit(flaechen$mitternacht_utc)

flaechen$status <- "Noch 2026"
flaechen$status[minuten_flaeche >= 0] <- "Schon 2027"

# Anmerkung unter der Karte: wer zuletzt dran war, wer als Nächstes kommt.
# gruppen.csv ist nach Mitternacht sortiert.
minuten_gruppe <- minuten_seit(gruppen$mitternacht_utc)
vorbei <- which(minuten_gruppe >= 0)
kommend <- which(minuten_gruppe < 0)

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
  "Je Fläche ein Land oder der Teil eines Landes, in dem das neue Jahr im selben ",
  "Moment beginnt, samt Sommerzeit auf der Südhalbkugel. Grundlage sind die IANA-Zeitzonendatenbank ",
  "und die Grenzen des Projekts timezone-boundary-builder (Stand 2026f). ",
  "In Xinjiang gilt offiziell die Pekinger Zeit, manche Menschen vor Ort nutzen die ",
  "Xinjiang-Zeit zwei Stunden später; die Karte zeigt die offizielle Zeit. ",
  "Die Antarktis fehlt.</details>"
)

# Überschrift: die letzte, deren Zeit erreicht ist. Davor gilt die erste.
titel_ab <- as.POSIXct(titel$ab, format = "%Y-%m-%d %H:%M", tz = "Europe/Vienna")
# Nur die Anzeige auf UTC wie jetzt, sonst warnt R beim Vergleich
attr(titel_ab, "tzone") <- "UTC"
aktuell <- titel[max(1, which(titel_ab <= jetzt)), ]

# Die Pille hat die Farbe, die der Ort gerade auf der Karte hat
farbe <- farben[farben$status == aktuell$status, ]
pille <- paste0(
  '<span style="background:', farbe$farbe, ";color:", farbe$schrift,
  ";font-weight:700;padding:0 4px;border-radius:3px;",
  'box-decoration-break:clone;-webkit-box-decoration-break:clone">', aktuell$pille, "</span>"
)
ueberschrift <- sub(aktuell$pille, pille, aktuell$titel, fixed = TRUE)
ueberschrift <- paste0('<span style="font-weight:500">', ueberschrift, "</span>")


# Ausgeben ----

dir.create("output/live", showWarnings = FALSE)

# Tabulator statt Komma: "Silvester, 11 Uhr" enthält ein Komma
write.table(
  flaechen[, c("id", "status", "land", "wann", "utc", "teil")],
  "output/live/daten.tsv",
  sep = "\t",
  quote = FALSE,
  row.names = FALSE,
  fileEncoding = "UTF-8"
)

writeLines(paste0(zuletzt, naechstes, methodik), "output/live/anmerkung.txt", useBytes = TRUE)
writeLines(ueberschrift, "output/live/titel.txt", useBytes = TRUE)
