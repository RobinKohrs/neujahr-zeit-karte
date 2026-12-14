# Wann beginnt 2027 in jeder Zeitzone?
# Holt die Grenzen der Zeitzonen, rechnet je Zone den Zeitpunkt von
# Mitternacht und fasst Zonen mit demselben Zeitpunkt zu Gruppen zusammen.
# Auf der Karte ist jedes Land je Gruppe eine eigene Fläche.
# Schreibt output/zonen.csv, output/gruppen.csv, output/flaechen.csv und
# data_raw/zonen_flaechen.geojson (Vorstufe für analysis/02_basiskarte.R).
#
# Starten mit: LC_ALL=en_US.UTF-8 Rscript analysis/01_zeitzonen_holen.R

library(sf)
library(dplyr)
library(readr)
library(countrycode)
library(rnaturalearth)

# R bringt eine eigene, ältere Zeitzonen-Datenbank mit (2024b). Die Grenzen
# sind auf Stand 2026f, darum die Datenbank des Systems (QUELLEN.md Q2).
Sys.setenv(TZDIR = "/usr/share/zoneinfo")


# Holen ----

# timezone-boundary-builder 2026f, Variante ohne Meere, eine Fläche je
# Zeitzone (QUELLEN.md Q1). 52 MB, nicht eingecheckt: lädt beim ersten Lauf.
zip_grenzen <- "data_raw/timezones.geojson.zip"
if (!file.exists(zip_grenzen)) {
  download.file(
    "https://github.com/evansiroky/timezone-boundary-builder/releases/download/2026f/timezones.geojson.zip",
    zip_grenzen,
    mode = "wb"
  )
}
unzip(zip_grenzen, exdir = "data_raw")
zonen <- st_read("data_raw/combined.json", quiet = TRUE)

# IANA-Zeitzonendatenbank 2026f, ein Land je Zone (QUELLEN.md Q2).
# Nur Länder mit mehreren Zonen haben eine vierte Spalte: fill = TRUE.
zone_tab <- read.delim(
  "quellen/2026-12-14_iana_zone.tab",
  header = FALSE,
  comment.char = "#",
  quote = "",
  fill = TRUE,
  col.names = c("land_code", "koordinaten", "tzid", "kommentar"),
  na.strings = ""
)

# Natural Earth, bewohnte Orte 1:10 Mio. (QUELLEN.md Q3). Nur, um die Länder
# in der Anmerkung danach zu ordnen, wie viele Menschen in der Zone leben.
# Nicht eingecheckt: lädt beim ersten Lauf.
if (file.exists("data_raw/ne_10m_populated_places.gpkg")) {
  orte <- st_read("data_raw/ne_10m_populated_places.gpkg", quiet = TRUE)
} else {
  orte <- ne_download(scale = 10, type = "populated_places", category = "cultural", destdir = "data_raw", returnclass = "sf")
}


# Aufbereiten ----

# Mitternacht am 1. Jänner 2027 in der Ortszeit jeder Zone, als Zeitpunkt
# in UTC. Die Datenbank kennt die Sommerzeit: Sydney feiert in UTC+11.
mitternacht <- vapply(
  zonen$tzid,
  function(tz) as.numeric(as.POSIXct("2027-01-01 00:00:00", tz = tz)),
  numeric(1)
)
zonen$mitternacht_utc <- as.POSIXct(mitternacht, tz = "UTC")

# Zonen, in denen das Jahr im selben Moment beginnt, sind eine Gruppe
zonen$gruppe <- format(zonen$mitternacht_utc, "%Y-%m-%dT%H:%MZ", tz = "UTC")

orte <- select(orte, ort = NAME, einwohner = POP_MAX)


# Verknüpfen ----

# Links eine Zeile je Zeitzone, rechts eine Zeile je Zone aus zone.tab
zonen <- left_join(zonen, zone_tab, by = "tzid", relationship = "one-to-one")

# Die Antarktis fällt weg (Etc/UTC ist ebenfalls ein Stück davon): Ihre
# Zonen folgen den Forschungsstationen, und auf der Weltkarte wäre sie nur
# ein breites Band am unteren Rand. Macquarie gehört zu Australien und bleibt.
zonen <- filter(zonen, land_code != "AQ")

# Asia/Urumqi liegt deckungsgleich unter Asia/Shanghai: In Xinjiang gilt
# offiziell Pekinger Zeit, die Xinjiang-Zeit zwei Stunden später nutzen
# manche vor Ort (QUELLEN.md Q4). Die Karte zeigt die offizielle Zeit.
zonen <- filter(zonen, tzid != "Asia/Urumqi")

# Welcher Ort liegt in welcher Zone. Für Punkt in Fläche reicht flach in Grad,
# die Kugelgeometrie (s2) bräuchte für die 170 MB Grenzen Minuten.
sf_use_s2(FALSE)
orte <- st_join(orte, select(zonen, tzid), join = st_within)

einwohner_je_zone <- orte |>
  st_drop_geometry() |>
  filter(!is.na(tzid)) |>
  group_by(tzid) |>
  summarise(einwohner = sum(einwohner))

# Links eine Zeile je Zeitzone, rechts eine je Zone mit mindestens einem Ort
zonen <- left_join(zonen, einwohner_je_zone, by = "tzid", relationship = "one-to-one")
zonen$einwohner <- coalesce(zonen$einwohner, 0)


# Rechnen ----

