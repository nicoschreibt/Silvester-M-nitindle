# Silvester Mönitindle

Chinesisch-taiwanesisches Silvestermenü mit den Silvesterkochfreunden. Hier liegt der Stand der Abstimmung als Grundlage für die weitere Planung.

## Inhalt

| Datei | Inhalt |
|---|---|
| `README.md` | Diese Beschreibung |
| `rezepte.csv` | Alle Rezepte mit mindestens einer Stimme (31 von 39), sortiert nach Stimmen |

Stand der Abstimmung: 20.12.2026, 4 Personen (Bästulongo, Lisa, Nico, Olga).

## Spalten in `rezepte.csv`

- `id`: Kennung aus der Abstimmung (`f` Fleisch, `s` Fisch, `t` Tofu, `g` Gemüse)
- `kategorie`: Fleisch, Fisch, Tofu oder Gemüse
- `rezept`: Name des Rezepts
- `stimmen`: Anzahl der Personen, die das Rezept gewählt haben
- `abstimmende`: Namen dieser Personen
- `aktiv_min`, `passiv_min`: grob geschätzte aktive und passive Zeit in Minuten
- `schaerfe_1_bis_4`, `schaerfe`: geschätzte Schärfe (1 mild, 2 leicht scharf, 3 scharf, 4 sehr scharf), abgeleitet aus den Chili-Zutaten, nicht aus den Büchern
- `schwer_erhaeltlich`: Zutaten, die in der Schweiz schwer zu bekommen sind (leer, wenn unproblematisch)

Die Datei ist UTF-8 (mit BOM, damit Excel die Umlaute und chinesischen Zeichen richtig öffnet).

## Quellen

Die Rezepte stammen aus Fuchsia Dunlops Hunan-Kochbuch und «The Food of Taiwan». Die vollständigen Rezepttexte stehen im Claude-Dokument «Rezepte aus dem Kochbuch».

- Abstimmungsseite: https://claude.ai/artifact/R6yt37dcmZ4Shf9Jk6W6Jv
- Rezeptdokument: https://claude.ai/artifact/BmeRwQvu9pkCcsrHPCAKN4
