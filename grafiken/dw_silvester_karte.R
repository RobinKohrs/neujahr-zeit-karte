# Grafik: Wo das Jahr 2027 schon begonnen hat, live zu Silvester
# Chart:  https://app.datawrapper.de/chart/LFsIF/
# Ordner: 467997
#
# Legt die Karte einmal an und hält Farben, Tooltip und Basiskarte fest.
# Daten, Titel und Anmerkung zieht zu Silvester die GitHub Action nach
# (aktualisieren.R), die Titel stehen in titel.csv.
# Voraussetzung: analysis/01 bis 03 sind gelaufen.
#
# Starten mit: LC_ALL=en_US.UTF-8 Rscript grafiken/dw_silvester_karte.R
# Probelauf:   DW_DRY_RUN=1 LC_ALL=en_US.UTF-8 Rscript grafiken/dw_silvester_karte.R

devtools::load_all("/Users/rk/projects/personal/r/dw")
source("~/projects/colors/exports/palette.R")

api_key <- dw_key_dst()
dw_dir <- 467997

ressort <- ressorts$panorama
farbe_noch <- ressort$kontext
# Veilchen statt Schiefer: die Gegenfarbe zum grünen Grund, 4,2:1
farbe_schon <- farben[["veilchen"]]

# Die Action kennt die Palette nicht: Farben für die Pille im Titel als Datei
write.csv(
  data.frame(
    status = c("Schon 2027", "Noch 2026"),
    farbe = c(farbe_schon, farbe_noch),
    schrift = c(ressort$schrift_auf_highlight, ressort$schrift)
  ),
  "output/farben.csv",
  row.names = FALSE,
  fileEncoding = "UTF-8"
)


# Lesen ----

# aus analysis/03_status.R, Stand des letzten Laufs
daten <- read.delim("output/live/daten.tsv", encoding = "UTF-8", colClasses = "character")
anmerkung <- paste(readLines("output/live/anmerkung.txt", encoding = "UTF-8"), collapse = " ")

# aus analysis/02_basiskarte.R
basiskarte <- "output/basiskarte.topojson"


# Grafik ----

titel_html <- function(...) {
  paste0('<span style="font-weight:500">', ..., "</span>")
}

betont <- function(text) {
  paste0('<span style="font-weight:700">', text, "</span>")
}

titel <- titel_html(betont("25 Stunden"), " lang beginnt irgendwo auf der Welt das neue Jahr")

# Die eingebaute Legende zeigt nur Farben, die gerade auf der Karte sind.
# Vor Mitternacht in Kiribati wäre das nur "Noch 2026", darum von Hand.
feld <- function(farbe, text) {
  paste0(
    '<span style="white-space:nowrap;margin-right:12px">',
    '<span style="display:inline-block;width:12px;height:12px;border-radius:2px;',
    "margin-right:6px;vertical-align:-1px;background:", farbe, '"></span>', text, "</span>"
  )
}

intro <- paste0(
  "Zeitzonen der Welt in der Silvesternacht, laufend aktualisiert. Uhrzeiten nach Wiener Zeit",
  "<br>",
  feld(farbe_schon, "Schon 2027"),
  feld(farbe_noch, "Noch 2026")
)

# Status als Pille in der Farbe der Fläche
je_status <- function(schon, noch) {
  paste0("{{ status == 'Schon 2027' ? '", schon, "' : '", noch, "' }}")
}

tooltip_body <- paste0(
  '<span style="background:', je_status(farbe_schon, farbe_noch),
  ";color:", je_status(ressort$schrift_auf_highlight, ressort$schrift),
  ';font-weight:700;padding:1px 6px;border-radius:3px">{{ status }}</span><br>',
  '<span style="color:#666">Jahreswechsel</span> {{ wann }} Wiener Zeit<br>',
  '<span style="color:#666">Zeitzone</span> {{ utc }}',
  # Bei Ländern mit nur einer Zeitzone ist "teil" leer, die Zeile fällt weg
  '<span style="display:block;color:#666">{{ teil }}</span>'
)

basiskarte_einstellungen <- list(
  basemap = "custom_upload",
  basemapRegions = "regions",
  `map-key-attr` = "id"
)

stil <- c(basiskarte_einstellungen, list(
  # Equal Earth kennt Datawrapper nicht. Natural Earth ist die nächste Verwandte.
  basemapProjection = "geoNaturalEarth1",
  mapView = "crop",
  `map-align` = "center",
  `map-padding` = 0L,
  `map-type-set` = TRUE,
  `chart-type-set` = TRUE,
  zoomable = TRUE,
  colorscale = list(
    map = list(
      `Schon 2027` = farbe_schon,
      `Noch 2026` = farbe_noch
    ),
    categoryOrder = list("Schon 2027", "Noch 2026")
  ),
  legends = list(color = list(enabled = FALSE)),
  tooltip = dw_tooltip(title = "{{ land }}", body = tooltip_body, sticky = TRUE)
))

metadata <- list(
  axes = list(keys = "id", values = "status"),
  data = list(
    `column-format` = list(
      id = list(type = "text"),
      status = list(type = "text"),
      land = list(type = "text"),
      wann = list(type = "text"),
      utc = list(type = "text"),
      teil = list(type = "text")
    )
  )
)

chart_id <- dw_create_or_update(
  key = "silvester_karte",
  dw_dir = dw_dir,
  type = "d3-maps-choropleth",
  data = daten,

  title = titel,
  intro = intro,
  # Die Anmerkung schreibt zu Silvester jeder Lauf der Action neu
  notes = anmerkung,
  source = "IANA-Zeitzonendatenbank, timezone-boundary-builder, © OpenStreetMap-Mitwirkende",
  source_url = "https://github.com/evansiroky/timezone-boundary-builder/releases/tag/2026f",
  byline = "",
  download_data = FALSE,

  visualize = stil,
  metadata = metadata,
  theme = "der-standard-panorama",
  # Titel und Untertitel nur beim Anlegen. Danach setzt die Action den Titel
  # aus titel.csv, der Untertitel bleibt, wie er im Editor steht.
  # Aus dem Skript neu schicken: DW_TITEL=1, Titel und Untertitel: DW_TEXTE=1
  keep_edits = Sys.getenv("DW_TEXTE") != "1",
  publish = FALSE,
  api_key = api_key,
  script = "grafiken/dw_silvester_karte.R"
)

if (!dw_dry_run()) {
  # Die Basiskarte ist ein eigenes Asset am Chart, das Paket lädt sie nicht
  httr2::request(sprintf("https://api.datawrapper.de/v3/charts/%s/assets/%s.map.json", chart_id, chart_id)) |>
    httr2::req_method("PUT") |>
    httr2::req_auth_bearer_token(api_key) |>
    httr2::req_headers(`Content-Type` = "application/json") |>
    httr2::req_body_file(basiskarte) |>
    httr2::req_perform()

  # Nach dem Hochladen noch einmal auf die eigene Basiskarte zeigen
  dw_edit_chart(chart_id, list(metadata = list(visualize = basiskarte_einstellungen)), api_key)

  # Sprache gilt nicht über metadata, sondern als eigenes Feld am Chart
  dw_edit_chart(chart_id, list(language = "de-DE"), api_key)
}
