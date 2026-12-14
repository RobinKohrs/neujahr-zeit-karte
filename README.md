# Silvester-Karte 2026/27

Weltkarte der Zeitzonen, die zu Silvester live zeigt, wo das Jahr 2027 schon begonnen hat. Eine GitHub Action rechnet am 31. Dezember und 1. Jänner jede Minute den Stand und zieht die Datawrapper-Karte nach.

- Karte: [LFsIF](https://app.datawrapper.de/chart/LFsIF/), Ordner 467997
- Woher jede Angabe stammt: [QUELLEN.md](QUELLEN.md)
- Was jedes Skript tut: [SKRIPTE.md](SKRIPTE.md)

## Was die Karte zeigt

Das neue Jahr beginnt zu 37 Zeitpunkten, von Kiribati (Silvester, 11 Uhr Wiener Zeit) bis Amerikanisch-Samoa (Neujahr, 12 Uhr). Jede Fläche der Karte ist ein Land oder, bei Ländern mit mehreren Zeitzonen, ein Teil davon: 295 Flächen, Russland allein hat elf. Drei Farben:

- **Gerade Mitternacht**: Das Jahr hat hier in der letzten Stunde begonnen.
- **Schon 2027**
- **Noch 2026**

Die Anmerkung unter der Karte nennt, wo zuletzt Mitternacht war und wo als Nächstes. Der Tooltip nennt das Land, die Uhrzeit in Wien, den Abstand zu UTC und bei Ländern mit mehreren Zeitzonen, wie viele es sind.

## Wie es läuft

1. `analysis/01_zeitzonen_holen.R` und `analysis/02_basiskarte.R` laufen einmal lokal. Sie rechnen, wann in jeder Zone Mitternacht ist, und bauen die Basiskarte. Ergebnis: `output/gruppen.csv`, `output/flaechen.csv` und `output/basiskarte.topojson`, alle eingecheckt.
2. `grafiken/dw_silvester_karte.R` legt die Karte einmal an, lokal.
3. Zu Silvester ruft `.github/workflows/silvester.yaml` jede Minute `aktualisieren.R` auf: `analysis/03_status.R` rechnet den Stand, `grafiken/dw_aktualisieren.sh` lädt ihn hoch. Hochgeladen und veröffentlicht wird nur, wenn sich der Stand geändert hat, also 45-mal in 26 Stunden.

## Zu Silvester

- **Vorher einmal von Hand veröffentlichen.** Der Workflow veröffentlicht nur Karten neu, die schon einmal veröffentlicht wurden.
- **Am 31. Dezember morgens von Hand starten**, irgendwann zwischen 30. Dezember, 21.30 Uhr, und 31. Dezember, 10.30 Uhr (Wiener Zeit):

  ```bash
  gh workflow run silvester.yaml --repo RobinKohrs/neujahr-zeit-karte
  ```

  Ein geplanter Start um 4.17 Uhr steht als Sicherheitsnetz drin. GitHub startet geplante Läufe aber oft Stunden zu spät, darum nicht darauf verlassen.
- Der Workflow läuft dann bis 1. Jänner, 13.05 Uhr. Ein Job darf bei GitHub höchstens sechs Stunden laufen, darum sind es sieben Jobs nacheinander. Beim Wechsel von einem Job zum nächsten kann der Stand ein, zwei Minuten hängen.
- Live verfolgen: [Actions](https://github.com/RobinKohrs/neujahr-zeit-karte/actions).

## Testen

Einmal so tun, als wäre es eine andere Uhrzeit (in UTC):

```bash
gh workflow run silvester.yaml --repo RobinKohrs/neujahr-zeit-karte -f test_uhrzeit="2026-12-31 18:20"
```

Danach den echten Stand wiederherstellen: dasselbe mit der aktuellen Uhrzeit. Lokal geht es ohne GitHub:

```bash
SILVESTER_JETZT="2026-12-31 18:20" Rscript analysis/03_status.R
```

## Einrichtung

- GitHub, Secret `DW_KEY`: API-Key für Datawrapper.
- Lokal: R mit `sf`, `dplyr`, `readr`, `countrycode`, `rnaturalearth`; `mapshaper` (`npm install -g mapshaper`); das Paket `dw` und die Farbpalette für `grafiken/dw_silvester_karte.R`.
- In der Action reicht Base R, `curl` und `jq`.
