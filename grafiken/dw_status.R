# Zeigt, was an den Grafiken im Ordner noch offen ist:
# kein Titel, nicht veröffentlicht, kein Skript.
devtools::load_all("/Users/rk/projects/personal/r/dw")

api_key <- dw_key_dst()
dw_dir <- 467997

dw_status(dw_dir, api_key)
