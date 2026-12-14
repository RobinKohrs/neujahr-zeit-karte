# Silvester-Karte 2026/27

Weltkarte der Zeitzonen, die zu Silvester live zeigt, wo das Jahr 2027 schon begonnen hat. Eine GitHub Action rechnet am 31. Dezember und 1. Jänner jede Minute den Stand und zieht die Datawrapper-Karte nach.

- Karte: [LFsIF](https://app.datawrapper.de/chart/LFsIF/), Ordner 467997
- Woher jede Angabe stammt: [QUELLEN.md](QUELLEN.md)
- Was jedes Skript tut: [SKRIPTE.md](SKRIPTE.md)

## Was die Karte zeigt

Das neue Jahr beginnt zu 37 Zeitpunkten, von Kiribati (Silvester, 11 Uhr Wiener Zeit) bis Amerikanisch-Samoa (Neujahr, 12 Uhr). Jede Fläche der Karte ist ein Land oder, bei Ländern mit mehreren Zeitzonen, ein Teil davon: 295 Flächen, Russland allein hat elf. Zwei Farben:

- **Schon 2027**, in Veilchen (`#655384` aus der Palette)
- **Noch 2026**, fast weiß

Zwölf Überschriften begleiten die Nacht, von „Als Erstes ist Kiribati um 11 Uhr Wiener Zeit dran“ bis „Nach 25 Stunden ist überall 2027“. Die Anmerkung unter der Karte nennt, wo zuletzt Mitternacht war und wo als Nächstes. Der Tooltip nennt das Land, seit wann dort 2027 ist oder bis wann noch 2026 („Schon 2027 seit Silvester, 15 Uhr Wiener Zeit“), den Abstand zu UTC und bei Ländern mit mehreren Zeitzonen, wie viele es sind.

## Überschriften

Die Überschriften stehen in `titel.csv`, eine Zeile je Überschrift:

- `ab`: Wiener Zeit, ab der sie gilt. Vor der ersten Zeit gilt die erste Zeile.
- `titel`: der Text.
- `pille`: der Teil des Texts, der hinterlegt wird, genau wie er im Text steht.
- `status`: welche Kartenfarbe die Pille bekommt, „Schon 2027“ (Veilchen) oder „Noch 2026“ (fast weiß).

Die Action setzt die Überschrift. Was im Editor am Titel geändert wird, überschreibt der nächste Wechsel; Änderungen also in `titel.csv`, dann committen und pushen. Ein laufender Workflow nimmt sie erst beim nächsten Start mit.

## Wie es läuft

1. `analysis/01_zeitzonen_holen.R` und `analysis/02_basiskarte.R` laufen einmal lokal. Sie rechnen, wann in jeder Zone Mitternacht ist, und bauen die Basiskarte. Ergebnis: `output/gruppen.csv`, `output/flaechen.csv` und `output/basiskarte.topojson`, alle eingecheckt.
2. `grafiken/dw_silvester_karte.R` legt die Karte einmal an, lokal. Es schreibt auch `output/farben.csv`, die Kartenfarben aus der Palette für die Pille in der Überschrift, weil die Action die Palette nicht kennt.
3. Zu Silvester ruft `.github/workflows/silvester.yaml` jede Minute `aktualisieren.R` auf: `analysis/03_status.R` rechnet den Stand und sucht die Überschrift aus, `grafiken/dw_aktualisieren.sh` lädt beides mit der Anmerkung hoch. Hochgeladen und veröffentlicht wird nur, wenn sich Stand oder Überschrift geändert haben, also 37-mal in 25 Stunden: Jede Überschrift wechselt zur selben Minute wie die Karte.

## Zu Silvester

- **Vorher einmal von Hand veröffentlichen.** Der Workflow veröffentlicht nur Karten neu, die schon einmal veröffentlicht wurden.
- **Am 31. Dezember morgens von Hand starten**, irgendwann zwischen 30. Dezember, 21.30 Uhr, und 31. Dezember, 10.30 Uhr (Wiener Zeit):

  ```bash
  gh workflow run silvester.yaml --repo RobinKohrs/neujahr-zeit-karte
  ```

  Ein geplanter Start um 4.17 Uhr steht als Sicherheitsnetz drin. GitHub startet geplante Läufe aber oft Stunden zu spät, darum nicht darauf verlassen.
- Der Workflow läuft dann bis 1. Jänner, 12.05 Uhr. Ein Job darf bei GitHub höchstens sechs Stunden laufen, darum sind es sieben Jobs nacheinander. Beim Wechsel von einem Job zum nächsten kann der Stand ein, zwei Minuten hängen.
- Live verfolgen: [Actions](https://github.com/RobinKohrs/neujahr-zeit-karte/actions).

## Testen

Probelauf vor Silvester: Die Action tut so, als wäre heute der 31. Dezember. Die Uhr läuft normal, nur das Datum springt. Wer um 10.30 Uhr startet, sieht um 11 Uhr Kiribati ins Jahr 2027 wechseln. Der Probelauf endet am nächsten Tag um 12.05 Uhr, abbrechen geht jederzeit.

```bash
gh workflow run silvester.yaml --repo RobinKohrs/neujahr-zeit-karte -f probe=true
```

```bash
gh run cancel --repo RobinKohrs/neujahr-zeit-karte $(gh run list --repo RobinKohrs/neujahr-zeit-karte --workflow silvester.yaml --limit 1 --json databaseId -q '.[0].databaseId')
```

Danach steht im Chart der Stand des Probelaufs. Vor dem Veröffentlichen den echten Stand zurückholen:

```bash
DW_KEY=$(cat ~/.ssh/datawrapper_dst) CHART_ID=LFsIF Rscript aktualisieren.R
```

Lokal geht es ohne GitHub, mit einer festen Uhrzeit (UTC) oder um Tage vorgestellt:

```bash
SILVESTER_JETZT="2026-12-31 18:20" Rscript analysis/03_status.R
```

```bash
SILVESTER_TAGE_VOR=17 Rscript analysis/03_status.R
```

## Einrichtung

- GitHub, Secret `DW_KEY`: API-Key für Datawrapper.
- Lokal: R mit `sf`, `dplyr`, `readr`, `countrycode`, `rnaturalearth`; `mapshaper` (`npm install -g mapshaper`); das Paket `dw` und die Farbpalette für `grafiken/dw_silvester_karte.R`.
- In der Action reicht Base R, `curl` und `jq`.
