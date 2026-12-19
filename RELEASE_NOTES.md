# Release Notes für den Module Store – Entkoppler

Diese Datei enthält alles, was beim Einreichen im Symcon-Entwicklerbereich (Persönlicher Bereich → Entwicklerbereich) eingetragen wird. Bei jeder neuen Version oben einen Abschnitt ergänzen.

## Einreichung

| Feld | Wert |
| ---- | ---- |
| Bundle ID | Bei einem Update die vorhandene Bundle ID behalten. Für eine Erstveröffentlichung z. B. `de.blackorca.decoupler` (nur Kleinbuchstaben und Punkte, später nicht mehr änderbar) |
| GIT-URL | `https://github.com/BlackOrca/Decoupler` |
| GIT-Commit | Den neuesten Commit auf `main` auswählen |
| Kanal | Stable (wird vom Symcon-Team geprüft), oder zuerst Beta zum Testen |
| Kategorien | Mindestens eine; passend z. B. eine Kategorie für Hilfsmodule/Werkzeuge bzw. Energie (die genauen Namen gibt die Auswahlliste vor) |
| Keine funktionalen Änderungen | Nicht ankreuzen |
| Mindestversion | IP-Symcon 6.0 (`library.json`), liegt unter der aktuellen Stable |

Das Modul ist auf Englisch und Deutsch vollständig nutzbar, deshalb können beide Lokalisierungen angeboten werden. Eine einmal veröffentlichte Sprache muss in allen späteren Versionen bleiben.

## Lokalisierung Deutsch

**Name**

```
Entkoppler
```

**Beschreibung**

```
Spiegelt eine Quellvariable auf eine eigene, entkoppelte Variable und filtert dabei unplausible Werte heraus.

Archiv, Skripte und Visualisierung hängen an der entkoppelten Variable. Wird ein Gerät getauscht, wählt man nur die neue Quelle aus – ID und Archiv der entkoppelten Variable bleiben erhalten.

Filter für Integer und Float: Untergrenze, Obergrenze, maximale Änderung zwischen zwei Werten und eine Liste zu ignorierender Werte. So landen Ausreißer wie 85965824584 W gar nicht erst im Archiv. Zusätzlich kann der Wert invertiert werden. Unterstützt Boolean-, Integer- und Float-Variablen.
```

**Versionsinformation**

```
Version 1.1
- Die entkoppelte Variable behält ihre ID. Bisher wurde sie bei jedem Übernehmen, Symcon-Start und Modul-Update neu angelegt; Verknüpfungen zeigten dann ins Leere und das Archiv hing an der alten ID. Jetzt wird sie nur noch neu angelegt, wenn die Quelle einen anderen Typ hat.
- Maximale Änderung: Wird jetzt am zuletzt übernommenen Quellwert gemessen. Bisher wurde nach dem Einschalten des Invertierens jeder Wert verworfen, und eine neue Instanz blieb bei 0 stehen.
- Beim Wechsel der Quelle bleibt die alte Quelle nicht mehr als Referenz stehen.
- Eine nicht unterstützte Quelle (z. B. String) zeigt einen Fehlerstatus, statt die entkoppelte Variable zu löschen.
- Neu gegliedertes Konfigurationsformular mit Vorschau der aktuellen Werte.
- Überarbeitete Dokumentation.
```

**Link zur Dokumentation**

```
https://github.com/BlackOrca/Decoupler/blob/main/Decoupler/README.md
```

## Lokalisierung Englisch

**Name**

```
Decoupler
```

**Beschreibung**

```
Mirrors a source variable to its own decoupled variable and filters out implausible values.

Archive, scripts and visualization use the decoupled variable. When a device is replaced, just select the new source – ID and archive of the decoupled variable are kept.

Filters for Integer and Float: lower limit, upper limit, maximum change between two values and a list of values to ignore. Outliers never reach the archive. The value can also be inverted. Supports Boolean, Integer and Float variables.
```

**Versionsinformation**

```
Version 1.1
- The decoupled variable keeps its ID. Before, it was recreated on every apply, Symcon start and module update; links pointed to nothing and the archive stayed with the old ID. Now it is only recreated if the source has a different type.
- Maximum change: now measured against the last accepted source value. Before, every value was rejected after switching on the inverting, and a new instance stayed at 0.
- When the source changes, the old source no longer remains as a reference.
- An unsupported source (e.g. String) shows an error status instead of deleting the decoupled variable.
- Reorganized configuration form with a preview of the current values.
- Revised documentation.
```

**Link zur Dokumentation**

```
https://github.com/BlackOrca/Decoupler/blob/main/Decoupler/README.md
```

## Prüfung gegen die Review-Regeln des Stores

| Regel | Stand |
| ----- | ----- |
| Instanz ohne Einrichtung fehlerfrei anlegbar | Ja, Status 200 „Keine Quellvariable ausgewählt“ |
| Übersetzung für jede Lokalisierung | Formular, Statusmeldungen und Texte in `locale.json` vollständig (de) |
| Zugriff nur auf eigene oder zugewiesene Objekte | Liest nur die per Formular gewählte Quellvariable, schreibt nur die eigene Variable `Value` |
| Keine Objekte außerhalb der Instanz | Ja |
| Kein `IPS_SetProperty`/`IPS_ApplyChanges`/`IPS_LogMessage` | Ja |
| Kein benutzerdefiniertes Profil, kein Logging gesetzt | Ja; das Profil der Quelle wird als Standardprofil der eigenen Variable übernommen |
| Langer PHP-Tag | Ja |
| Name ohne „IPS“/„IPSymcon“ | Ja |
| Dokumentation zu Konfiguration und Verwendung | `Decoupler/README.md` |

## Frühere Versionen

### 1.0

- Erste Version.
