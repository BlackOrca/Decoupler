# Entkoppler (Decoupler)

Das Modul spiegelt eine Quellvariable auf eine eigene, **entkoppelte Variable** und filtert dabei unplausible Werte heraus.

Wozu das gut ist:

- **Gerätetausch ohne Datenverlust:** Archiv, Skripte, Automationen und Visualisierung hängen an der entkoppelten Variable. Geht das Gerät kaputt, wählt man im Entkoppler einfach die Variable des neuen Geräts als Quelle. Die entkoppelte Variable behält ihre ID und ihr Archiv.
- **Ausreißer gar nicht erst archivieren:** Statt maximal 1000 W meldet ein Gerät plötzlich 85965824584 W. Mit den Filtern kommt so ein Wert gar nicht erst in der entkoppelten Variable an, und man muss ihn nicht später aus dem Archiv suchen.

[English version below](#english)

### Inhaltsverzeichnis

1. [Funktionsumfang](#1-funktionsumfang)
2. [Voraussetzungen](#2-voraussetzungen)
3. [Installation](#3-installation)
4. [Einrichtung](#4-einrichtung)
5. [Statusvariablen](#5-statusvariablen)
6. [Statusmeldungen](#6-statusmeldungen)
7. [PHP-Befehlsreferenz](#7-php-befehlsreferenz)

### 1. Funktionsumfang

- Unterstützt Quellvariablen vom Typ Boolean, Integer und Float.
- Die entkoppelte Variable übernimmt Typ und Profil der Quelle (ein benutzerdefiniertes Profil hat Vorrang).
- Filter für Integer und Float:
  - **Untergrenze:** Werte kleiner oder gleich dem Grenzwert werden ignoriert.
  - **Obergrenze:** Werte größer oder gleich dem Grenzwert werden ignoriert.
  - **Maximale Änderung:** Sprünge, die größer sind als der eingestellte Wert, werden ignoriert.
  - **Liste zu ignorierender Werte:** z. B. `0` oder `-1`, wenn ein Gerät diese Werte bei Störungen meldet.
- **Invertieren:** Zahlen werden mit -1 multipliziert, Boolean-Werte umgekehrt.
- **Vorschau** im Konfigurationsformular: aktueller Wert der Quelle und der entkoppelten Variable.

Ein gefilterter Wert wird nicht weitergegeben. Die entkoppelte Variable behält dann ihren letzten Wert.

### 2. Voraussetzungen

- IP-Symcon ab Version 6.0

### 3. Installation

- Über den Module Store das Modul „Entkoppler“ installieren.
- Alternativ über das Module Control folgende URL hinzufügen: `https://github.com/BlackOrca/Decoupler`

### 4. Einrichtung

Unter „Instanz hinzufügen“ kann das Modul „Entkoppler“ mithilfe des Schnellfilters gefunden werden.

![Konfigurationsformular](form.png)

**Quelle**

| Einstellung    | Beschreibung                                                   |
| -------------- | -------------------------------------------------------------- |
| Quellvariable  | Variable, die entkoppelt werden soll (Boolean, Integer, Float) |

**Filter** (nur bei Integer- und Float-Quellen sichtbar)

| Einstellung             | Beschreibung                                                                                          |
| ----------------------- | ----------------------------------------------------------------------------------------------------- |
| Untergrenze             | Werte kleiner oder gleich diesem Wert werden ignoriert                                                |
| Obergrenze              | Werte größer oder gleich diesem Wert werden ignoriert                                                 |
| Maximale Änderung       | Weicht ein neuer Wert um mehr als diesen Betrag vom zuletzt übernommenen Wert ab, wird er ignoriert. Eine neu angelegte entkoppelte Variable übernimmt den ersten Wert ohne diese Prüfung. |
| Diese Werte ignorieren  | Liste einzelner Werte, die nie übernommen werden                                                       |

Das Wertfeld eines Filters ist erst bearbeitbar, wenn der Schalter des Filters eingeschaltet ist.

**Entkoppelte Variable**

| Einstellung                     | Beschreibung |
| ------------------------------- | ------------ |
| Wert invertieren                | Zahlen werden mit -1 multipliziert, Boolean-Werte umgekehrt. Die maximale Änderung wird am Wert der Quelle gemessen, das Ein- und Ausschalten des Invertierens beeinflusst sie also nicht. |
| Typ und Profil beibehalten      | Die entkoppelte Variable behält Typ und Profil, auch wenn eine Quelle mit anderem Typ oder Profil gewählt wird. Erst einschalten, wenn die entkoppelte Variable angelegt ist. |

Ohne „Typ und Profil beibehalten“ gilt: Wechselt man auf eine Quelle **gleichen Typs**, bleibt die entkoppelte Variable mit ID und Archiv erhalten, nur das Profil wird übernommen. Nur bei einer Quelle **anderen Typs** wird die Variable neu angelegt.

### 5. Statusvariablen

| Ident | Name | Typ                          | Beschreibung              |
| ----- | ---- | ---------------------------- | ------------------------- |
| Value | Wert | wie die Quelle (Boolean, Integer, Float) | Der entkoppelte Wert |

### 6. Statusmeldungen

| Code | Bedeutung                                                        |
| ---- | ---------------------------------------------------------------- |
| 102  | Instanz ist aktiv                                                |
| 200  | Keine Quellvariable ausgewählt                                   |
| 201  | Typ der Quellvariable wird nicht unterstützt (z. B. String)      |

### 7. PHP-Befehlsreferenz

Das Modul hat keine Befehle für den Einsatz in Skripten. Der Wert wird automatisch bei jeder Aktualisierung der Quellvariable übernommen.

---

## English

The module mirrors a source variable to its own **decoupled variable** and filters out implausible values on the way.

- **Replace devices without losing data:** archive, scripts and visualization use the decoupled variable. When a device is replaced, select the new device's variable as source. The decoupled variable keeps its ID and archive.
- **Keep outliers out of the archive:** values outside the configured limits never reach the decoupled variable.

**Features**

- Source variables of type Boolean, Integer and Float.
- The decoupled variable takes over type and profile of the source (a custom profile takes precedence).
- Filters for Integer and Float: lower limit (`<=`), upper limit (`>=`), maximum change compared to the last accepted value, and a list of values to ignore.
- Invert: numbers are multiplied by -1, Boolean values are negated.
- Preview of the current source and decoupled value in the configuration form.

A filtered value is not passed on, the decoupled variable keeps its last value.

**Keep type and profile:** switch this on only after the decoupled variable has been created. Without it, selecting a source of the same type keeps the decoupled variable including ID and archive. Only a source of a different type recreates the variable.

**Requirements:** IP-Symcon 6.0 or later.

**Installation:** via the Module Store, or add `https://github.com/BlackOrca/Decoupler` in the Module Control.
