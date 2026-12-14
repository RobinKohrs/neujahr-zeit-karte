# R-Skripte

**2026-12-silvester-karte** · was jedes Skript tut, was es liest und schreibt  
Stand 14. 12. 2026 · Gegenstück: [Quellen](QUELLEN.md)

> ✅ **gelaufen** mit Datum des letzten Laufs &nbsp;·&nbsp; 🔁 **läuft mit** `aktualisieren.R` in der GitHub Action &nbsp;·&nbsp; ⏳ **nicht gelaufen**

```text
├─ analysis/01_zeitzonen_holen.R   Grenzen, zone.tab, Orte  → output/zonen.csv, output/gruppen.csv,
│                                                              output/flaechen.csv,
│                                                              data_raw/zonen_flaechen.geojson
├─ analysis/02_basiskarte.R        data_raw/zonen_flaechen  → output/basiskarte.topojson
├─ grafiken/dw_silvester_karte.R   output/                  → Datawrapper LFsIF (einmal)
└─ aktualisieren.R                 zu Silvester jede Minute
   ├─ analysis/03_status.R         output/flaechen.csv,     → output/live/daten.tsv, anmerkung.txt
   │                               output/gruppen.csv
   └─ grafiken/dw_aktualisieren.sh output/live/             → Datawrapper LFsIF
```