# countrycode liefert teils amtliche Langnamen ("Korea, Republik von")
kurznamen <- c(
  BQ = "Karibische Niederlande", CC = "Kokosinseln", CD = "DR Kongo",
  CV = "Kap Verde", CZ = "Tschechien", FK = "Falklandinseln", FO = "Färöer",
  KP = "Nordkorea", KR = "Südkorea", LA = "Laos", MD = "Moldau",
  MF = "Saint-Martin", NF = "Norfolkinsel", PF = "Französisch-Polynesien",
  GS = "Südgeorgien", RU = "Russland", SA = "Saudi-Arabien", SB = "Salomonen",
  SH = "St. Helena", SX = "Sint Maarten", SY = "Syrien", TL = "Osttimor",
  UM = "US-Außengebiete", US = "USA", VI = "Amerikanische Jungferninseln"
)
zonen$land <- countrycode(zonen$land_code, "iso2c", "country.name.de")
zonen$land <- if_else(zonen$land_code %in% names(kurznamen), kurznamen[zonen$land_code], zonen$land)

tabelle <- st_drop_geometry(zonen)

# Eine Zeile je Gruppe und Land. Etc/UTC gehört zu keinem Land.
laender <- tabelle |>
  filter(!is.na(land)) |>
  group_by(gruppe, land_code, land) |>
  summarise(einwohner = sum(einwohner), .groups = "drop")

# Länder mit Zonen in mehreren Gruppen heißen in der Anmerkung "teilweise"
laender <- laender |>
  group_by(land_code) |>
  mutate(gruppen_des_landes = n()) |>
  ungroup()
laender$name <- if_else(laender$gruppen_des_landes > 1, paste0(laender$land, " (teilweise)"), laender$land)

# In der Anmerkung die fünf Länder, deren Orte in dieser Gruppe die meisten
# Einwohner haben. Der Rest als Zahl.
laender <- arrange(laender, gruppe, desc(einwohner), land)

gruppen <- laender |>
  group_by(gruppe) |>
  summarise(
    anzahl_laender = n(),
    genannt = paste(head(name, 5), collapse = ", ")
  )

# "A, B und C" bei bis zu fünf Ländern, sonst "A, B, C, D, E und 12 weitere Länder"
gruppen$laender <- case_when(
  gruppen$anzahl_laender <= 5 ~ sub(", ([^,]*)$", " und \\1", gruppen$genannt),
  gruppen$anzahl_laender == 6 ~ paste0(gruppen$genannt, " und ein weiteres Land"),
  .default = paste0(gruppen$genannt, " und ", gruppen$anzahl_laender - 5, " weitere Länder")
)

gruppen$mitternacht_utc <- as.POSIXct(gruppen$gruppe, format = "%Y-%m-%dT%H:%MZ", tz = "UTC")

# Abstand zu UTC, wie ihn die Zone zu Neujahr hat
abstand_minuten <- as.numeric(difftime(as.POSIXct("2027-01-01", tz = "UTC"), gruppen$mitternacht_utc, units = "mins"))
gruppen$utc <- sprintf(
  "UTC%s%d%s",
  if_else(abstand_minuten < 0, "−", "+"),
  abs(abstand_minuten) %/% 60,
  if_else(abs(abstand_minuten) %% 60 == 0, "", sprintf(":%02d", abs(abstand_minuten) %% 60))
)

# Uhrzeit in Wien, wie sie im Text steht: "11 Uhr", "19.30 Uhr"
stunde_wien <- as.integer(format(gruppen$mitternacht_utc, "%H", tz = "Europe/Vienna"))
minute_wien <- format(gruppen$mitternacht_utc, "%M", tz = "Europe/Vienna")
tag_wien <- format(gruppen$mitternacht_utc, "%d", tz = "Europe/Vienna")

# Mitternacht in Wien heißt "31. Dezember, 24 Uhr", nicht "1. Jänner, 0 Uhr"
mitternacht_wien <- stunde_wien == 0 & minute_wien == "00"
stunde_wien[mitternacht_wien] <- 24
tag_wien[mitternacht_wien] <- "31"

gruppen$uhrzeit_wien <- if_else(minute_wien == "00", paste(stunde_wien, "Uhr"), paste0(stunde_wien, ".", minute_wien, " Uhr"))
gruppen$tag_wien <- if_else(tag_wien == "31", "31. Dezember", "1. Jänner")

gruppen <- gruppen |>
  arrange(mitternacht_utc) |>
  select(id = gruppe, mitternacht_utc, utc, tag_wien, uhrzeit_wien, anzahl_laender, laender)

# Flächen der Karte: jedes Land je Gruppe. Russland zerfällt so in elf
# Flächen, Österreich bleibt eine.
flaechen <- mutate(laender, id = paste0(land_code, "_", gruppe))

# Links eine Zeile je Land und Gruppe, rechts eine je Gruppe
flaechen <- left_join(flaechen, gruppen, by = c("gruppe" = "id"), relationship = "many-to-one")

flaechen$wann <- paste0(flaechen$tag_wien, ", ", flaechen$uhrzeit_wien)
flaechen$teil <- if_else(
  flaechen$gruppen_des_landes > 1,
  paste("Eine von", flaechen$gruppen_des_landes, "Zeitzonen des Landes"),
  ""
)

zonen$flaeche <- paste0(zonen$land_code, "_", zonen$gruppe)


# Ausgeben ----

write_csv(
  select(tabelle, tzid, land_code, land, gruppe, einwohner),
  "output/zonen.csv"
)

write_csv(
  mutate(gruppen, mitternacht_utc = format(mitternacht_utc, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")),
  "output/gruppen.csv"
)

write_csv(
  mutate(
    select(flaechen, id, mitternacht_utc, land, wann, utc, teil),
    mitternacht_utc = format(mitternacht_utc, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  ),
  "output/flaechen.csv"
)

# Volle Auflösung, 200 MB: nur Zwischenschritt, nicht eingecheckt
st_write(
  select(zonen, id = flaeche),
  "data_raw/zonen_flaechen.geojson",
  delete_dsn = TRUE,
  quiet = TRUE
)
