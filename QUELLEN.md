# Quellen

**2026-12-silvester-karte** · woher jede Angabe im Code stammt, zum Nachprüfen  
Stand 14. 12. 2026 · Gegenstück: [R-Skripte](SKRIPTE.md)

> ✅ **belegt** steht so in der Quelle &nbsp;·&nbsp; 🔶 **abgeleitet** aus der Quelle geschlossen &nbsp;·&nbsp; ⚠️ **Annahme** eigene Entscheidung &nbsp;·&nbsp; ⏳ **ungeprüft** noch ohne Beleg

| | Angabe | Quelle | |
|:--|:--|:--|:-:|
| [Q1](#q1) | Grenzen der Zeitzonen, eine Fläche je Zone | timezone-boundary-builder 2026f | ✅ |
| [Q2](#q2) | Land je Zone, Uhrzeit-Regeln samt Sommerzeit | IANA-Zeitzonendatenbank 2026f | ✅ |
| [Q3](#q3) | Einwohner der Städte, für die Reihenfolge in der Anmerkung | Natural Earth 5.1.2 | ⚠️ |
| [Q4](#q4) | Xinjiang: Pekinger Zeit statt Xinjiang-Zeit | timezone-boundary-builder 2026f | ⚠️ |
| [Q5](#q5) | Eigene Basiskarte unter 2 MB, TopoJSON, WGS 84 | Datawrapper-Support | ✅ |
| [Q6](#q6) | Ein Job läuft höchstens sechs Stunden | GitHub-Dokumentation | ✅ |

Schnappschüsse liegen in [`quellen/`](quellen/). Der Dateiname beginnt mit dem Abrufdatum, so bleibt nachvollziehbar, was damals dort stand.

---

<a id="q1"></a>
<details>
<summary><b>Q1 · Grenzen der Zeitzonen</b> &nbsp;·&nbsp; ✅ belegt</summary>
<br>

> „Each boundary is associated with a single timezone identifier as defined from the timezone database (for example: `America/Los_Angeles` or `Asia/Shanghai`). Each shape or GeoJSON object has a single attribute or property respectively called `tzid`.“

| | |
|:--|:--|
| **Fundstelle** | [timezone-boundary-builder, Release 2026f](https://github.com/evansiroky/timezone-boundary-builder/releases/tag/2026f), Datei `timezones.geojson.zip` |
| **Schnappschuss** | [`quellen/2026-12-14_timezone-boundary-builder_readme.md`](quellen/2026-12-14_timezone-boundary-builder_readme.md), Zeile 16; Lizenz Zeile 265; Release-Angaben in [`quellen/2026-12-14_timezone-boundary-builder_release-2026f.json`](quellen/2026-12-14_timezone-boundary-builder_release-2026f.json) |
| **Abgerufen** | 14. 12. 2026 |
| **Im Code** | [`analysis/01_zeitzonen_holen.R:25`](analysis/01_zeitzonen_holen.R#L25) |
| **Was wir daraus machen** | Die Variante ohne Meere, eine Fläche je Zeitzone (419 Zonen). Die Daten stehen unter der ODbL und stammen fast ganz aus OpenStreetMap, darum „© OpenStreetMap-Mitwirkende“ in der Quellenzeile der Karte. |
| **Achtung** | Die Flächen reichen bis an die Hoheitsgewässer, kleine Inseln wirken dadurch etwas größer. |

</details>

<a id="q2"></a>
<details>
<summary><b>Q2 · Land je Zone und Uhrzeit-Regeln</b> &nbsp;·&nbsp; ✅ belegt</summary>
<br>

> „The first data column contains exactly one country code.“

| | |
|:--|:--|
| **Fundstelle** | [IANA Time Zone Database](https://www.iana.org/time-zones), Version 2026f, Datei `zone.tab` (auf macOS unter `/usr/share/zoneinfo`) |
| **Schnappschuss** | [`quellen/2026-12-14_iana_zone.tab`](quellen/2026-12-14_iana_zone.tab), Zeile 12 |
| **Abgerufen** | 14. 12. 2026 |
| **Im Code** | [`analysis/01_zeitzonen_holen.R:18`](analysis/01_zeitzonen_holen.R#L18) (Datenbank des Systems), [`:38`](analysis/01_zeitzonen_holen.R#L38) (zone.tab), [`:62`](analysis/01_zeitzonen_holen.R#L62) (Mitternacht je Zone) |
| **Was wir daraus machen** | Für jede Zone der Zeitpunkt, an dem dort der 1. Jänner 2027 beginnt, aus den Regeln der Datenbank samt Sommerzeit. Das Land je Zone aus `zone.tab`, deutsch benannt mit dem Paket countrycode, einige Langnamen gekürzt ([`:109`](analysis/01_zeitzonen_holen.R#L109)). |
| **Achtung** | R bringt eine eigene, ältere Datenbank mit (2024b). Das Skript nimmt die des Systems, auf diesem Mac 2026f, passend zu den Grenzen. Auf einem anderen Rechner vorher `/usr/share/zoneinfo/+VERSION` prüfen. |

</details>

<a id="q3"></a>
<details>
<summary><b>Q3 · Einwohner der Städte</b> &nbsp;·&nbsp; ⚠️ Annahme</summary>
<br>

> „We provide a range of population values that account for the total ‚metropolitan‘ population rather than it’s administrative boundary population.“

| | |
|:--|:--|
| **Fundstelle** | [Natural Earth, 1:10m Populated Places](https://www.naturalearthdata.com/downloads/10m-cultural-vectors/10m-populated-places/), Version 5.1.2 |
| **Schnappschuss** | [`quellen/2026-12-14_naturalearth_populated-places.txt`](quellen/2026-12-14_naturalearth_populated-places.txt), Zeile 21 |
| **Abgerufen** | 14. 12. 2026 |
| **Im Code** | [`analysis/01_zeitzonen_holen.R:51`](analysis/01_zeitzonen_holen.R#L51), [`:95`](analysis/01_zeitzonen_holen.R#L95) |
| **Was wir daraus machen** | ⚠️ Nur für die Reihenfolge der Länder in der Anmerkung unter der Karte: Je Land und Gruppe zählt die Summe von `POP_MAX` aller Orte darin. So steht unter UTC+12 Fidschi vor dem Osten Russlands, obwohl Russland insgesamt mehr Einwohner hat. Keine Zahl davon erscheint in der Karte. |

</details>

<a id="q4"></a>
<details>
<summary><b>Q4 · Xinjiang</b> &nbsp;·&nbsp; ⚠️ Annahme</summary>
<br>

> „Xinjiang time might be used by some locals in Xinjiang.“

| | |
|:--|:--|
| **Fundstelle** | [`expectedZoneOverlaps.json`](https://github.com/evansiroky/timezone-boundary-builder/blob/2026f/expectedZoneOverlaps.json) im timezone-boundary-builder, Eintrag `Asia/Shanghai-Asia/Urumqi` |
| **Schnappschuss** | [`quellen/2026-12-14_timezone-boundary-builder_expectedZoneOverlaps.json`](quellen/2026-12-14_timezone-boundary-builder_expectedZoneOverlaps.json) |
| **Abgerufen** | 14. 12. 2026 |
| **Im Code** | [`analysis/01_zeitzonen_holen.R:88`](analysis/01_zeitzonen_holen.R#L88), Methodik in [`analysis/03_status.R:59`](analysis/03_status.R#L59) |
| **Was wir daraus machen** | ⚠️ Die Zone `Asia/Urumqi` (UTC+6) liegt deckungsgleich unter `Asia/Shanghai` (UTC+8). Die Karte zeigt die offizielle Pekinger Zeit und lässt `Asia/Urumqi` weg. Die Methodik unter der Karte nennt die Xinjiang-Zeit. Die übrigen Überlappungen der Liste sind umstrittene Grenzstreifen, meist zwischen Zonen mit derselben Uhrzeit; auf der Weltkarte sind sie nicht zu sehen. |

</details>

<a id="q5"></a>
<details>
<summary><b>Q5 · Eigene Basiskarte in Datawrapper</b> &nbsp;·&nbsp; ✅ belegt</summary>
<br>

> Datei unter 2 MB, Root-Property `"type": "Topology"`, Koordinatensystem WGS 84; Upload per PUT nach `/charts/{id}/assets/{id}.map.json`.

| | |
|:--|:--|
| **Fundstelle** | Antwort des Datawrapper-Supports vom 19. und 20. 8. 2026, zusammengefasst im Wiki unter `topics/_wiki/methoden/dw-paket.md` |
| **Abgerufen** | 14. 12. 2026 (Wiki) |
| **Im Code** | [`analysis/02_basiskarte.R`](analysis/02_basiskarte.R), Upload in [`grafiken/dw_silvester_karte.R:158`](grafiken/dw_silvester_karte.R#L158) |
| **Was wir daraus machen** | 295 Flächen, je Land und Gruppe eine, auf 1 Prozent der Punkte vereinfacht, 1,33 MB. Südlich von 60 Grad abgeschnitten, dort liegen nur Ansprüche auf die Antarktis. |

</details>

<a id="q6"></a>
<details>
<summary><b>Q6 · Laufzeit eines Jobs in GitHub Actions</b> &nbsp;·&nbsp; ✅ belegt</summary>
<br>

> „Each job in a workflow can run for up to 6 hours of execution time. If a job reaches this limit, the job is terminated and fails.“

| | |
|:--|:--|
| **Fundstelle** | [GitHub Docs, Actions limits](https://docs.github.com/en/actions/reference/limits) |
| **Schnappschuss** | [`quellen/2026-12-14_github_actions-limits.txt`](quellen/2026-12-14_github_actions-limits.txt), Zeile 363 |
| **Abgerufen** | 14. 12. 2026 |
| **Im Code** | [`.github/workflows/silvester.yaml`](.github/workflows/silvester.yaml), `timeout-minutes` und Matrix `teil` |
| **Was wir daraus machen** | Sieben Jobs nacheinander (`max-parallel: 1`), jeder läuft 340 Minuten. Das reicht für 40 Stunden. |
| **Achtung** | Dass GitHub geplante Läufe stundenlang verspätet startet, steht nicht in dieser Quelle, sondern ist eine Beobachtung aus dem Projekt climateTracker (Dezember 2026). Darum der Start von Hand. |

</details>
