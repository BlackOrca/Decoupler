# Entkoppler für IP-Symcon | Decoupler for IP-Symcon

Spiegelt eine Quellvariable auf eine eigene, entkoppelte Variable und filtert dabei unplausible Werte heraus.
Archiv, Skripte und Visualisierung hängen an der entkoppelten Variable. Bei einem Gerätetausch wählt man nur eine neue Quelle, und Ausreißer landen gar nicht erst im Archiv.

Mirrors a source variable to its own decoupled variable and filters out implausible values.

## Module

| Modul | Beschreibung |
| ----- | ------------ |
| [Entkoppler](Decoupler/README.md) | Filter (Untergrenze, Obergrenze, maximale Änderung, Liste zu ignorierender Werte), Invertieren, Vorschau |

![Konfigurationsformular](Decoupler/form.png)

## Änderungen

### 1.1

- Die entkoppelte Variable behält ihre ID. Bisher wurde sie bei jedem Übernehmen, Symcon-Start und Modul-Update neu angelegt, Verknüpfungen zeigten dann ins Leere und das Archiv hing an der alten ID. Jetzt wird sie nur noch neu angelegt, wenn die Quelle einen anderen Typ hat.
- Beim Wechsel der Quelle wird die alte Quelle nicht mehr als Referenz geführt.
- Eine nicht unterstützte Quelle (z. B. String) setzt den Status 201, statt die entkoppelte Variable zu löschen.
- Maximale Änderung: Sie wird jetzt am zuletzt übernommenen Quellwert gemessen. Bisher verwarf der Filter nach dem Einschalten des Invertierens jeden Wert, und eine neue Instanz übernahm keinen Wert, der weiter als die erlaubte Änderung von 0 entfernt war.
- Neu gegliedertes Konfigurationsformular mit Vorschau der aktuellen Werte.
- Überarbeitete Dokumentation.

### 1.0

- Erste Version.

## Tests

Im Ordner `tests/` liegen Skripte für eine Symcon-Testinstanz (`symcon-test`), die Filter, Invertieren und den Erhalt der Variablen-ID prüfen.

## Lizenz

Das Modul darf ausschließlich nicht-kommerziell genutzt werden.