| | Skript | Was es tut | |
|:--|:--|:--|:-:|
| [S1](#s1) | `analysis/01_zeitzonen_holen.R` | Mitternacht je Zeitzone, Gruppen, Länderliste | ✅ |
| [S2](#s2) | `analysis/02_basiskarte.R` | Basiskarte für Datawrapper | ✅ |
| [S3](#s3) | `analysis/03_status.R` | Live-Stand und Anmerkung | 🔁 |
| [S4](#s4) | `grafiken/dw_silvester_karte.R` | Legt die Karte an | ✅ |
| [S5](#s5) | `grafiken/dw_aktualisieren.sh` | Lädt den Live-Stand hoch | 🔁 |
| [S6](#s6) | `aktualisieren.R` | Ein Durchlauf der Action | 🔁 |
| [S7](#s7) | `grafiken/dw_status.R` | Was an der Karte offen ist | ✅ |

Zahlen stammen aus dem letzten Lauf (14. 12. 2026). Woher Angaben aus Quellen kommen: [Quellen](QUELLEN.md).

---

<a id="s1"></a>
<details>
<summary><b>S1 · <code>analysis/01_zeitzonen_holen.R</code></b> &nbsp;·&nbsp; ✅ gelaufen 14. 12. 2026</summary>
<br>

> Wann beginnt 2027 in jeder Zeitzone, und welche Zonen feiern im selben Moment?

| | |
|:--|:--|
| **Starten** | `LC_ALL=en_US.UTF-8 Rscript analysis/01_zeitzonen_holen.R` |
| **Liest** | `data_raw/timezones.geojson.zip` ([Q1](QUELLEN.md#q1), lädt beim ersten Lauf), `quellen/2026-12-14_iana_zone.tab` ([Q2](QUELLEN.md#q2)), `data_raw/ne_10m_populated_places.gpkg` ([Q3](QUELLEN.md#q3), lädt beim ersten Lauf) |
| **Schreibt** | `output/zonen.csv` (407 Zonen), `output/gruppen.csv` (37 Gruppen), `output/flaechen.csv` (295 Flächen), `data_raw/zonen_flaechen.geojson` (200 MB, nicht eingecheckt) |
| **Rechnet** | 419 Zonen; raus fallen 10 Zonen der Antarktis, `Etc/UTC` (ebenfalls Antarktis) und `Asia/Urumqi`, bleiben 407. Für jede der Zeitpunkt, an dem dort der 1. Jänner 2027 beginnt ([`:62`](analysis/01_zeitzonen_holen.R#L62)). Zonen mit demselben Zeitpunkt sind eine Gruppe. Je Gruppe die Länder, geordnet nach den Einwohnern ihrer Orte in dieser Gruppe; in der Anmerkung die ersten fünf ([`:144`](analysis/01_zeitzonen_holen.R#L144)). Jedes Land je Gruppe ist eine Fläche der Karte: 295, davon 70 in 21 Ländern mit mehreren Zeitzonen, etwa Russland mit 11 ([`:184`](analysis/01_zeitzonen_holen.R#L184)). |
| **Verknüpft** | Zonen × zone.tab über `tzid`, erwartet 1:1: 418 beide · 1 nur links (`Etc/UTC`) · 0 nur rechts ([`:78`](analysis/01_zeitzonen_holen.R#L78)). Orte × Zonen mit `st_within`: 7.342 Orte, 7.344 Zeilen heraus (Suchumi und Guajará-Mirim liegen in umstrittenen Streifen zweier Zonen), 24 ohne Zone, meist Forschungsstationen in der Antarktis ([`:93`](analysis/01_zeitzonen_holen.R#L93)). Zonen × Einwohner je Zone über `tzid`, erwartet 1:1: 357 beide · 50 nur links (Zonen ohne Ort im Datensatz, Einwohner 0) · 0 nur rechts ([`:102`](analysis/01_zeitzonen_holen.R#L102)). Flächen × Gruppen über `gruppe`, erwartet n:1: 295 beide · 0 nur links · 0 nur rechts ([`:187`](analysis/01_zeitzonen_holen.R#L187)). |
| **Annahmen** | ⚠️ Antarktis weggelassen. ⚠️ Xinjiang in Pekinger Zeit ([Q4](QUELLEN.md#q4)). ⚠️ Reihenfolge in der Anmerkung nach Einwohnern der Städte ([Q3](QUELLEN.md#q3)). ⚠️ Mitternacht in Wien heißt „Silvester, 24 Uhr“. |
| **Quellen** | [Q1](QUELLEN.md#q1) Grenzen · [Q2](QUELLEN.md#q2) Zeitzonendatenbank · [Q3](QUELLEN.md#q3) Orte · [Q4](QUELLEN.md#q4) Xinjiang |
| **Zuletzt gelaufen** | 14. 12. 2026 |

</details>

<a id="s2"></a>
<details>
<summary><b>S2 · <code>analysis/02_basiskarte.R</code></b> &nbsp;·&nbsp; ✅ gelaufen 14. 12. 2026</summary>
<br>

> Macht aus den 407 Zonen 295 Flächen, eine je Land und Gruppe, klein genug für Datawrapper.

| | |
|:--|:--|
| **Starten** | `Rscript analysis/02_basiskarte.R` (braucht `mapshaper`) |
| **Liest** | `data_raw/zonen_flaechen.geojson` aus S1 |
| **Schreibt** | `output/basiskarte.topojson` (295 Flächen, 1,33 MB) |
| **Rechnet** | Abschneiden südlich von 60 Grad, vereinfachen auf 1 Prozent der Punkte in Equal Earth, verschmelzen nach Land und Gruppe. |
| **Annahmen** | ⚠️ 1 Prozent der Punkte reicht für eine Weltkarte bis 1.200 Pixel Breite. |
| **Quellen** | [Q5](QUELLEN.md#q5) Basiskarte |
| **Zuletzt gelaufen** | 14. 12. 2026 |

</details>

<a id="s3"></a>
<details>
<summary><b>S3 · <code>analysis/03_status.R</code></b> &nbsp;·&nbsp; 🔁 läuft mit aktualisieren.R</summary>
<br>

> Wo ist gerade Mitternacht, wo schon 2027, wo noch 2026?

| | |
|:--|:--|
| **Starten** | `Rscript analysis/03_status.R`, zum Testen mit `SILVESTER_JETZT="2026-12-31 18:20"` (feste Uhrzeit in UTC) oder `SILVESTER_TAGE_VOR=17` (Uhr läuft, um 17 Tage vorgestellt; so testet auch die Action mit `-f probe=true`) |
| **Liest** | `output/flaechen.csv` und `output/gruppen.csv` aus S1 |
| **Schreibt** | `output/live/daten.tsv` (295 Zeilen), `output/live/anmerkung.txt` |
| **Rechnet** | Minuten seit Mitternacht je Fläche ([`:30`](analysis/03_status.R#L30)): ab 0 „Schon 2027“, in den ersten 60 Minuten „Gerade Mitternacht“, davor „Noch 2026“. Die Anmerkung nennt die letzte und die nächste Gruppe. Beide Dateien hängen nur vom Stand ab, nicht von der Minute. |
| **Annahmen** | ⚠️ „Gerade Mitternacht“ heißt: in der letzten Stunde. Weil zwischen zwei Gruppen höchstens eine Stunde liegt, ist immer mindestens eine Fläche so markiert, von 11 Uhr Silvester bis 13 Uhr Neujahr. |
| **Zuletzt gelaufen** | 14. 12. 2026 (echte Uhrzeit, überall noch 2026) |

</details>

<a id="s4"></a>
<details>
<summary><b>S4 · <code>grafiken/dw_silvester_karte.R</code></b> &nbsp;·&nbsp; ✅ gelaufen 14. 12. 2026</summary>
<br>

> Legt die Datawrapper-Karte [LFsIF](https://app.datawrapper.de/chart/LFsIF/) an: Farben, Legende, Tooltip, Basiskarte.

| | |
|:--|:--|
| **Starten** | `LC_ALL=en_US.UTF-8 Rscript grafiken/dw_silvester_karte.R`, Probelauf mit `DW_DRY_RUN=1` |
| **Liest** | `output/live/daten.tsv` und `output/live/anmerkung.txt` aus S3, `output/basiskarte.topojson` aus S2 |
| **Schreibt** | Datawrapper LFsIF im Ordner 467997, nicht veröffentlicht |
| **Rechnet** | nichts; Farben aus der Palette (Panorama), Legende von Hand im Untertitel, weil die eingebaute nur Farben zeigt, die gerade vorkommen. |
| **Annahmen** | ⚠️ Farben: Noch 2026 `#f3f6f8`, Schon 2027 `#92a7bf`, Gerade Mitternacht `#2e445c` (Schiefer in Stufen, Vorschlag aus der Palette). |
| **Zuletzt gelaufen** | 14. 12. 2026 |

</details>

<a id="s5"></a>
<details>
<summary><b>S5 · <code>grafiken/dw_aktualisieren.sh</code></b> &nbsp;·&nbsp; 🔁 läuft mit aktualisieren.R</summary>
<br>

> Vergleicht den Stand mit dem Chart. Nur bei einem Unterschied lädt es Daten und Anmerkung hoch und veröffentlicht neu, falls die Karte schon einmal veröffentlicht war.

| | |
|:--|:--|
| **Starten** | `DW_KEY=… grafiken/dw_aktualisieren.sh LFsIF output/live/daten.tsv output/live/anmerkung.txt`, Probelauf mit `DW_DRY_RUN=1` |
| **Liest** | `output/live/` aus S3 |
| **Schreibt** | Datawrapper LFsIF: Daten, Anmerkung, neue Veröffentlichung |
| **Zuletzt gelaufen** | 14. 12. 2026 (Test mit 18.20 Uhr UTC, danach zurück auf den echten Stand) |

</details>

<a id="s6"></a>
<details>
<summary><b>S6 · <code>aktualisieren.R</code></b> &nbsp;·&nbsp; 🔁 in der GitHub Action</summary>
<br>

> Ein Durchlauf: S3, dann S5. Die Action `.github/workflows/silvester.yaml` ruft ihn zu Silvester jede Minute auf.

| | |
|:--|:--|
| **Starten** | `DW_KEY=… CHART_ID=LFsIF Rscript aktualisieren.R` |
| **Zuletzt gelaufen** | ⏳ noch nicht in der Action |

</details>

<a id="s7"></a>
<details>
<summary><b>S7 · <code>grafiken/dw_status.R</code></b> &nbsp;·&nbsp; ✅ gelaufen 14. 12. 2026</summary>
<br>

> Zeigt, was an den Grafiken im Ordner 467997 offen ist.

| | |
|:--|:--|
| **Starten** | `Rscript grafiken/dw_status.R` |
| **Zuletzt gelaufen** | 14. 12. 2026: LFsIF nicht veröffentlicht |

</details>
