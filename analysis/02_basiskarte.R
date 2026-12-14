# Basiskarte für Datawrapper: je Land und Gruppe eine Fläche, vereinfacht auf
# TopoJSON unter 2 MB (Grenze für eigene Basiskarten in Datawrapper).
# Liest data_raw/zonen_flaechen.geojson (aus analysis/01_zeitzonen_holen.R,
# nicht eingecheckt), schreibt output/basiskarte.topojson.
# Braucht mapshaper: npm install -g mapshaper
#
# Starten mit: Rscript analysis/02_basiskarte.R

# Aufbereiten ----

system2("mapshaper-xl", c(
  "data_raw/zonen_flaechen.geojson",
  # Unter diesem Namen sucht Datawrapper die Flächen
  "name=regions",
  # Südlich von 60 Grad liegen nur noch Ansprüche auf die Antarktis
  "-clip", "bbox=-180,-60,180,90",
  # In einer flächentreuen Projektion vereinfachen, sonst verlieren die
  # Küsten im Norden mehr Punkte als am Äquator
  "-proj", "+proj=eqearth",
  "-simplify", "1%", "keep-shapes",
  "-dissolve", "id",
  "-proj", "wgs84",
  "-o", "output/basiskarte.topojson",
  "format=topojson", "id-field=id", "no-quantization", "force"
))
