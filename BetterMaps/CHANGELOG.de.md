# Änderungen

## 1.36.3

- **Behoben: Grundriss der Blackfathom-Tiefe war zerstückelt.** Die Innenraum-Ansicht der Blackfathom-Tiefe (Instanzfenster und Instanzkarte, Knopf „Innenraum“) zeigte seit einem Update des Forever-Clients Teile des Dungeons an falschen Stellen. Forever hat Teile des Dungeons umgebaut (der Teich von Ask'ar ist jetzt ein großer zusammenhängender Bereich) und die Innenraum-Kacheln neu gezeichnet. BetterMaps liest die Instanzdaten jetzt aus dem aktuellen Client (Build 1.60.1.70938): Teich von Ask'ar, versunkene Weihekammer, Mondschreinruine und Aku'mais Unterschlupf passen wieder zusammen. Die gezeichnete Dungeonkarte mit ihren drei Etagen und die Bossmarken bleiben unverändert.
- **Stratholme unverändert:** Die Spieldateien von Stratholme wurden im selben Update umnummeriert, die Innenraum-Kacheln aber nicht neu gezeichnet. BetterMaps behält die Anordnung, die zu den Kacheln passt; der Grundriss von Stratholme sieht genau aus wie bisher.
- **Raumnamen aus dem aktuellen Client:** Einige Räume heißen jetzt so wie im Spiel, zum Beispiel in den Blackrocktiefen „Das Domizil“, in den Karazhangruften „Der Sumpf der Verzweiflung“ und „Der Foliant der Reuelosen“, im Brand von Andorhal „Das Große Vestibül“. In Dalaran folgt die Raumliste dem Spiel: neu sind das Besucherzentrum von Dalaran, der Runenwebersalon und die Wunderwerke, der Handelsmarkt von Dalaran und Zauber und Zauberhaftes entfallen, der Salon der Sprachkundler umfasst nur noch seinen eigenen kleinen Raum. Wer für einen der umbenannten Räume eine Etage gewählt hatte, wählt sie einmal neu.
- **Quest-Teilen mit älteren Versionen:** Ein von Gildenmitgliedern geteilter Questgeber landet in dem Raum, dessen Lage zur mitgesendeten Raummitte passt. Ein Gildenmitglied mit einer älteren BetterMaps-Version, dessen Raumliste anders sortiert ist, setzt den Questgeber dadurch nicht mehr in den falschen Raum. Passt kein Raum, wird der Eintrag verworfen.
- **Richtlinien-Check:** Reine Aktualisierung der Kartendaten. Keine geschützten Funktionen, keine Automatisierung von Spielentscheidungen, keine Hooks auf Blizzard-Frames.

## 1.36.2

- **Behoben: Höhlen des Wehklagens zeigen jetzt den Forever-Grundriss statt der alten Karte.** Ein Nutzerbericht: Die Karte der Höhlen des Wehklagens war die Retail-Karte, nicht die von Forever. Forever hat den Dungeon neu gebaut (neuer Innenraum mit der runden Arena und dem Gewundenen Abgrund), die alte gezeichnete Dungeonkarte aus den Spieldateien passte nicht mehr dazu.
- **Jetzt:** Instanzfenster und Instanzkarte in der Weltkarte zeigen als einzige Karte den Grundriss aus den Innenraum-Kacheln des Forever-Clients, mit den Raumnamen Kreischende Schlucht, Fangzahngrube, Klippe der Ewiglebenden, Träumerstein und Gewundener Abgrund. Die Ansichtsknöpfe entfallen für diese Instanz wie bei den anderen Instanzen, die nur einen Grundriss haben. Der Flicken aus dem Dungeon-Journal, der zur alten Karte gehörte, wird nicht mehr mitgeliefert.
- **Bossmarken:** Mitgelieferte Positionen, die sich auf die alte Karte bezogen (Verdan der Ewiglebende, Mutanus der Verschlinger), sind entfernt, damit keine Marke an falscher Stelle erscheint. Diese Bosse stehen ohne Marke in der Liste, bis ihre Position beim ersten Kill gelernt wird. Lady Anacondra behält ihre im Grundriss gemessene Position. Selbst gelernte oder gesetzte Bosspositionen auf der alten Karte werden nicht mehr gezeigt; der nächste Kill lernt sofort eine neue Position.
- **Richtlinien-Check:** Reine Korrektur der Kartendaten. Keine geschützten Funktionen, keine Automatisierung von Spielentscheidungen, keine Hooks auf Blizzard-Frames.

## 1.36.1

- **Behoben: Ruckler mit aktivem, weit entferntem Wegpunkt, besonders in Städten wie Unterstadt.** Ein Nutzerbericht: starker Lag in Unterstadt, während ein Wegpunkt im Dämmerwald gesetzt war.
- **Ursache:** Der Laufweg (rote Punkte) wurde jedes Mal sofort komplett neu berechnet, sobald du mehr als 15 Yards neben dem Weg standest. Wer in einer Stadt herumläuft, statt dem Weg zu folgen, löste damit praktisch pausenlos neue Berechnungen aus. Eine Berechnung über den halben Kontinent braucht rund 2 Sekunden Rechenzeit, verteilt auf viele Bilder, und einzelne Bilder dauerten dabei deutlich länger als die vorgesehenen 3 Millisekunden.
- **Jetzt:** Wer vom Weg abweicht, bekommt die neue Berechnung mit wachsender Pause: frühestens 5 Sekunden nach der letzten Berechnung, danach 10, 20, 40 und höchstens einmal pro Minute. Bis dahin zeigen die Punkte wie gewohnt den Weg von dir zum Rest der bisherigen Strecke. Die Pause beginnt wieder bei 5 Sekunden, sobald du 15 Sekunden am Stück auf dem Weg bist, ein neues Ziel setzt oder mit `/bmaps route neu` selbst neu berechnest. Ein neues Ziel und `/bmaps route neu` rechnen weiterhin sofort.
- **Leiser im Hintergrund:** Automatische Neuberechnungen nutzen höchstens 1 Millisekunde pro Bild (neue Ziele weiterhin 3). Die Berechnung hält diese Grenze jetzt viel genauer ein, auch beim ersten Zerlegen der Laufdaten eines Gebiets. Pro Berechnung entsteht nur noch ein Bruchteil des bisherigen Speichermülls (im Prüfstand rund 0,4 statt 11 MB), weil Arbeitstabellen wiederverwendet und mehr Kartenkacheln zwischengespeichert werden. Die Arbeitstabellen werden freigegeben, sobald kein Laufweg mehr aktiv ist. Der berechnete Weg selbst ist unverändert.
- **Diagnose:** `/bmaps route debug` nennt zusätzlich die Stufe der automatischen Neuberechnung, die aktuelle Pause und wann die nächste frühestens kommt.
- **Richtlinien-Check:** Reine Leistungsverbesserung. Keine geschützten Funktionen, keine Automatisierung von Spielentscheidungen, keine neuen Hooks oder Skripte auf Blizzard-Frames, kein Eingriff in Kartenausschnitt oder Zoom.

## 1.36.0

- **Behoben: Ruckler und hohe Grafiklast durch BetterMaps.** Mehrere Nutzer berichteten von CPU- und GPU-Lags, vor allem nach dem Einloggen, nach Ladebildschirmen und Zonenwechseln, aber auch einfach beim Spielen ohne offene Karte.
- **Ursache 1 – Vorladen der Geländekarte:** Die „Sofortkarte“ lud 2 Sekunden nach jedem Login, Ladebildschirm und Zonenwechsel bis zu 2600 Geländekacheln (beider Kontinente) mit bis zu 40 Dateien pro Bild und hielt sie dauerhaft als Texturen im Grafikspeicher. Das kostete Ruckler beim Nachladen und auf schwächeren oder integrierten Grafikkarten dauerhaft viel Grafikspeicher.
- **Ursache 2 – Arbeit bei geschlossener Karte:** Auch ohne offene Weltkarte liefen in jedem Bild mehrere BetterMaps-Takte (Kartenwächter, Wegpunkte, Vorladen, Laufweg) mit Maus- und Spielabfragen, obwohl es nichts zu tun gab.
- **Neu: Auswahl „Karten-Vorladen“ mit drei Stufen** statt des Schalters „Geländekarte vorladen“ (Hauptfenster, Seite „Karte“, Abschnitt „Gelände“, auch im Blizzard-Einstellungsmenü):
  - **Umgebung** (neuer Standard): nur die Kacheln rund um dich auf deinem Kontinent, nächste zuerst, höchstens 300. Erst 5 Sekunden nach einem Ladebildschirm, neu nur bei einem echten Gebietswechsel (nicht bei jedem Untergebiet), höchstens 4 Kacheln pro Bild und nur, wenn das letzte Bild flüssig war, nie im Kampf und nicht im Flug. Bei geschlossener Karte behält BetterMaps höchstens 300 zusätzliche Kacheln und leert die übrigen Texturen, damit das Spiel den Grafikspeicher freigeben kann.
  - **Alles:** das bisherige Verhalten (beide Kontinente, bis 2600 Kacheln) – braucht viel Grafikspeicher, nur für starke Rechner. Ebenfalls gedrosselt: höchstens 8 Kacheln pro Bild, gleiche Bedingungen.
  - **Aus:** nichts vorladen, die Kacheln laden beim Öffnen der Karte (mit der bekannten Fortschrittszeile). Eine Minute nach dem Schließen der Karte werden zusätzlich gehaltene Texturen geleert.
- **Umstellung:** Alle bestehenden Einstellungen werden einmalig auf „Umgebung“ gesetzt – auch wenn das Vorladen bisher an war. Beim ersten Login nach dem Update erklärt das eine Chatzeile. **Wer das alte Verhalten zurück möchte:** `/bmaps vorladen alles` (englisch `/bmaps preload all`) oder im Hauptfenster „Karten-Vorladen: Alles“ wählen.
- **Befehle:** `/bmaps vorladen aus|umgebung|alles|jetzt|debug` (Alias `preload`, englisch `off|near|all|now`). Die alten Wörter funktionieren weiter: `an` = Umgebung, `aus` = Aus, `umschalten` wechselt zwischen Aus und Umgebung. `debug` nennt zusätzlich Stufe, Budget, gehaltene und geleerte Texturen.
- **Leerlauf:** Bei geschlossener Weltkarte und ohne Wegpunkt, Laufweg oder Flug läuft von BetterMaps nur noch ein einziger Bild-Takt, der in fast allen Bildern nach einem Zählervergleich zurückkehrt und zweimal pro Sekunde kurz nachsieht. Wegpunkt-, Vorlade- und Laufweg-Treiber schlafen und werden gezielt geweckt (Karte öffnen, Wegpunkt setzen, Gebietswechsel, Kampfende). Das Öffnen der Karte wird weiterhin im selben Bild erkannt. Die Abfragen für Mitteltaste und Strg+Linksklick laufen nur bei offener Karte. Wegpunkt-Pfeil, Minikarten-Punkt, Laufweg-Punkte, Flugzeiten-Leiste und Broker-Text funktionieren wie bisher.
- **Offene Karte:** Flugpunkte, Kartenpunkte, Zonenübergänge und der Wegpunkt auf der Karte werden nur noch neu angeordnet, wenn sich Ausschnitt, Zoom oder Fenstergröße geändert haben, statt in jedem Bild. Der Kartenwechsel-Wächter prüft den Gamepad-Schonmodus erst nach seinem Sekundentakt.
- **Messen:** `/bmaps perf 5` misst jetzt alle BetterMaps-Treiber, getrennt nach „Karte geschlossen“ und „Karte offen“ (ms pro Bild und Aufrufe je Teil), und nennt Addon-Speicher, gehaltene Geländetexturen und die Vorlade-Stufe. Die Zeilen landen auch im Fehlerspeicher (`/bmaps errors show`) zum Weitergeben.
- **Richtlinien-Check:** Reine Leistungsverbesserung. Keine geschützten Funktionen, keine Automatisierung von Spielentscheidungen, keine Hooks auf Blizzard-Frames (das Erkennen der geöffneten Karte nutzt einen eigenen, unsichtbaren Rahmen in der Weltkarte mit eigenem Takt), kein Eingriff in Kartenausschnitt oder Zoom.

## 1.35.1

- **Neu: Eingang „Die Versunkene Stadt“ auf der Karte.** Ein Nutzerhinweis: Der Dungeon-Eingang fehlte. Er steht jetzt im Schlingendorntal bei 45,3 / 67,8 mit dem Eingangssymbol des Spiels, samt Tooltip und Wegpunkt per Klick, Mitteltaste oder Strg+Linksklick. Die Instanz steht noch nicht in den Spieldaten des Clients, deshalb ist der Eingang von Hand eingetragen; ein Stufenbereich ist noch nicht hinterlegt, und es gibt weder eine Instanzkarte noch einen Eintrag in der Instanzliste.

## 1.35.0

- **Behoben: Wegpunkte lassen sich wieder überall auf der Weltkarte setzen.** Ein Nutzerbericht: „Die Wegpunkte gehen nicht mehr, nur noch bei Dungeon-Markierungen und Geistheilern, soll aber überall gehen.“ Mittlere Maustaste und Strg+Linksklick setzen jetzt überall einen Wegpunkt samt Kartenmarkierung des Spiels und Zielverfolgung in der Welt: auf freier Kartenfläche an der Mausposition (Titel = Gebiet unter der Maus), auf allen BetterMaps-Symbolen (Flugpunkte, Schiffe/Zeppeline/Tram, Instanzeingänge, Geistheiler, Zonenübergänge, Questpunkte, Quest-Suche) und auf Blizzard-Symbolen (Titel = Name des Symbols).
- **Ursache:** Die Mitteltaste setzte bisher nur auf einem Symbol etwas; auf freier Fläche passierte gar nichts. Strg+Linksklick (und die Mitteltaste auf Flugpunkten) kam nur an, wenn der Klick die Kartenfläche des Spiels erreichte. Öffnet sich die Karte in einem Zustand, in dem Blizzards eigene Kartensymbole Klicks nicht durchreichen dürfen (im Fehlerprotokoll als blockiertes `SetPassThroughButtons`/`SetPropagateMouseClicks` beim Öffnen der Karte sichtbar), verschlucken diese Symbole den Klick. Nur die Kartenpunkte von BetterMaps (Instanzeingänge, Geistheiler) nahmen ihre Klicks selbst an – deshalb gingen nur sie.
- **Jetzt:** Solange die Weltkarte offen ist, liest BetterMaps Mitteltaste und Strg+Linksklick per Abfrage, unabhängig davon, welcher Frame den Klick bekommt, und bestimmt das Ziel aus dem, was unter der Maus liegt. Gezählt wird wie bisher nur ein kurzer Klick (innerhalb von 0,6 Sekunden, höchstens 6 Pixel Bewegung); Ziehen und Schwenken setzen nichts. Bedienelemente auf und neben der Karte, Symbole anderer Addons und die Kartenmarkierung des Spiels selbst lösen nichts aus, die Instanzansicht ebenfalls nicht. Der Kartenausschnitt ändert sich nie.
- **Strg+Linksklick auf eigene Symbole:** Kartenpunkte setzen den Wegpunkt (auch wenn der Punkt schon das Ziel ist), Zonenübergänge setzen ihn, statt die Karte zu wechseln, Questpunkte setzen ihn, statt die Questdetails zu öffnen. Die Mitteltaste setzt auf Questpunkten jetzt ebenfalls die Markierung.
- **Karten ohne Wegpunkt-Erlaubnis:** Erlaubt die angezeigte Karte keine Kartenmarkierung (etwa ein Kontinent), rechnet BetterMaps die Stelle auf die Zone darunter, die beste Karte für diese Weltstelle oder die Elternkarten um. Geht das nirgends, steht eine klare Chatzeile da, und Pfeil und Minikarten-Punkt von BetterMaps bleiben gesetzt.
- **Kein stiller Fehlschlag mehr:** Verhindert eine Einstellung die Kartenmarkierung des Spiels („Spiel-Wegpunkt mitsetzen“ aus, Wegpunkt-System Naowh Forever gewählt, Gamepad-Schonmodus), sagt BetterMaps beim ersten ausdrücklichen Setzen der Sitzung, welche – und wo man sie ändert. Die Einstellungen selbst wirken unverändert; ein von Naowh Forever gesetzter Wegpunkt wird wie bisher nur durch einen ausdrücklichen Klick ersetzt.
- `/bmaps way debug` zeigt zusätzlich den letzten Klick: Zeit, Art (Mitteltaste oder Strg+Linksklick), Karte, Ziel, Ergebnis und den Spiel-Wegpunkt (gesetzt auf Karte … oder nicht gesetzt mit Grund).
- **Richtlinien-Check:** Setzen des Wegpunkts über `C_Map.SetUserWaypoint` wie bisher, ausschließlich nach einem ausdrücklichen Klick. Keine geschützten Funktionen, keine Automatisierung von Spielentscheidungen, keine neuen Hooks auf Blizzard-Frames (die Abfrage liest nur Maustasten und den Frame unter der Maus), kein Vorbefüllen des Chatfelds, kein Eingriff in Kartenausschnitt oder Zoom.

## 1.34.0

- **Die nahtlose Weltkarte aus 1.31.0 bis 1.33.0 ist komplett entfernt.** Eine Nutzerentscheidung: Die Bedienung hat im Spiel nicht überzeugt – Zonen mussten weiterhin ausgewählt werden, der Zoom ruckelte und Höhlenkarten erschienen nicht. Karte, Zoom, Gelände, Höhlenkarten und das Merken der Kartenansicht verhalten sich wieder exakt wie in 1.30.0; der Befehl `/bmaps nahtlos` und der Schalter im Hauptfenster sind weg. Eine gespeicherte Einstellung „nahtlos“ hat keine Wirkung mehr und wird beim Laden aufgeräumt.
- **Neu: Einstellungssuche mit Vorschlägen.** Ein Nutzerwunsch: „eine Suche, wo man nach Einstellungen suchen kann, mit Vorschlägen der Einstellungen“. Das Hauptfenster hat oben rechts in der Titelleiste ein Suchfeld „Einstellung suchen…“, auf jeder Seite.
- **Vorschläge ab dem ersten Buchstaben:** bis zu acht Zeilen mit dem Namen der Einstellung, Seite und Abschnitt, in dem sie steht („Karte · Gelände“), und dem Anfang ihres Tooltips. Auch die Seiten selbst sind Vorschläge („Seite öffnen“). Kein Treffer: „Keine Einstellung gefunden“.
- **Was gefunden wird:** Namen, Tooltips, Seiten- und Abschnittstitel und die Wahlmöglichkeiten von Auswahlfeldern, ohne Rücksicht auf Groß- und Kleinschreibung und Umlaute; bei mehreren Wörtern müssen alle passen. Zuerst Namen, die mit dem Suchtext beginnen, dann Namen, die ihn enthalten, dann Treffer in Seite und Abschnitt, dann im Tooltip.
- **Tastatur und Maus:** Pfeil hoch/runter bewegt die Auswahl, Enter wählt, Esc leert das Feld; Darüberfahren hebt hervor, ein Klick wählt. Das × leert das Feld.
- **Wahl einer Einstellung** öffnet ihre Seite, scrollt zu ihr und umrahmt sie kurz golden (1,5 Sekunden).
- **Befehl:** `/bmaps suche <Text>` (englisch `/bmaps search <text>`) öffnet das Fenster mit dem Text im Feld und zeigt die Vorschläge; steht in `/bmaps help`.
- **Richtlinien-Check:** Reine Anzeige. Die Suche liest die eigene Einstellungsliste von BetterMaps und öffnet das eigene Fenster; keine geschützten Funktionen, keine Automatisierung von Spielentscheidungen, kein Eingriff in Blizzard-Frames, keine Hooks, keine Chatnachrichten.

## 1.30.0

- **Neu: Unerforschte Gebiete mit drei Stufen – standardmäßig vollständig aufgedeckt.** Ein Nutzerwunsch: In OpenMap sieht die Weltkarte vollständig aus, ohne dunkle Flächen, und genau so soll sie auch in BetterMaps aussehen. Statt des Schalters „Unerforschte Gebiete abdunkeln“ gibt es jetzt die Auswahl „Unerforschte Gebiete“ mit drei Stufen:
  - **Aufdecken** (neuer Standard): Auf der normalen Weltkarte werden noch nicht erkundete Gebiete mit ihren Kartenbildern vollständig gezeichnet, ohne Abdunkelung – die Karte sieht aus, als wärst du schon überall gewesen. Auf der Geländekarte zeichnet BetterMaps nichts, das Gelände zeigt ohnehin alles.
  - **Aufdecken und abdunkeln:** genau das bisherige Verhalten – aufgedeckt, aber dunkler, damit du siehst, wo du noch nicht warst; auf der Geländekarte leicht dunkler getönt. Der Regler „Stärke der Abdunkelung“ wirkt nur in dieser Stufe.
  - **Wie Blizzard (leer):** BetterMaps zeichnet nichts; die normale Weltkarte bleibt leer, bis du dort warst. Die Geländekarte zeigt trotzdem alles.
- **Umstellung deiner Einstellung:** Wer die Abdunkelung ausgeschaltet hatte, landet bei „Wie Blizzard (leer)“. Alle anderen landen beim neuen Standard „Aufdecken“ – **wer die Abdunkelung weiter haben möchte, wählt „Aufdecken und abdunkeln“ neu** (Hauptfenster, Seite „Karte“, Abschnitt „Gelände“, oder `/bmaps unerforscht abdunkeln`). Die gespeicherte Stärke bleibt erhalten.
- **Befehle:** `/bmaps unerforscht anzeigen|abdunkeln|ausblenden` (englisch `/bmaps unexplored show|dim|hide`) wählt die Stufe direkt, `umschalten` wechselt der Reihe nach Aufdecken → Aufdecken und abdunkeln → Wie Blizzard. Die bisherigen Wörter funktionieren weiter: `an` = abdunkeln, `aus` = wie Blizzard. `/bmaps unerforscht` ohne Zusatz nennt die Stufe, `stärke <10-80>` und `debug` wie bisher; `debug` nennt jetzt Stufe und Kartenart.
- **OpenMap erkannt:** Wie bei Leatrix Maps und MapUtils zeichnet BetterMaps auf der Blizzard-Karte nichts zusätzlich, solange OpenMap geladen ist.
- Auf der Seite „Kartensymbole“ steht die Auswahl weiter unter „Auf der Weltkarte“; „Alle an“, „Alle aus“ und „Standard“ lassen sie unverändert.
- **Richtlinien-Check:** Reine Anzeige, keine geschützten Funktionen, kein Eingriff in Blizzard-Frames, der Kartenausschnitt wird nie verändert.

## 1.29.1

- **Entfernt: Unerforschte Gebiete ohne Gelände.** Die mit 1.29.0 eingeführte Funktion ist wieder draußen. Auf der Geländekarte zeigten unerforschte Gebiete die normale Karte, und im Spiel sah das Ergebnis schlecht aus: Die Kartenbilder fügten sich nicht ins Gelände ein. Unerforschte Gebiete sehen jetzt wieder genau so aus wie vor 1.29.0: Das Gelände bleibt, „Unerforschte Gebiete abdunkeln“ dunkelt sie wie gewohnt ab. Der Schalter „Unerforschte Gebiete ohne Gelände“ und der Befehl `/bmaps unerforscht verbergen` sind entfernt; ein dafür gespeicherter Wert bleibt ohne Wirkung.

## 1.29.0

- **Neu: Unerforschte Gebiete ohne Gelände.** Ein Nutzerwunsch: Was du noch nicht aufgedeckt hast, soll auch als Geländekarte nicht zu sehen sein. Auf Zonenkarten mit sichtbarer Geländekarte zeigt jedes noch nicht erkundete Gebiet jetzt die normale Karte – genau so, wie es auf Blizzards eigener Karte aussieht, bevor du dort warst. Erkundete Gebiete behalten das Gelände, der Übergang folgt den weichen Rändern der Erkundungsflächen des Spiels.
- **Standardmäßig an, abschaltbar:** Hauptfenster, Seite „Karte“, Schalter „Unerforschte Gebiete ohne Gelände“ (direkt unter der Stärke der Abdunkelung), oder `/bmaps unerforscht verbergen an|aus|umschalten` (englisch `/bmaps unexplored hide on|off|toggle`).
- **Zusammenspiel mit der Abdunkelung:** „Unerforschte Gebiete abdunkeln“ bleibt ein eigener Schalter. Sind beide an, zeigen unerforschte Gebiete die normale Karte leicht abgedunkelt; ist nur der neue Schalter an, die normale Karte ohne Abdunkelung; ist nur die Abdunkelung an, bleibt alles wie bisher.
- Nur auf der Geländekarte: Die normale Weltkarte ändert sich nicht. Wie die Abdunkelung wirkt die Funktion nur auf Zonenkarten und pausiert in der Instanzkarte und im Gamepad-Schonmodus. Erscheint oder verschwindet das Gelände (Knopf, Zoomstufen), zieht die Darstellung sofort nach. Addons, die die normale Karte aufdecken (Leatrix Maps, MapUtils), beeinflussen sie nicht.
- Liefert das Spiel für eine Zone keine Kartenbilder, werden unerforschte Gebiete stattdessen dunkel abgedeckt.
- `/bmaps unerforscht debug` nennt zusätzlich, ob die Funktion an ist, wie viele Grundkarten-Kacheln gefunden wurden und ob die dunkle Abdeckung als Rückfall greift.
- **Richtlinien-Check:** Reine Anzeige. Keine geschützten Funktionen, keine Automatisierung von Spielentscheidungen, keine Eingriffe in Blizzard-Frames oder -Funktionen, der Kartenausschnitt (Zoom und Lage) wird nie verändert.

## 1.28.0

- **Neu: Kurzbefehl `/bm` für Wegpunkte mit Richtungspfeil**, wie man es von TomTom kennt. Ein Nutzerwunsch: „Wegpunkt per /bm Koordinaten, mit Wegweiser.“ `/bm 52.3 41.8` setzt den Wegpunkt auf der Karte, auf der du stehst – mit Spiel-Markierung, Minikarten-Punkt, Laufweg und dem grünen Richtungspfeil.
- **Formate:** `/bm 45 67`, `/bm 45.3 67.8`, `/bm 45,3 67,8` (deutsches Dezimalkomma), `/bm 45,67`, `/bm 45.3, 67.8`, `/bm 45/67`, `/bm (45, 67)` und `/bm [45.3, 67.8]` – so lassen sich Koordinaten aus Guides und Webseiten direkt einfügen. Werte von 0 bis 100.
- **Eigener Titel:** Alles nach den Zahlen wird zum Titel, etwa `/bm 45 67 Goldmine Eingang`. Ohne Titel heißt der Wegpunkt wie bisher „Zone x, y“.
- **Anderes Gebiet:** Steht ein Gebietsname vor den Zahlen, gilt die Koordinate dort: `/bm Westfall 45 67`, `/bm Dun Morogh 30,5 60`. Groß-/Kleinschreibung, Leerzeichen, Unterstriche und Akzente (ä, é …) spielen keine Rolle, ein eindeutiger Anfang reicht (`/bm West 45 67`). Gesucht wird in den Zonen und Kontinenten des Spiels in der Sprache deines Clients. Unbekannte Gebiete melden „Gebiet ‚…‘ nicht gefunden“, es wird dann kein Wegpunkt gesetzt.
- **Der Pfeil kommt mit:** Setzt du einen Wegpunkt per Befehl und der zusätzliche Richtungspfeil ist aus, schaltet BetterMaps ihn ein und sagt einmal je Sitzung im Chat, wo er wieder ausgeht (Hauptfenster, Seite „Wegpunkte“, Schalter „Zusätzlicher Richtungspfeil“; `/bmaps hub wegpunkte`). Der Schalter im Hauptfenster zeigt den neuen Stand.
- **Restzeit wie bei TomTom:** Bewegst du dich auf den Wegpunkt zu, zeigt der Pfeil neben der Entfernung die geschätzte Restzeit, etwa „230 m (0:33)“, über einer Stunde als Stunden:Minuten. Geschätzt wird aus deiner Annäherung der letzten drei Sekunden; stehst du still oder entfernst dich, steht nur die Entfernung da. Der Text wird höchstens zweimal pro Sekunde neu gesetzt.
- **Zusammenspiel mit BetterMessenger:** BetterMessenger benutzt `/bm` ebenfalls. BetterMaps meldet `/bm` erst nach dem Einloggen an und reicht alles, was nicht mit einer Zahl beginnt, unverändert an BetterMessenger weiter (`/bm`, `/bm chat`, `/bm help` …). Koordinaten, Koordinaten mit einem bekannten Gebietsnamen davor und `/bm way …` bzw. `/bm ziel …` (etwa `/bm way clear`) behandelt BetterMaps. BetterMessenger bleibt außerdem über `/bettermessenger` erreichbar.
- **Auch `/way` und `/wegpunkt`** – aber nur, wenn kein anderes Addon (etwa TomTom) sie schon belegt. Diese beiden reichen nie weiter.
- `/bmaps way debug` (oder `/bm way debug`) nennt zusätzlich die angemeldeten Kurzbefehle, wohin `/bm` ohne Koordinaten geht und ob das Spiel `/bm` schon BetterMaps zugeordnet hat.
- **Richtlinien-Check:** Das Feature betrifft nur die Anzeige und das Setzen des Wegpunkts über `C_Map.SetUserWaypoint` (wie bisher). Keine geschützten Funktionen, keine Automatisierung von Spielentscheidungen, kein Vorbefüllen des Chatfelds, keine Änderung an Blizzard-Tabellen außer dem üblichen Anmelden eigener Slash-Befehle, kein Eingriff in fremde Addons – BetterMessenger und andere `/bm`-Besitzer werden nur aufgerufen, nicht verändert.

## 1.27.0

- **Behoben: In einer Instanz kommst du wieder auf die Weltkarte.** Ein Nutzerbericht: „Wenn man in einer Ini ist, kommt man nicht mehr auf die Weltkarte.“ Ursache: Der Forever-Client kennt für Dungeons und Schlachtzüge keine eigenen Spielkarten (in seinen Kartendaten stehen nur Kosmos, vier Kontinente, die Zonen und ein paar Sonderkarten). In einer Instanz weiß das Spiel deshalb nicht, auf welcher Karte du stehst, und BetterMaps konnte „du schaust gerade eine andere Karte an“ nicht erkennen – die Instanzkarte lag über jeder Karte, auch über Kontinent und Zonen.
- **Neu: Knopf „Weltkarte“** in der Kopfzeile der Instanzkarte, rechts neben dem Instanznamen. Ein Klick zeigt die Zone, in der der Eingang dieser Instanz liegt, und rückt den Eingang in die Mitte (mit der gemerkten Zoomstufe der Zone). Liegt der Eingang in keiner bekannten Zone, erscheint der Kontinent. Von dort blätterst du wie gewohnt weiter; Gelände, Beschriftungen, Kartenpunkte und alle anderen BetterMaps-Ebenen arbeiten auf der Weltkarte ganz normal.
- **Zurück:** Oben links steht dann ein kleines Feld mit dem Instanznamen und dem Knopf „Instanzkarte“. Ein Klick darauf zeigt wieder die Instanzkarte mit der zuletzt gezeigten Etage.
- **Bleibt bestehen:** Die Wahl gilt, solange du in dieser Instanz bist. Öffnest du die Karte erneut, erscheint wieder die Zone mit dem Eingang (danach bleibt dein Blättern unangetastet). Beim Verlassen der Instanz oder in einer anderen Instanz zeigt BetterMaps wieder zuerst die Instanzkarte.
- **Tastenbelegung:** Neu unter *Tastenbelegungen → AddOns → BetterMaps*: „In Instanzen zwischen Instanzkarte und Weltkarte wechseln“ (ohne Vorbelegung). Bei geschlossener Karte öffnet die Taste die Karte gleich auf der Weltkarte. Außerhalb einer Instanz erscheint ein kurzer Hinweis im Chat.
- **Befehle:** `/bmaps dungeon weltkarte` (oder `world`) zeigt die Weltkarte, `/bmaps dungeon instanzkarte` (oder `instance`) die Instanzkarte, `/bmaps dungeon karte` (oder `map`) schaltet um. `/bmaps dungeon map an|aus|umschalten|größe` wirkt wie bisher auf die Einstellung. `/bmaps dungeon debug` nennt zusätzlich den Weltkarte-Modus und die Zielkarte samt Eingang.
- Im Kampf schaltet die Karte um, ohne den Ausschnitt zu verschieben; im Gamepad-Schonmodus ist die Instanzkarte ohnehin aus.
- **Neu: Kartenwechsel-Protokoll** für den Bericht „in Dun Morogh öffnet sich beim Mausrad-Zoomen die Karte von Eisenschmiede“. `/bmaps switch debug` listet jetzt die letzten 10 Kartenwechsel mit Uhrzeit, von welcher zu welcher Karte und der erkannten Ursache: „Karte folgt dir“, Rücknahme, Sprung nach Gebietswechsel, Ansicht beim Schließen, Standort, Weltkarte in der Instanz, beim Öffnen, „Mausklick?“ (mit der Karte, die unter dem Mauszeiger lag) oder fremd (Spiel oder anderes Addon). Wurde kurz davor das Mausrad benutzt, steht „Rad vor x,x s“ dabei. Tritt der Sprung nach Eisenschmiede wieder auf, bitte direkt danach `/bmaps switch debug` eingeben und die Zeilen schicken.
- **Richtlinien-Check:** Beides betrifft nur die Kartenanzeige. Der Wechsel nutzt `WorldMapFrame:SetMapID`, eine ungeschützte Anzeigefunktion; keine geschützten Funktionen, keine Automatisierung von Spielentscheidungen, keine Eingriffe in Blizzard-Funktionen.

## 1.26.0

- **Neu: Nach Gebietswechsel zu mir springen.** Ein Nutzerwunsch: Hast du seit dem letzten Schließen der Karte das Gebiet gewechselt, öffnet BetterMaps die Karte jetzt auf deinem aktuellen Gebiet und zentriert sie auf deine Figur, statt die alte Ansicht im alten Gebiet wiederherzustellen. Bisher stellte „Kartenansicht merken“ beim Öffnen immer genau die Ansicht vom letzten Schließen her, auch wenn du längst woanders standest.
- **Gleiches Gebiet:** Stehst du noch im selben Gebiet wie beim Schließen, bleibt alles wie bisher – die Karte öffnet mit genau der Ansicht vom Schließen. Dafür merkt sich BetterMaps beim Schließen zusätzlich, in welchem Gebiet du gerade warst.
- **Zoomstufe:** Beim Sprung nimmt die Karte die gemerkte Zoomstufe dieses Gebiets, sonst die zuletzt benutzte Zoomdichte. Ist beides noch nicht bekannt, bleibt die Standardansicht des Spiels; ist deine Position nicht bekannt, gilt der bisherige Weg (gemerkte Ansicht der Karte).
- **Bei offener Karte:** Wechselt „Karte folgt dir“ wegen eines Gebietswechsels die Karte, wird danach ebenfalls auf dich zentriert. Bisher blieb dort die alte Weltstelle in der Mitte, und lag sie außerhalb der neuen Karte, wurde gar nicht umgeschaltet. Ist „Karte folgt dir“ aus, bleibt die offene Karte, wie sie ist; der Sprung kommt dann beim nächsten Öffnen.
- **Kein Sprung** im Kampf (beim nächsten Öffnen bzw. direkt nach dem Kampf nachgeholt), in Instanzen (dort gelten die Instanzkarten), im Gamepad-Schonmodus und solange ein Höhlen-Zoom ansteht.
- **Schalter:** „Nach Gebietswechsel zu mir springen“ auf der Seite „Karte“ direkt unter „Kartenansicht merken“, standardmäßig an; `/bmaps zoom zone on|off`. Er wirkt zusammen mit „Kartenansicht merken“; ist dieser aus, öffnet das Spiel ohnehin dein Gebiet in der Standardansicht. Ausgeschaltet verhält sich alles wie in 1.25.0.
- `/bmaps zoom debug` zeigt zusätzlich den Schalter, die Spielerkarte jetzt und beim Schließen, den letzten Gebietswechsel und den letzten Sprung (beim Öffnen oder durch „Karte folgt dir“, zentriert oder nicht).

## 1.25.0

- **Wisch-Scrollen:** Alle Listen und Seiten lassen sich jetzt auch ohne Mausrad bewegen – die Seiten des Hauptfensters, die Questsuche, im Instanzfenster die Bossliste, die Beuteliste, die Questliste samt Questdetails und die Instanzauswahl sowie das Fehlerprotokoll. Linke Maustaste (oder Finger) gedrückt halten und senkrecht ziehen; der Inhalt folgt. Ein Klick nach einem Wisch (mehr als 6 Pixel Bewegung) löst keine Zeile aus, ein kurzes Tippen weiterhin schon.
- **Bossliste im Instanzfenster:** Senkrecht ziehen scrollt die Liste, waagerecht ziehen nimmt den Boss wie bisher mit auf die Karte. Während ein Boss gezogen wird, bleibt die Liste stehen.
- **Anfassbarer Scrollbalken:** Über dem schmalen Scrollbalken der Hauptfenster-Seiten liegt eine unsichtbare, 14 Pixel breite Greif-Fläche. Daumen ziehen scrollt proportional, ein Tipp auf die Spur springt dorthin; beim Darüberfahren und Ziehen wird der Daumen breiter.
- **Tastenbelegungen:** Neu unter *Tastenbelegungen → AddOns → BetterMaps*: „Nach oben scrollen“, „Nach unten scrollen“, „Seite nach oben“, „Seite nach unten“. Bewegt wird die Liste unter dem Mauszeiger, sonst die zuletzt benutzte, sonst die wichtigste sichtbare.
- **Bild↑/Bild↓:** Bei geöffnetem Hauptfenster oder Instanzfenster blättern Bild↑ und Bild↓ auch ohne Belegung seitenweise. Alle anderen Tasten laufen unverändert ans Spiel weiter, Esc schließt die Fenster wie bisher.
- **Wofür:** BetterMaps lässt sich damit per Touchscreen, Stream Deck oder Tastatur bedienen; bisher reagierten die Listen nur auf das Mausrad. Das Mausrad funktioniert unverändert, der Kartenzoom ist nicht betroffen.
- **Technik:** Die gemeinsame Bibliothek BetterScroll-1.0 (in `Libs\BetterScroll`, dieselbe wie in GuildAtlas) übernimmt Mausrad, Wischen, Greif-Fläche und Tasten. Fehlt sie, scrollt alles wie bisher mit dem Mausrad.

## 1.24.0

- **Kartenansicht direkt am Knopf:** Der runde Gelände-Knopf unten links auf der Weltkarte schaltet jetzt mit jedem Klick durch drei Ansichten: normale Karte (Blizzards Karte mit allen BetterMaps-Symbolen) · Gelände beim Hineinzoomen · nur Gelände.
- Eine kleine Legende über dem Knopf zeigt, welche Ansicht aktiv ist (weiß mit goldenem Punkt). Ein Klick auf eine Zeile der Legende wählt diese Ansicht direkt. Die Legende erscheint, solange die Maus über Knopf oder Legende ist, und für ein paar Sekunden nach jedem Klick; in der Instanzansicht bleibt sie verborgen.
- Der Tooltip des Knopfs nennt die aktive Ansicht und die, zu der der nächste Klick wechselt; das Symbol ändert sich mit der Ansicht.
- Tastenbelegung und `/bmaps terrain toggle` schalten ebenso durch die drei Ansichten.
- „Gelände immer“ bleibt in den Einstellungen wählbar; von dort führt der nächste Klick zur normalen Karte.
- Bisher schaltete der Knopf nur zwischen „Nur Gelände“ und der vorher gewählten Ansicht.

## 1.23.1

- Die Zweitkarte (Pixelstreifen und Begleitprogramm) wurde wieder entfernt.
- Der Zweitbildschirm-Modus einer Zwischenversion wurde ebenfalls entfernt.

## 1.20.0

- **Behoben: Das Vorladen der Geländekarte wirkt jetzt wirklich.** Seit 1.14.0 sollte BetterMaps die Geländekacheln nach dem Login im Hintergrund laden, damit die Karte in einem Schritt erscheint. Das ist nie passiert: Die vorgeladenen Kacheln lagen unsichtbar im Hintergrund, und das Spiel holt eine Datei erst, wenn sie tatsächlich auf dem Bildschirm gezeichnet wird. Deshalb lud die Karte beim ersten Öffnen weiterhin Reihe für Reihe.
- Jetzt lädt BetterMaps nach dem Login wirklich alle Kacheln – zuerst deinen aktuellen Kontinent (die Kacheln um dich herum zuerst), dann beide Kontinente und die Weltkarte – und fragt für jede einzelne Kachel beim Spiel nach, ob sie angekommen ist. Fertig ist das Vorladen erst, wenn alle Kacheln geladen sind.
- Der erste Login nach dem Update dauert etwas länger: Das Spiel lädt die Kacheldateien einmalig vom Server herunter, ein paar Minuten im Hintergrund, während du ganz normal weiterspielst. Danach liegen die Dateien lokal, und jedes weitere Vorladen ist in Sekunden erledigt. Ist die Karte vorgeladen, baut sie sich beim Öffnen in einem Schritt komplett auf, ohne nachladende Kacheln.
- Solange die Kacheln der gerade angezeigten Karte noch geladen werden, zeigt eine Zeile unten mittig auf der Weltkarte den Fortschritt: „Kacheln werden geladen: x/y – nur beim ersten Mal“. Sie verschwindet von selbst, sobald alles geladen ist, und erscheint nie in der Instanzansicht.
- `/bmaps vorladen debug` zeigt zusätzlich, wie viele Kacheln gerade geladen werden, wie viele fertig sind, wie viele neu angefordert werden mussten und für jeden vorgeladenen Kontinent, wie viele seiner Kacheln laut Spiel geladen sind. `/bmaps vorladen aus` hält das Vorladen sofort an; `an` nimmt es wieder auf und überspringt bereits geladene Kacheln. Es gibt keine neuen Einstellungen – die beiden Schalter „Geländekarte vorladen“ und „Geländekacheln im Speicher behalten“ bleiben, wie sie sind.

## 1.19.0

- **Neuer Knopf „Verfolgen“ an der Weltkarte:** Ein Wunsch aus der Community – „Meine Position“ musste bei jedem Öffnen der Karte neu gedrückt werden. Rechts neben „Meine Position“ sitzt jetzt ein dritter runder Knopf mit Fadenkreuz. Ist er eingeschaltet, stellt sich die Karte beim Öffnen von selbst auf deine Position, wie nach einem Klick auf „Meine Position“, und läuft danach mit dir mit, während du dich bewegst. Der Zoom bleibt dabei immer, wie er ist.
- Ziehst du die Karte mit der Maus, pausiert die Verfolgung, damit du in Ruhe schauen kannst; das Symbol wird dann halb durchsichtig. Ein Klick auf den Knopf oder auf „Meine Position“ nimmt die Verfolgung sofort wieder auf, beim nächsten Öffnen der Karte läuft sie ohnehin wieder. Ein Klick bei laufender Verfolgung schaltet sie aus. Eingeschaltet trägt der Knopf einen grünen Ring in der Farbe des Wegpunkt-Punkts.
- Blätterst du auf eine andere Karte, schaltet die Verfolgung nicht zurück; erst beim nächsten Öffnen geht es wieder zu dir. Im Kampf, im Gamepad-Schonmodus und dort, wo deine Position nicht bekannt ist, wartet sie still.
- Bei aktiver Verfolgung zoomt das Mausrad auf deine Figur statt auf den Mauszeiger, damit du in der Mitte bleibst.
- Standardmäßig aus: Wer die gemerkte Kartenansicht nutzt, findet die Karte weiter so vor, wie er sie verlassen hat. Der Zustand bleibt gespeichert.
- Neuer Schalter „Meine Position auf der Weltkarte verfolgen“ im Hauptfenster (Seite Karte, Abschnitt Kartenfenster, direkt unter dem Schalter für den Knopf „Meine Position“).
- Neue Befehle: `/bmaps standort verfolgen an|aus|umschalten` (englisch `/bmaps locate follow on|off|toggle`); `/bmaps standort debug` zeigt zusätzlich, ob die Verfolgung an ist, ob sie pausiert, wie oft sie zentriert hat und wann zuletzt.
- Neue Tastenbelegung „Meine Position auf der Karte verfolgen (an/aus)“ (Tastaturbelegung → AddOns → BetterMaps, standardmäßig ohne Taste).

## 1.18.0

- **Neue Seite „Kartensymbole“:** Alles, was BetterMaps auf die Weltkarte, die Minikarte und in die Instanzansicht zeichnet, kannst du jetzt an einem Ort einzeln ein- und ausschalten. Die Seite steht im Hauptfenster direkt unter „Karte“ und ist in drei Abschnitte gegliedert: auf der Weltkarte (Flugpunkte, Flugpunkte der anderen Fraktion, Instanzeingänge, Schiffe/Zeppeline/Tram, Geistheiler, Questgeber, Zonenübergangs-Pfeile, Wegpunkt, Laufweg, Zonennamen, Levelbereiche, Teilgebiete, Zonenumrisse, Höhlen-Beschriftungen, Abdunkeln unerforschter Gebiete), auf der Minikarte (Wegpunkt, Laufweg) und in der Instanzansicht (Boss-Symbole, Raum-Hervorhebung). Es sind dieselben Schalter wie auf ihren bisherigen Seiten – was du hier änderst, gilt auch dort.
- Die Knöpfe „Alle an“, „Alle aus“ und „Standard“ schalten alle Symbole auf einmal ein, aus oder auf die Grundeinstellung zurück. Größen und Feineinstellungen bleiben auf ihren Seiten. Die Kartenmarkierung des Spiels, das Symbol der Quest-Suche und das Instanzfenster sind nicht betroffen.
- **Neuer Schalter „Wegpunkt auf der Weltkarte (grüner Punkt)“** (Seite Wegpunkte, Standard an): Ein Wunsch aus der Community – der grüne Wegpunkt-Punkt überlagerte sich mit den Symbolen von Quest-Helfern und anderen Wegpunkt-Addons. Ist der Schalter aus, zeichnet BetterMaps den Punkt nicht mehr auf die Weltkarte. Pfeil, Minikarten-Punkt, Laufweg, das Teilen und die Kartenmarkierung des Spiels funktionieren weiter.
- **Zwei neue Schalter für die Instanzansicht in der Weltkarte** (Seite Instanzen, Standard an): „Boss-Symbole in der Instanzansicht“ und „Aktuellen Raum hervorheben“. Kopfzeile, Bossliste und Etagenknöpfe bleiben immer sichtbar.
- Neuer Befehl: `/bmaps symbole` öffnet die Seite, `/bmaps symbole an|aus|standard` schaltet alle Kartensymbole auf einmal und bestätigt es im Chat (englisch `/bmaps symbols on|off|default`, auch `/bmaps icons`).
- **Behoben: Die Seitenleiste des Hauptfensters zeigt wieder ihre Symbole.** Bisher stand dort neben jeder Seite nur ein Fragezeichen, weil der Pfad zu den Symbolen falsch geschrieben war. Jetzt erscheinen die vorgesehenen Symbole.

## 1.17.2

- **Verträglich mit Naowh Forever (Kartenfenster):** Mit Naowh Forever sprang das Kartenfenster bei jedem Öffnen mit M an eine andere Stelle und wechselte seine Größe. Ursache: Beide Addons setzten die Größe des Kartenfensters, jedes nach seinen eigenen Werten, und Naowh Forever merkte sich die verrutschte Lage als neue Ausgangsposition. Jetzt gilt: Ist Naowh Forevers QoL-Modul an, verwaltet dessen „Map Window“ Größe und Position des Kartenfensters, und BetterMaps hält sich zurück. Der Größen-Griff von BetterMaps wird dann ausgeblendet, du bekommst beim ersten Öffnen der Karte einmal einen Hinweis im Chat, und `/bmaps scale` sowie das Hauptfenster (Seite Karte) zeigen an, wer die Größe gerade verwaltet. Deine in BetterMaps gespeicherte Größe bleibt erhalten: Sobald Naowh Forevers QoL-Modul aus ist, übernimmt BetterMaps sie wieder.

## 1.17.1

- **Verträglich mit Naowh Forever:** Setzt Naowh Forever (Waypoint Pin, Reisen/Journeys, Routen) einen Wegpunkt, übernimmt BetterMaps ihn nicht mehr als eigenen und löscht ihn nie – weder bei der Ankunft noch beim Login. Damit ist die Schleife weg, in der der fremde Wegpunkt immer wieder auf der Karte auftauchte. Setzt du selbst ausdrücklich einen BetterMaps-Wegpunkt, ersetzt er den von Naowh Forever; dazu kommt einmal ein Hinweis im Chat.
- **Neuer Schalter „Spiel-Wegpunkt mitsetzen“** (Seite Wegpunkte, Standard an): Ist er aus, setzt BetterMaps die Kartenmarkierung des Spiels nicht mehr. Dein Pin, der Pfeil, der Minikarten-Punkt, das Teilen und der Laufweg funktionieren weiter. Beim Ausschalten wird ein von BetterMaps gesetzter Spiel-Wegpunkt einmal entfernt, beim Einschalten wird dein Wegpunkt wieder ins Spiel gesetzt.
- **Neuer Dialog „Wegpunkt-System“:** Ist Naowh Forever mit Wegpunkt-Funktion geladen, fragt BetterMaps 10 Sekunden nach dem Login (nie im Kampf), ob du BetterMaps oder Naowh Forever für Wegpunkte nutzen willst. „BetterMaps“ lässt BetterMaps den Spiel-Wegpunkt setzen und nennt dir den Weg, Naowhs Waypoint Pin und die Journeys-Kartenroute auszuschalten (BetterMaps ändert keine fremden Einstellungen). „Naowh Forever“ schaltet „Spiel-Wegpunkt mitsetzen“ und „Markierungen der Gruppe übernehmen“ aus; deine BetterMaps-Wegpunkte bleiben als Pin, Pfeil und Laufweg. „Später fragen“ speichert nichts. Die Wahl gilt für alle Charaktere.
- Neue Befehle: `/bmaps wegpunkt spiel an|aus` (englisch `/bmaps waypoint game on|off`) und `/bmaps wegpunkt wahl` (englisch `/bmaps waypoint choose`) öffnet den Dialog erneut; im Hauptfenster gibt es dafür den Knopf „Wegpunkt-System wählen“. `/bmaps wegpunkt debug` zeigt zusätzlich den Schalter, ob der Spiel-Wegpunkt von BetterMaps stammt, den fremden Besitzer, ob Naowhs Waypoint Pin aktiv ist, die gespeicherte Wahl und die letzte abgelehnte Übernahme.
- Laufwege führen jetzt auch durch Gebäude, Tore und Tunnel: Winterquell, Teufelswald und die Mondlichtung sind über die Holzschlundfeste wieder mit dem restlichen Kalimdor verbunden, Sturmwind über sein Stadttor mit dem Wald von Elwynn. Wege bevorzugen weiterhin Straßen und offenes Gelände.

## 1.17.0

- **Neu: Laufweg zum Ziel.** Eine rote Punktspur führt von deinem Standort zu deinem Wegpunkt – oder, wenn keiner gesetzt ist, zur Kartenmarkierung des Spiels, zum Ziel der Quest-Suche oder zur verfolgten Quest. Der Weg folgt Straßen und Gelände aus den Spieldaten deines eigenen Clients und macht Umwege um Wasser, Steilhänge und unpassierbare Stellen, statt einfach geradeaus zu zeigen. Er erscheint auf der Weltkarte und auf der Minikarte, wird kürzer, während du läufst, und wird neu berechnet, wenn du vom Weg abkommst. Solange ein langer Weg noch berechnet wird (das kann ein paar Sekunden dauern) oder für eine Gegend keine Daten vorliegen, zeigt eine dünnere, dunklere gerade Linie die Richtung. Gezeichnet wird nur, wenn das Ziel auf demselben Kontinent liegt. Es werden keine fremden Daten verwendet.
- Neue Einstellungen auf der Seite Wegpunkte im Abschnitt Laufweg: „Laufweg zum Ziel“ (an), „Laufweg auf der Minikarte“ (an) und „Größe der Laufweg-Punkte“ (50–200 %).
- Neue Befehle: `/bmaps route an|aus|umschalten`, `/bmaps route minimap an|aus`, `/bmaps route groesse 50-200`, `/bmaps route neu` (Weg neu berechnen) und `/bmaps route debug` (Ziel, Berechnung, Weglänge, gezeichnete Punkte); englisch `route on|off|toggle|minimap|size|replan|debug`.
- **Neuer Karten-Zoom: stufenlos, flüssig und ohne Zurückspringen.** BetterMaps übernimmt jetzt selbst das Mausrad über der Weltkarte. Jeder Radschritt zoomt ein Stück weiter – nicht mehr in festen Stufen – und genau auf die Stelle unter dem Mauszeiger: Der Punkt, auf den du zeigst, bleibt beim Zoomen unter dem Zeiger. Die Karte gleitet weich zur neuen Größe; schnelle Radschritte hintereinander addieren sich.
- **Behoben: Die Karte prallt nicht mehr ab.** Der Zoom sprang an der äußersten Stufe eine Stufe zurück und beim Hineinzoomen in die Geländeansicht wieder hoch. Ursache war, dass BetterMaps deinen Rad-Zoom für einen Rücksetzer des Spiels hielt und die alte Ansicht zurückschrieb. Diese Erkennung gibt es nicht mehr: BetterMaps weiß jetzt immer, welche Ansicht es selbst eingestellt hat, und schreibt nur noch zurück, wenn das Spiel die Karte ohne Kartenwechsel auf die kleinste Zoomstufe in die Mitte zurücksetzt (z. B. beim Vergrößern des Kartenfensters) – höchstens einmal.
- **Neue Einstellungen** auf der Seite Karte im Abschnitt Karten-Zoom: „Mausrad-Zoom durch BetterMaps“ (an; aus = das Spiel zoomt wie bisher in festen Stufen), „Zoomtempo“ (fein, normal, schnell) und „Zoom-Animation“ (an; aus = jeder Radschritt springt sofort).
- Neue Befehle: `/bmaps zoom rad an|aus`, `/bmaps zoom tempo 1|2|3` und `/bmaps zoom animation an|aus` (englisch: `wheel on|off`, `speed 1|2|3`). `/bmaps zoom debug` zeigt jetzt, ob der Mausrad-Zoom aktiv ist, wie viele Radschritte angekommen sind, den letzten Radschritt (Richtung, Zeigerstelle, Ziel), aktuelle und Ziel-Zoomstufe, die bekannte Ansicht, aufgehobene Rücksetzer des Spiels und übernommene fremde Änderungen (z. B. Ziehen).
- Ziehen der Karte, „Kartenansicht merken“, die Ansicht beim Schließen, „Meine Position“, der Höhlen-Zoom und das automatische Umschalten funktionieren wie bisher. Gemerkt wird erst, wenn der Zoom zur Ruhe gekommen ist – schließt du die Karte mitten im Zoom, wird die Zielansicht gemerkt.
- Im Gamepad-Schonmodus bleibt das Mausrad beim Spiel.

## 1.16.4

- **Behoben: Der Mausrad-Zoom federt nicht mehr zurück.** „Kartenansicht merken“ konnte deinen eigenen Rad-Zoom rückgängig machen: Lief der Zoom in einem einzigen Bild durch (z. B. bei einem kurzen Ruckler, während die Geländekacheln laden – genau beim Hineinzoomen in die Geländeansicht) oder direkt nach einer wiederhergestellten Ansicht, hielt BetterMaps den Sprung für einen Rücksetzer des Spiels und schrieb den alten Zoom zurück – die Karte prallte an der äußersten oder innersten Zoomstufe ab. Rad- und Klick-Zooms werden jetzt am Zoomziel des Spiels erkannt und haben 1,5 Sekunden lang immer Vorrang; nichts wird zurückgeschrieben.
- Während eine Zoom-Animation noch läuft, wird keine Ansicht gemerkt – gemerkte Ansichten liegen dadurch immer genau auf einer Zoomstufe.
- Die feinen Zusatzstufen werden vor dem Wiederherstellen einer Ansicht erneut angehängt, damit eine Wiederherstellung direkt nach einem Kartenwechsel nicht mehr auf der Standard-Höchststufe des Spiels hängen bleibt.
- `/bmaps zoom debug` zeigt jetzt deinen letzten Rad-/Klick-Zoom und die letzten Eingriffe von BetterMaps (Art, Karte, Zoom, Position, Alter) – hilfreich, falls die Karte trotzdem springt.

## 1.16.3

- **Behoben: „Minimap-Knopf anzeigen“ aus blendet den Knopf jetzt zuverlässig aus**, auch wenn andere Addons (Minimap-Knopf-Sammler, Leisten, Datenbroker-Anzeigen) Knöpfe wieder einblenden.
- Bei ausgeschaltetem Schalter legt BetterMaps den Minimap-Knopf beim Login gar nicht mehr an. Deine Datenbroker-Anzeige (Titan Panel, Bazooka, ChocolateBar u. ä.) funktioniert weiterhin wie gewohnt.
- Neuer Befehl `/bmaps minimap debug` zeigt den Zustand des Minimap-Knopfs in einer Zeile (Schalter, ausgeblendet, gezeigt, sichtbar, Eltern-Frame, geparkt, LibDBIcon-Version, Datenobjekt) – hilfreich, falls ein anderes Addon den Knopf trotzdem zeigt.

## 1.16.2

- **Flugzeiten-Leiste – sieh, wie lange dein Flug noch dauert:** Fliegst du von Flugpunkt zu Flugpunkt, zeigt eine Leiste unter der Minimap links das Ziel und rechts die Restzeit; sie füllt sich während des Flugs. Dauert der Flug länger als erwartet, wird die Leiste orange und zeigt die Überzeit (z. B. „+0:20“). Bei der Landung zeigt sie kurz „Angekommen“.
- **Flugzeiten für alle Strecken beider Fraktionen** werden aus den Flugpfaddaten des Clients berechnet (Pfadlänge ÷ Fluggeschwindigkeit, Zwischenstopps berücksichtigt) und mit deinen eigenen Flügen automatisch kalibriert; gemessene Zeiten haben Vorrang. Die Leiste zählt deshalb schon beim ersten Flug auf fast jeder Strecke herunter; wo keine Pfaddaten vorliegen, zählt sie die verstrichene Zeit („lernt“) und lernt die Strecke.
- **Deine eigenen Flüge werden mitgemessen:** Wiederholte Flüge verfeinern die Zeit einer Strecke (Mittel aus bis zu fünf Flügen); weicht ein Flug um mehr als 15 % ab, ersetzt die neue Zeit die alte. Gezählt wird nur ein vollständiger Flug vom Flugmeister zu einem Flugpunkt (nicht nach einem Ladebildschirm oder einem Login während des Flugs). Es werden keine Zeiten aus anderen Addons übernommen.
- Das Ziel stammt aus deinem Klick auf der Flugkarte und wird durch den Flugpunkt bestätigt, an dem du landest; weichen beide ab (z. B. nach einer vorzeitigen Landung), gilt der Landepunkt.
- **Vielflieger-Perk:** Hat dein Charakter den Perk (Flüge 20 % schneller), berücksichtigt BetterMaps das – gespeichert wird in Normaltempo, angezeigt entsprechend kürzer.
- **Verschiebbar:** Die Leiste lässt sich an jede Stelle ziehen und merkt sich die Position. Fixieren per Schalter oder `/bmaps flugzeit sperren`. Standardmäßig sitzt sie unter der Minimap; „Leiste unter die Minimap“ im Hauptfenster oder `/bmaps flugzeit zurücksetzen` holt sie dorthin zurück.
- Mit der Maus über der Leiste siehst du Start und Ziel, erwartete Dauer, verstrichene Zeit, Zwischenstopps, die Herkunft der Zeit (gelernt n× oder berechnet aus Flugpfaden) und ob der Vielflieger-Perk aktiv ist.
- Schalter „Flugzeiten-Leiste“ (an), „Flugzeiten-Leiste fixieren“ (aus) und „Hinweis, wenn eine Flugzeit gelernt wurde“ (an) auf der Seite Karte im Abschnitt Flugpunkte, dazu die Knöpfe „Flugzeit-Leiste zeigen“ (20 Sekunden Vorschau zum Ausrichten) und „Leiste unter die Minimap“. `/bmaps flugzeit an|aus|umschalten`, `sperren [an|aus]`, `zurücksetzen`, `vorschau`, `liste` (gelernte Strecken ab dem letzten Flugmeister), `löschen` (fragt erst nach, `löschen ja` löscht die gelernten Zeiten), `kalibrierung` (Kalibrierfaktor und aus wie vielen Flügen er stammt; `kalibrierung zurücksetzen` setzt ihn zurück) und `debug` (Etappen des letzten Flugs mit Länge, Tempo, Kalibrierung und Wartezeiten; Alias `flighttime`). Bei ausgeschalteter Leiste werden die Flugzeiten trotzdem gemessen.

## 1.15.0

- **Unerforschte Gebiete werden auf Zonenkarten abgedunkelt** – auf einen Blick siehst du, wo du noch nicht warst. Auf der Geländekarte liegen die unerforschten Gebiete in ihrer genauen Form leicht dunkler; auf der normalen Weltkarte werden sie aufgedeckt und abgedunkelt gezeichnet, statt leer zu bleiben. Sobald du ein Gebiet erkundest, wird es sofort normal dargestellt.
- Die Gebietsformen stammen aus den Spieldaten deines Clients (Build 1.60.1.70338, 84 Kartenbilder mit 1073 Flächen). Nur auf Zonenkarten, nicht auf Kontinent-, Welt- oder Instanzkarten; in der Dungeon-Ansicht und im Gamepad-Schonmodus ruht die Funktion. Beschriftungen, Höhlenkarten und alle Kartensymbole liegen weiter darüber.
- Deckt Leatrix Maps oder MapUtils die Karte bereits auf, zeichnet BetterMaps auf der Blizzard-Karte nichts zusätzlich; auf der Geländekarte wird trotzdem abgedunkelt.
- Schalter „Unerforschte Gebiete abdunkeln“ (standardmäßig an) und Regler „Stärke der Abdunkelung“ (10–80 %, Standard 35 %) auf der Seite Karte (Abschnitt Gelände). `/bmaps unerforscht an|aus|umschalten`, `/bmaps unerforscht stärke <10-80>` (Alias `unexplored`), `/bmaps unerforscht debug` zeigt Karte, Kartenbild, Ebene, Zahl der erforschten und unerforschten Flächen, Texturen und Darstellung. `/bmaps mapdebug` hat eine eigene Zeile, `/bmaps perf` misst es als „explore“.

## 1.14.0

- **Sofortkarte: Die Geländekarte steht, sobald du die Karte öffnest** – bisher wurden die Geländekacheln erst beim Öffnen der Karte angefordert und erschienen dann Kachel für Kachel, während das Spiel sie von der Platte nachlud. BetterMaps lädt die Geländekacheln jetzt im Hintergrund, wenige je Bild: 2 Sekunden nach dem Einloggen oder einem Ladebildschirm beginnt es mit dem Kontinent, auf dem du stehst (die nächsten Kacheln zuerst), danach folgt der andere Kontinent; in einem Dungeon mit Geländekacheln zuerst diese Instanz. Beim Öffnen der Karte werden alle Kacheln, die schon im Speicher sind, in einem Schritt gesetzt und sofort voll deckend gezeigt, ohne Einblenden.
- **Kacheln bleiben im Speicher:** Einmal geladene Kacheln werden beim Wechsel von Zone oder Kontinent nicht mehr an andere Karten weitergegeben, auch der Rückweg steht deshalb sofort (bis 2600 Kacheln; darüber werden freie Kacheln wie bisher wiederverwendet). Küstenmasken bleiben an ihren Kacheln.
- Das Vorladen startet nie im Kampf (es wartet und macht danach weiter), nimmt bei offener Karte nur 10 Kacheln je Bild und ruht im Gamepad-Schonmodus.
- Schalter „Geländekarte vorladen“ und „Geländekacheln im Speicher behalten“ auf der Seite Karte (Abschnitt Gelände), beide standardmäßig an; mit dem zweiten aus gilt das alte Verhalten. `/bmaps vorladen an|aus|umschalten|jetzt` (Alias `preload`), `/bmaps vorladen debug` zeigt Warteschlange, Zahl der Texturen, wie viele davon das Spiel als geladen meldet, und Treffer/Fehlschläge des Speichers seit dem Login. `/bmaps mapdebug` hat eine eigene Zeile, `/bmaps perf` misst es als „preload“.

## 1.13.0

- **Behoben: „Meine Position“ zentriert die Karte jetzt wirklich auf dich** – Blizzards `InstantPanAndZoom` verrechnete das Ziel mit der aktuellen Blickmitte, solange das Seitenverhältnis der Skalen nicht ausdrücklich ignoriert wird. Bei gleicher Zoomstufe bewirkte der Knopf deshalb nichts, und die gemerkte Ansicht landete beim Öffnen nur ungefähr. BetterMaps übergibt jetzt Blizzards Schalter `ignoreScaleRatio`; Standort, wiederhergestellte Ansicht und Höhlen-Zoom sitzen damit exakt.
- **„Meine Position“ sagt jetzt, warum es nicht geht:** im Gamepad-Schonmodus, wenn das Zentrieren fehlschlägt oder wenn sich die Weltkarte nicht öffnen lässt. `/bmaps standort` (Alias `locate`) und die Tastenbelegung „Karte auf meine Position“ öffnen die geschlossene Karte jetzt auf deiner Zone und zentrieren sie sofort. `/bmaps standort debug` zeigt einen noch offenen Zentrier-Auftrag.
- **Die Ansicht beim Schließen wird je Charakter gemerkt:** Ein anderer Charakter öffnet die Karte nicht mehr dort, wo dein anderer Charakter sie verlassen hat. Der alte kontoweite Eintrag wird einmalig verworfen; Einträge anderer Charaktere, die älter als 7 Tage sind, werden entfernt. `/bmaps zoom debug` zeigt den Charakter und wie viele Charaktere gespeichert sind.
- **Behoben: Die Karte von Dun Morogh meldete fast überall „Eisenschmiede“** – in den Spieldaten hat die Eisenschmiede-Hervorhebung in Dun Morogh ein leeres Trefferrechteck und eine große Textur, sodass weite Teile der Zone als Eisenschmiede galten und ein Klick die Stadtkarte öffnete. BetterMaps prüft die Unterkarte unter der Maus jetzt gegen die echte Stadtfläche: Außerhalb zeigt die Zonen-Info Dun Morogh, und ein Klick, der nach Eisenschmiede wechselt, wird sofort zurückgenommen – deine Ansicht bleibt. Für Unterstadt in Tirisfal gilt dasselbe. Nicht im Kampf und nicht im Gamepad-Schonmodus; die gelbe Hervorhebung des Spiels selbst bleibt unverändert. `/bmaps switch debug` zählt die zurückgewiesenen Kartenlinks.
- **Spielerpfeil auf der Weltkarte – Größe und Farbe:** Deinen eigenen Pfeil auf der Weltkarte kannst du jetzt vergrößern (100–300 %) und umfärben (Weiß, Gelb, Orange, Rot, Grün, Cyan, Pink), damit du ihn auf hineingezoomten Karten leicht findest; „Standard“ lässt den Pfeil des Spiels. Regler „Spielerpfeil – Größe (%)“ und Farbwahl „Spielerpfeil – Farbe“ auf der Seite Karte (Abschnitt Kartenfenster); `/bmaps spielerpfeil` (Alias `playerarrow`) mit `größe 100-300`, `farbe <name>`, `reset` und `debug`. Im Gamepad-Schonmodus ohne Wirkung.
- **Data-Broker-Anzeige (Bazooka, Titan Panel, ChocolateBar …):** Der BetterMaps-Broker kann jetzt Zone, Unterzone und Koordinaten zeigen (z. B. „Wald von Elwynn · Goldhain · 54.3, 50.7“), zweimal pro Sekunde aktualisiert; der Tooltip des Minimap-Knopfs zeigt dieselbe Zeile. Schalter „Broker: Zone“, „Broker: Unterzone“ und „Broker: Koordinaten“ auf der Seite Einstellungen unter Minimap-Knopf (alle standardmäßig aus); `/bmaps broker zone|unterzone|koordinaten an|aus|umschalten` und `/bmaps broker debug`. Wo das Spiel keine Position liefert (Dungeons, Gamepad-Schonmodus), zeigen die Koordinaten „–“.

## 1.12.1

- **Behoben: Beim Schließen der Karte mit der Taste M ging die gemerkte Ansicht verloren** – das Spiel setzt die Karte beim Schließen über die Taste zurück (ganz herausgezoomt, Mitte), bevor BetterMaps die Ansicht speichert; per Escape passierte das nicht. BetterMaps erkennt diesen Rücksetzer jetzt und speichert die letzte echte Ansicht. `/bmaps zoom debug` zählt die abgefangenen Rücksetzer.

## 1.12.0

- **Neuer Knopf „Meine Position“ an der Weltkarte:** Unten links, rechts neben dem runden Gelände-Knopf, sitzt jetzt ein zweiter runder Knopf mit dem Spielerpfeil. Ein Klick führt die Karte auf deine aktuelle Position: Stehst du auf der gezeigten Karte, wird sie auf dich zentriert; sonst wechselt sie auf die Karte, auf der du stehst, und zentriert dort. Hast du hineingezoomt, bleibt der Zoom (beim Kartenwechsel mit derselben Zoomdichte); bist du ganz herausgezoomt, nimmt BetterMaps die gemerkte Zoomdichte oder eine mittlere Stufe. Setzt das Spiel den Zoom nach dem Kartenwechsel zurück, stellt BetterMaps die Ansicht sofort wieder her; „Karte folgt dir“ schaltet danach nicht dagegen.
- Im Kampf erscheint nur ein Hinweis, im Gamepad-Schonmodus passiert nichts; ist deine Position nicht bekannt, sagt BetterMaps das. In Instanzen wechselt der Knopf nur die Karte. In der Dungeon-Ansicht ist er wie der Gelände-Knopf ausgeblendet.
- Schalter „Knopf „Meine Position“ an der Weltkarte“ auf der Seite Karte (standardmäßig an), `/bmaps standort` (Alias `locate`) zum Zentrieren, `/bmaps standort an|aus|umschalten` und `/bmaps standort debug`; Tastenbelegung „Karte auf meine Position“ (Tastaturbelegung → AddOns → BetterMaps, standardmäßig ohne Taste).

## 1.11.0

- **Instanzkarten mit den Kartenbildern aus dem ForeverDungeonJournal:** Mit freundlicher Übernahme aus dem Addon ForeverDungeonJournal von Exehn zeigen Weltkarte und Instanzfenster jetzt dessen gezeichnete Karten für die Forever-Dungeons, für die es keine Blizzard-Karte gibt – Halle der Thanen, Ruinen von Lordaeron, Dalaran (Etage 1 Unterstadt, Etage 2 Stadt, mit Etagen-Knöpfen) und Ausgrabungsstätte: Sumpfland – statt des Grundrisses aus den Innenraum-Kacheln. Die Bilder sind auf den Grundriss eingepasst, Bosse, dein Raum und die Gruppe stehen an derselben Stelle wie bisher; wo die Einpassung unsicher ist (Ausgrabungsstätte), zeigt die Karte nur das Bild ohne Boss- und Raummarken.
- **Flicken auf Blizzards Dungeonkarten:** Auf den Karten von Gnomeregan, Kral von Razorfen, Scharlachrotem Kloster (Friedhof), Ragefireabgrund, Todesminen, Höhlen des Wehklagens, Burg Shadowfang, Verlies von Stormwind und Blackfathom-Tiefe decken kleine Flicken die aufgedruckten Totenköpfe und Titelbanner ab, die nicht zu den Boss-Symbolen passen. Sie liegen über den Kacheln und unter allen Symbolen.
- Übernommen sind ausschließlich die Kartenbilder (44 Dateien unter `JournalMaps\`) – keine Bosse, Positionen, Eingänge, Etagenübergänge, Quests, Beute oder Texte.
- Schalter „Kartenbilder aus dem Dungeon-Journal“ auf der Seite Instanzen (standardmäßig an) oder `/bmaps dungeon journal an|aus`; aus = alles wie bisher. `/bmaps dungeon debug` nennt, ob Journal-Bilder aktiv sind (Quelle, Etage, Zahl der Flicken, Einpassungswert). Lässt sich ein Bild nicht laden, erscheint wie bisher der Grundriss mit dem Hinweis „Kartenbild nicht ladbar – Grundriss“.

## 1.10.0

- **Kartenansicht merken – die Karte springt nicht mehr zu dir zurück:** Öffnest du die Weltkarte, zeigt sie genau die Karte, den Zoom und den Ausschnitt, die du beim Schließen hattest – auch wenn du inzwischen in einem anderen Gebiet stehst; „Karte folgt dir“ schaltet beim Öffnen dann nicht auf deine Zone um. Wechselst du bei offener Karte die Zone, schaltet die Karte nur um, wenn die Mitte deiner Ansicht auch auf der neuen Karte liegt: Zoom und dieselbe Stelle der Welt bleiben erhalten, auf deine Position wird nie mehr zentriert; liegt die Mitte außerhalb, bleibt die Karte, wie sie ist. Setzt das Spiel den Zoom nach einem Zonen- oder Gebietswechsel zurück, erkennt BetterMaps das und stellt die Ansicht sofort wieder her. Im Kampf, im Gamepad-Modus, in Instanzen und nach mehr als 7 Tagen gilt das alte Verhalten. `/bmaps zoom debug` zeigt die Ansicht beim Schließen, Zoomdichte und Rücksetzer, `/bmaps switch debug` die übersprungenen Umschaltungen; `/bmaps zoom keep clear` löscht auch die Ansicht beim Schließen.
- **Eisenschmiede in der Geländekarte:** Das Innere der Stadt ist jetzt fest in die Geländekacheln hineingerendert – wie Sturmwind –, in Dun Morogh ebenso wie auf der Stadtkarte. Eisenschmiede ist keine eigene Höhlenkarte mehr (keine Viertelnamen-Einblendung, kein automatischer Zoom beim Betreten); Unterstadt bleibt wie bisher. Vier Kacheln mit doppelter Auflösung unter `Tiles\`.
- **Daten für Patch 1.60.1.70338:** Alle Spieldaten neu ausgelesen; Gelände, Höhlen, Übergänge, Zonen, Flugpunkte und Instanzen sind unverändert. Küstenmasken überarbeitet (48 Masken, drei reine Meerkacheln am Ostrand Kalimdors entfallen); die Bosse der Höhlen des Wehklagens haben jetzt Modelle.

## 1.9.9

- **Dungeon-Quests nur noch auf Wunsch – Suche mit X und Stern:** Die Quest-Marker („!“/„?“) im Instanzfenster und die Instanz-Questgeber auf der Zonenkarte sind jetzt standardmäßig aus (beim Update einmalig ausgeschaltet; Schalter „Quest-Marker in der Instanzkarte“ und „Instanz-Questgeber auf der Zonenkarte“ auf der Seite Instanzen). Stattdessen suchst du gezielt: Suchfeld oben im Quest-Bereich des Instanzfensters (mit Knopf „Zeigen“ je Quest), Feld „Quest suchen“ auf der Seite Instanzen oder `/bmaps quests find <Text>` (mehrere Treffer: `/bmaps quests show <Nr>`). „Zeigen“ öffnet die Weltkarte und markiert den NPC mit einem roten **X** – draußen an seinen Koordinaten, im selben Dungeon im Raum des NPC auf der Instanzkarte. Stehst du im X, pulsiert es gelb; ein Klick darauf visiert den NPC an und markiert ihn mit einem **Stern** (im Schlachtzug nur als Leiter oder Assistent). Im Kampf öffnet sich die Karte erst danach und das X ist nicht anklickbar. Das X verschwindet, wenn die Quest angenommen bzw. abgegeben ist, mit „X entfernen“ oder `/bmaps quests clear-x`.
- **Boss-Symbole in der Weltkarte:** Die Symbole hängen jetzt an der Instanzkarte selbst und werden bei jedem Aufbau dorthin zurückgeholt, damit ihre Bildschirmgröße in jeder Zoomstufe dem Regler „Boss-Symbole in der Weltkarte – Größe“ entspricht. Der Fensterregler heißt jetzt „Boss-Symbole im Instanzfenster – Größe“, damit die beiden nicht verwechselt werden. `/bmaps dungeon debug` zeigt eine neue Zeile „Marker“ (Elternteil, Größe, Skala, Bildschirmgröße, Einstellung und die Zahl sichtbarer Blizzard-Boss-Pins).

## 1.9.8

- **Instanzkarte nie mehr schwarz:** Lädt der Client eine Kachel der Dungeonkarte über ihre Datei-Nummer nicht (so in den Ruinen von Lordaeron gesehen), versucht BetterMaps sie jetzt zuerst über ihren Dateinamen (`Interface\WorldMap\…`) und erst danach über die Datei-Nummer. Fehlt danach immer noch mehr als die Hälfte der Kacheln einer Etage, zeigt die Weltkarte – und ebenso das Instanzfenster – automatisch den Grundriss aus den Innenraum-Kacheln, mit dem Hinweis „Kartenbild nicht ladbar – Grundriss“ oben. Beim nächsten Betreten wird das Kartenbild erneut versucht. Der Untergrund der Instanzkarte ist etwas heller, damit eine leere Karte nicht wie ein schwarzer Bildschirm aussieht. `/bmaps dungeon debug` nennt je Etage den Ladeweg von Kachel 1 und die Zahl fehlgeschlagener Kacheln.
- **Kartenansicht merken wieder zuverlässig:** Nach dem Wiederherstellen der gemerkten Ansicht prüft BetterMaps nach 0,2 und 0,6 Sekunden nach, ob das Spiel den Zoom gleich wieder zurückgesetzt hat, und stellt ihn dann erneut her (höchstens dreimal). Hast du inzwischen selbst gezoomt oder gezogen, bleibt deine Wahl. Das gilt beim Öffnen und bei jedem Kartenwechsel. Der Rücksprung des Spiels wird nicht mehr als deine Wahl gespeichert. `/bmaps zoom debug` zeigt die gemerkten Karten und das Ergebnis der Nachkontrolle.
- **Namen auf der Geländekarte werden beim Hineinzoomen kleiner:** Zonen-, Städte-, Orts- und Stufennamen skalieren jetzt mit dem Zoom mit – ganz hineingezoomt sind sie standardmäßig halb so groß wie ganz herausgezoomt. Neuer Regler „Namen beim Hineinzoomen verkleinern (%)“ im Abschnitt Gelände unter den Größenreglern (0–80 %, Standard 50; 0 = wie bisher immer gleich groß) oder `/bmaps labels zoom 0–80`.

## 1.9.7

- **Karte lässt sich über der Instanzkarte wieder ziehen:** Die Instanzkarte in der Weltkarte nimmt keine Maus mehr an, Ziehen und Zoomen (Mausrad) gehen überall auf ihr, auch über den Boss-Symbolen.
- **Boss-Symbole zeigen nur noch den Tooltip:** Name, „Boss x von y“ und Quelle der Position. Ein Klick öffnet das Instanzfenster nicht mehr (es erschien aus der Weltkarte heraus schwarz); das Fenster mit der Beute gibt es weiter über `/bmaps dungeon`.
- **Boss-Symbole in der Weltkarte kleiner und einstellbar:** eigene Größe, unabhängig vom Instanzfenster – Regler „Boss-Symbole in der Weltkarte – Größe“ auf der Seite Instanzen direkt unter „Instanzkarte in der Weltkarte zeigen“ (10–40, Standard 18) oder `/bmaps dungeon map größe 10–40`. Rangnummer und Name wachsen mit; die Änderung wirkt sofort, ohne die Karte neu aufzubauen.
- `/bmaps dungeon debug` zeigt drei Zeilen mehr (Maus, Sichtbarkeit der Instanzkarte, erste Kartenkachel), um einer schwarzen Instanzkarte auf die Spur zu kommen.

## 1.9.6

- **Instanzkarte in der Weltkarte:** Öffnest du in einem Dungeon oder Schlachtzug die Weltkarte (M), zeigt sie jetzt die Instanzkarte statt der Zonenkarte der Umgebung – mit den Bossen. Der Client selbst kennt für keine Instanz eine Weltkarten-Karte, deshalb legt BetterMaps die Karte auf die Kartenfläche: für 28 Instanzen Blizzards gezeichnete Dungeonkarte (die aktuelle Etage), für die übrigen – darunter die neuen Forever-Dungeons – einen Grundriss aus den Innenraum-Kacheln der Spieldaten. Keine fremden Datenbanken, alles aus den Spieldateien.
- **Etagen:** Bei Karten mit mehreren Etagen erscheinen unten links kleine runde Knöpfe mit der Etagennummer, die gezeigte Etage ist golden hervorgehoben. Die Etage folgt deinem Raum, wo die Daten oder die Bosse verraten, auf welcher Etage er liegt; eine von Hand gewählte Etage bleibt, bis du in einen Raum mit anderer Etage gehst, und wird für den Raum gemerkt.
- **Bosse:** Boss-Symbole wie im Instanzfenster (Porträt, Nummer), Tooltip mit Name, „Boss x von y“ und Quelle der Position; ein Klick öffnet das Instanzfenster mit der Beute des Bosses (seit 1.9.7 nur Tooltip). Bosse ohne bekannte Position stehen oben rechts in einer kleinen Liste. Oben links stehen Instanzname und „Raum: …“; im Grundriss ist der aktuelle Raum dezent markiert. Der Kartenausschnitt wird dabei nie verändert.
- Solange die Instanzkarte zu sehen ist, sind Gelände, Beschriftung, Grenzen, Höhlenkarten, Kartenpunkte, Übergangspfeile, Wegpunkt-Pin und Zonen-Info ausgeblendet; beim Verlassen der Instanz kommt alles zurück. Wählst du im Dungeon eine andere Karte (z. B. den Kontinent), erscheint sie ganz normal; zurück auf der eigenen Zonenkarte ist die Instanzkarte wieder da.
- Schalter „Instanzkarte in der Weltkarte zeigen“ auf der Seite Instanzen (standardmäßig an) oder `/bmaps dungeon map an|aus|umschalten`; `/bmaps dungeon debug` und `/bmaps mapdebug` zeigen den Zustand. Nicht im Gamepad-Modus.
- **„Instanzkarte beim Betreten öffnen“ ist jetzt standardmäßig aus** (und wird beim Update einmalig ausgeschaltet), weil die Weltkarte den Dungeon jetzt selbst zeigt. Das Fenster gibt es weiter: `/bmaps dungeon`, Hauptfenster → Instanzen oder Rechtsklick auf einen Instanzeingang; der Schalter lässt sich wieder einschalten.

## 1.9.5

- **Vollbild ohne schwarze Balken:** Bei maximierter Karte (Blizzards Maximieren-Knopf) sind die schwarzen Balken links und rechts der Karte jetzt durchsichtig, sodass man neben der Karte die Spielwelt sieht. Karte, Rahmen, Titelzeile und Knöpfe bleiben wie sie sind; Klicks neben die Karte gehen weiterhin nicht in die Spielwelt. Schalter „Vollbild: schwarzen Rand ausblenden“ auf der Seite Karte (standardmäßig an) oder `/bmaps blackout an|aus|umschalten`; `/bmaps blackout debug` und `/bmaps mapdebug` zeigen den Zustand.
- **Umschaltknopf Gelände/Blizzard-Karte jetzt klein und rund unten links:** Der Knopf zeigt nur noch ein Symbol (Geländekarte bzw. Blizzard-Karte, je nachdem, wohin ein Klick umschaltet); sein Text und der aktuelle Modus stehen im Tooltip.

## 1.9.4

- **Geländekarte ruckelt nicht mehr:** Beim Ziehen und Zoomen der Karte lädt das Gelände keine Kacheln mehr nach und baut sich nicht mehr ständig neu auf – die Kacheln laufen einfach mit der Karte mit. Beim Zoomen passt sich nur die Beschriftung in kurzen Abständen an.
- **Aufbau beim Öffnen in Schritten:** Beim Öffnen einer Karte erscheint zuerst der sichtbare Ausschnitt, der Rest der Karte wird in den nächsten Bildern ergänzt – kein langes Standbild mehr, auch nicht auf der Weltkarte.
- **Umschalten ohne Nachladen:** Wechsel zwischen „Nur Gelände“, Blizzard-Karte und den anderen Modi sowie Heraus- und wieder Hineinzoomen im Modus „Beim Hineinzoomen“ zeigen das Gelände sofort wieder, ohne die Kacheln neu zu laden. Zonen- und Ortsnamen sind schon etwas über den Bildrand hinaus angelegt und stehen beim Ziehen sofort da.
- `/bmaps perf` misst zusätzlich das Platzieren der Kacheln (`terrain:place`) und die Sichtfeld-Rechnung (`terrain:view`).

## 1.9.3

- **Symbole liegen wieder sicher über Gelände, Höhlen und Beschriftung:** Seit 1.9.2 konnten Instanzeingänge, Transporte, Friedhöfe, Zonenübergangs-Pfeile und der Wegpunkt-Pin unter der Geländekarte verschwinden; sichtbar blieben nur die Flugpunkte. Alle Kartensymbole richten ihre Ebene jetzt nach der höchsten von Kartenfläche, Geländekarte, Höhlenkarte, Beschriftung und Blizzards Erkundungsebene, behalten ihre Reihenfolge (Übergangs-Pfeile < Kartenpunkte < Flugpunkte < Wegpunkt) auch an der Obergrenze und werden einmal pro Sekunde nachgezogen, falls Blizzard die Kartenebenen umordnet.
- **Mehr Diagnose in `/bmaps mapdebug`:** Ebenen und Strata von Kartenfläche, Scrollrahmen, Erkundungsebene, Gelände (mit Modus), Höhlen und Beschriftung, die Basis-Ebene der Symbole, und je Symbolart Anzahl der Pins, aktive und sichtbare Pins, Ebene, Skala, Ankerpunkt und Größe des ersten Pins sowie der letzte Fehler.
- **Neuer Befehl `/bmaps perf [Sekunden]`:** misst 1–30 Sekunden lang (Standard 5), wie viel Zeit BetterMaps pro Bild braucht, während du die Karte zoomst und ziehst – je Teil (Symbole, Gelände, Beschriftung, Höhlen, Zoom, Fenstergröße, Wegpunkte), gesamt und im Vergleich zur mittleren Bildzeit – und zählt die sichtbaren Gelände-Texturen, Masken, Beschriftungen, Grenzlinien und Symbole. Außerhalb einer Messung kostet das nichts.

## 1.9.2

- **Symbole zittern nicht mehr:** Flugpunkte, Instanzeingänge, Friedhöfe, Zonenübergangs-Pfeile und der Wegpunkt-Pin hängen jetzt direkt an der Kartenfläche, wie Blizzards eigene Pins. Beim schnellen Zoomen und Ziehen laufen sie exakt mit der Karte, ohne Nachlaufen. Symbole am Kartenrand werden jetzt vom Fenster abgeschnitten statt komplett ausgeblendet. `/bmaps mapdebug` zeigt als Sichtfenster „ScrollContainer.Child“.
- **Beschriftung behält beim Vergrößern des Fensters ihre Größe:** Beim Vergrößern oder Verkleinern des Kartenfensters (Griff unten rechts, Regler „Kartenfenster – Größe“, `/bmaps scale`) wachsen Zonen-, Städte- und Ortsnamen sowie Zonengrenzen nicht mehr mit; sie behalten ihre eingestellte Bildschirmgröße (Regler „Zonen- und Städtenamen – Größe“ / „Ortsnamen – Größe“, `/bmaps labels size …`). Ein größeres Fenster bietet mehr Platz, dadurch werden weniger Namen ausgelassen. Während des Ziehens am Griff zieht die Beschriftung in kurzen Schritten nach. `/bmaps labels debug` zeigt die Fenster-Skala.

## 1.9.1

- **Küstenmasken:** pixelgenaue Küsten statt Kachelkanten – Küstenkacheln werden mit einer Maske aus den Spieldaten zugeschnitten, das Meer zeigt den Untergrund, keine schwarzen Blöcke mehr an der Küste.
- **Beschriftungen kleiner und einstellbar:** Zonen-, Städte- und Ortsnamen sind kleiner; zwei neue Größenregler im Abschnitt Gelände („Zonen- und Städtenamen – Größe“, „Ortsnamen – Größe“, 50–200 %) oder `/bmaps labels size zones|subs <50–200>`.
- **Weltkarte dünnt aus:** Auf der Azeroth-Weltkarte erscheinen Zonennamen etwas kleiner; überlappende Namen werden um eine Zeile versetzt oder weggelassen – Startgebiete haben Vorrang.
- **Kartenfenster größer/kleiner ziehen:** Das Kartenfenster lässt sich an der unteren rechten Ecke größer und kleiner ziehen, die Karte skaliert mit; Regler „Kartenfenster – Größe“ und „Zurücksetzen (100 %)“ im Hub, `/bmaps scale <50–200>|reset|on|off`. Nur im Fenstermodus, im Kampf wird die Größe erst danach übernommen.
- Behoben: Im Modus „Nur Gelände“ war die Höhlenstruktur beim Betreten einer Höhle nicht zu sehen. Die Höhlenkarte liegt jetzt in allen Modi immer über Gelände und Untergrund, auch wenn Blizzard die Kartenebenen neu ordnet.

## 1.9.0

- **Weltkarte mit Gelände:** Die Geländekarte erscheint jetzt auch auf der Azeroth-Weltkarte mit beiden Kontinenten nebeneinander. Gezählt werden nur noch echte Kacheln, die Grenze liegt bei 1200; damit zeigt „Immer“ das Gelände auch auf Kontinent- und Weltkarte.
- **Modus „Nur Gelände“:** Verdeckt Blizzards gemalte Karte vollständig – Satellitenbild auf dunkelblauem Grund, auf jeder Zoomstufe bis zur Weltkarte. Umschalten mit dem Knopf „Nur Gelände“ / „Blizzard-Karte“ oben rechts an der Weltkarte, mit `/bmaps terrain toggle` oder per Tastenbelegung (Tastaturbelegung → AddOns → BetterMaps, standardmäßig ohne Taste).
- **Beschriftung:** Zonennamen groß in goldenen Großbuchstaben, darunter der Stufenbereich in Fraktionsfarbe (blau Allianz, rot Horde, gelb umkämpft), Hauptstädte golden; beim Hineinzoomen zusätzlich die Ortsnamen. Die Schrift behält beim Zoomen ihre Größe, überlappende Ortsnamen werden weggelassen.
- **Zonengrenzen** als weiße Linien (Standard aus).
- Alles einzeln schaltbar im Abschnitt Gelände der Seite Karte oder mit `/bmaps labels zones|subs|levels|outlines on|off`.
- Gasthäuser und Händler fehlen bewusst: Sie stehen nicht in den Clientdaten.

## 1.8.4

- Behoben: Nach dem Aufdecken eines neuen Gebiets lag Blizzards gemalte Karte wieder über der Geländekarte. BetterMaps prüft die Ebene jetzt laufend und legt sich wieder über die Erkundungsebene.

## 1.8.3

- Kartendaten für Forever-Build 1.60.1.70291 (Patch vom 08.10.2026): zwei neue Höhlen (Twilight Hollow, Schwarzschlundfeste), der Stonewroughtdamm ist entfernt, die Deepwater-Taverne neu vermessen; Instanzkarten und Geländekacheln nachgezogen.
- Meereskacheln, die der Client seit dem Patch schwarz ausliefert, werden nicht mehr gezeichnet; dort erscheint der Untergrund der Geländekarte.

## 1.8.2

- Geländekarte: Untergrund in der Wasserfarbe der Kacheln; leere, schwarze Meereskacheln werden nicht mehr gezeichnet, sondern laufen weich in den Untergrund aus.

## 1.8.1

- Geländekarte: dunkler Untergrund und weiche Ränder statt schwarzer Kanten; Deckkraft und Untergrund einstellbar (Abschnitt Gelände auf der Seite Karte). Beim Herauszoomen blendet sich das Gelände außerdem weich aus.

## 1.8.0

- **Zehn Sprachen:** BetterMaps spricht jetzt Englisch, Deutsch, Französisch, Spanisch (auch für mexikanisch-spanische Clients), Russisch, Portugiesisch (Brasilien), Italienisch, Koreanisch und Chinesisch (vereinfacht und traditionell). Alle Texte sind übersetzt – Hauptfenster, Knöpfe, Tooltips, Einstellungen, Hilfe, Fehler- und Debug-Ausgaben, Quest-Panel und das BetterSync-Einwilligungsfenster.
- **Automatisch oder fest:** Die Sprache richtet sich standardmäßig nach dem Spiel-Client („Automatisch (Client)“). Eine feste Wahl geht im Spielmenü (Auswahlliste mit den Sprachnamen in der jeweiligen Sprache), über die Sprachknöpfe im Hauptfenster oder mit `/bmaps lang <Code>` (z. B. `fr` oder `frFR`); vollständig wirksam nach `/reload`. Fehlt ein Text in der gewählten Sprache, erscheint der englische.
- **BetterSync-Texte übersetzt:** Die Bibliothek BetterSync-1.0 (Stand 5) holt ihre Texte jetzt beim Addon ab; Einwilligungsfenster und `/bettersync`-Meldungen erscheinen dadurch in allen zehn Sprachen. Dieselbe Bibliothek liegt GuildAtlas und BetterMessenger bei.

Grenzen: Namen aus den Spieldaten (Instanzen, Bosse, Orte, Zonenübergänge, Höhlen) gibt es nur deutsch und englisch – in anderen Sprachen zeigt BetterMaps den Namen, den das Spiel selbst liefert, sonst den englischen. Geistheiler werden über den Namen nur auf Deutsch und Englisch erkannt (die Erkennung über die NPC-ID wirkt in allen Sprachen). Die Übersetzungen sind noch nicht von Muttersprachlern geprüft – Korrekturen gern als Kommentar auf CurseForge.

## 1.7.7

- Größe der Geistheiler-Punkte einstellbar: neuer Schieberegler auf der Seite Kartenpunkte (6–32, Standard 11).

## 1.7.6

- Geistheiler erscheinen als kleiner grüner Punkt statt als Grabstein (etwa halbe Größe der anderen Kartenpunkte).

## 1.7.5

- **Geistheiler/Friedhöfe mitgeliefert:** Geistheiler/Friedhöfe der alten Welt werden jetzt mitgeliefert (103 Positionen auf den Zonenkarten), weil der Forever-Client und Blizzards aktuelle Spieldaten keine Friedhofsliste mehr enthalten; gelernte Friedhöfe ergänzen weiterhin fehlende und neue Zonen.

## 1.7.4

- Lerndaten aktualisiert: 32 Bosspositionen, 437 Beute-Einträge, 1 Instanzquests, 0 Raumnamen, 1 Friedhöfe (08.10.2026).

## 1.7.3

- Lerndaten aktualisiert: 32 Bosspositionen, 437 Beute-Einträge, 1 Instanzquests, 0 Raumnamen, 1 Friedhöfe (08.10.2026).

## 1.7.2

- Lerndaten aktualisiert: 32 Bosspositionen, 435 Beute-Einträge, 1 Instanzquests, 0 Raumnamen, 1 Friedhöfe (08.10.2026).

## 1.7.1

- Lerndaten aktualisiert: 32 Bosspositionen, 412 Beute-Einträge, 1 Instanzquests, 0 Raumnamen, 1 Friedhöfe (08.10.2026).

## 1.7.0

- **Kein Boss-Kill geht mehr verloren, wenn der Raum unbekannt ist.** Bisher fiel ein Kill stumm weg, wenn der Zonentext des Spiels keinem Raum aus den Addon-Daten entsprach (die Beute wurde trotzdem gelernt). Findet BetterMaps beim Kill weder Position noch Raum, merkt es sich den Boss jetzt als „gesichtet“ – zusammen mit dem Zonentext, den das Spiel gerade liefert – und meldet genau einmal im Chat „<Boss>: gesichtet – Raum unbekannt (<Zonentext>)“. Beim bloßen Anvisieren oder Überfahren eines Bosses geschieht das ohne Chatzeile. Eine Sichtung setzt kein Symbol auf die Karte. Beute wird wie bisher gelernt.
- **Raumprotokoll.** In Instanzen notiert BetterMaps jeden Zonentext, den das Spiel liefert, mit dem Minikarten-Text und ob er einem Raum zugeordnet werden konnte (jede Kombination einmal je Sitzung). Neue Datendatei `MapRoomsSeen.lua` für solche Texte: Ist dort einem Text ein Raum zugeordnet, erkennt das Addon den Raum auch unter diesem Namen. Zum Start ist die Datei leer.
- **Instanzfenster öffnet in der passenden Ansicht.** Hat eine Instanz Blizzards Kachelkarte und eine Innenraum-Ansicht, öffnet das Fenster jetzt in der Innenraum-Ansicht, wenn alle bekannten Bosspositionen dort liegen und keine auf der Kachelkarte. Bisher öffnete es immer auf der Kachelkarte, und raumgenau gelernte Bosse waren beim Öffnen nicht zu sehen. Umschalten geht weiterhin.
- **Mitgelieferte Bosspositionen mit Raum.** Die mitgelieferten Positionen (`MapBossSpots.lua`) können jetzt in der Innenraum-Ansicht liegen und einen Raumnamen tragen; die Bossliste zeigt dann „Raum: …“.
- **Mehr Daten an den Autor (BetterSync, nur mit Einwilligung).** BetterMaps sendet an den Addon-Autor, wenn er online ist: Bosspositionen jetzt mit Raumname und Merker „raumgenau“, Sichtungen ohne Position (mit Zonentext), die protokollierten Raumtexte sowie Orte von Questgebern und Abgaben bei Instanzquests (Quest-ID, NPC-ID und Name, außerhalb Zone und Koordinaten, innerhalb Instanz und Raum). Bosspositionen in der bisherigen Form werden weiter gelesen. Weiterhin keine Chats und keine persönlichen Daten; den Absendernamen sieht nur der Autor. Ehrliche Grenze: Addon-Nachrichten erreichen nur Gildenmitglieder – der Autor empfängt also nur von Spielern seiner Gilde und nur, solange er online ist.
- **Einwilligungsfenster erscheint einmal erneut.** Die Bibliothek BetterSync-1.0 (Stand 4) nennt im Einwilligungstext jetzt auch Instanzräume und Questgeber-Orte; deshalb fragt das Fenster einmal neu – auch wer schon zugestimmt hatte. Das Fenster ist etwas höher, der Speicher beim Autor fasst 20.000 statt 5.000 Einträge. Dieselbe Bibliothek liegt auch GuildAtlas und BetterMessenger bei; geladen wird jeweils die neueste.
- **Mitgelieferte Quest-Orte.** Neue Datendatei `MapQuestsLearned.lua` mit gesammelten Orten von Questgebern und Abgaben bei Instanzquests. Das Quest-Panel nutzt sie als dritte Quelle nach dem eigenen Gelernten und dem aus der Gilde; solche Orte tragen im Detail die Plakette „mitgeliefert“. Quests, die nur dort stehen, erscheinen mit dem dort hinterlegten Titel. Zum Start ist die Datei leer.
- **Friedhöfe und Geistheiler werden gelernt.** Die Spieldaten dieses Clients enthalten keine Friedhofsliste (und auch die anderen aktuellen Classic-Clients liefern sie nicht mehr aus); das Spiel nennt Addons die Friedhöfe einer Karte nur, solange man tot ist. Deshalb lernt BetterMaps Friedhöfe außerhalb von Instanzen jetzt selbst – aus der Liste, die das Spiel dir als Geist für die aktuelle (und die offene) Karte gibt, aus deinem Erscheinungsort als Geist und aus Geistheilern, die du anvisierst, überfährst oder ansprichst. Gelernte Friedhöfe bleiben dauerhaft gespeichert (nahe Messungen werden zusammengeführt und gemittelt) und erscheinen beim Kartenpunkte-Schalter „Friedhöfe“ auch, wenn du lebst, auf Kontinentkarten mit höchstens 300 Punkten. Der Tooltip nennt „im Spiel gelernt“ bzw. „mitgeliefert“. `/bmaps poi debug` zeigt „Friedhöfe gelernt: N gesamt, M auf dieser Karte“ und die letzte Quelle. Mit deiner BetterSync-Einwilligung gehen gelernte Friedhöfe auch an den Autor. Ehrliche Grenze: Ohne einen Tod oder einen angeschauten Geistheiler bleibt eine Karte ohne Friedhöfe – auch neue Forever-Zonen.
- **Diagnose:** `/bmaps bossdebug` zeigt zusätzlich die Sichtungen ohne Position, die protokollierten Räume (davon einem Raum zugeordnet) und den BetterSync-Stand (Senden an/aus, Sammler-Modus, Warteschlange, empfangen). `/bmaps dungeon debug` zeigt den rohen Zonentext, den Minikarten-Text und die Zahl der protokollierten Räume der Instanz. Der Positionsstatus kennt neu „Raum unbekannt (Zonentext keinem Raum zugeordnet)“; „gesperrt“ heißt jetzt „gesperrt (kein Zonentext)“.

## 1.6.3

- **Quest-Daten aus dem Spiel-Scan: 149 Quests in 20 Instanzen (davon 17 über Questtext)** statt bisher 24 Quests in 7 Instanzen. Neu dabei sind unter anderem Gnomeregan (27), Blackfathom-Tiefe (15), Dalaran (14), Ausgrabungsstätte: Sumpfland (14), Ruinen von Lordaeron (12), Höhlen des Wehklagens (10) und Kral von Razorfen (8).
- Quests, die nur über ihren Questtext einer Instanz zugeordnet sind (Instanz- oder Bossname in Zielen, Titel oder Beschreibung), tragen im Quest-Panel die Plakette „vermutet“; der Tooltip nennt „Zuordnung über Questtext“.
- Die Questdaten stammen aus dem deutschen Spielclient. Mit englischer Addon-Sprache zeigt das Panel den Titel, den das Spiel liefert, sonst den deutschen Titel.

## 1.6.2

- **Eingangshöhlen der Instanzen (13) sind jetzt Höhlenkarten.** Die Höhlen und Gebäude vor den Instanzportalen – Höhlen des Wehklagens, Todesminen, Kral und Hügel von Razorfen, Gnomeregan, Uldaman (mit den beiden Ausgrabungen im Splittersteintal), Maraudon, Blackfathom-Tiefe, Burg Shadowfang, Caer Darrow (Scholomance) und Onyxias Hort – werden wie jede andere Höhle aus den Minimap-Kacheln des Spiels auf die Zonenkarte gezeichnet. Ihr Namensschild nennt in einer zweiten Zeile „Eingang: <Instanz>“ in der Addon-Sprache. Beim Betreten der Instanz verschwindet die Höhlenkarte wie bisher.
- Höhlendaten neu aus Build 70245 (`MapCaves.lua`: 299 Einträge statt 286).

## 1.6.1

- **Kartensymbole weg, solange die Instanzkarte offen ist.** Öffnet sich das Instanzkartenfenster (von selbst oder per Hand), blendet BetterMaps auf der Weltkarte seine Flugpunkte, Kartenpunkte (auch Instanz-Questgeber), Übergangspfeile, Höhlenkarten, den Wegpunkt-Pin und die Zonen-Info aus; beim Schließen kommen sie zurück. Die Marker auf der Instanzkarte selbst bleiben. Schalter auf der Seite „Instanzen“: „Kartensymbole ausblenden, solange die Instanzkarte offen ist“ (Standard an).
- **Größe der Boss-Symbole einstellbar.** Neuer Schieberegler „Größe der Boss-Symbole“ auf der Seite „Instanzen“ (12–64, Standard 36). Wirkt sofort; Pulsieren, Zieh-Vorschau und die Quest-Marker („!“/„?“) wachsen mit.
- **Höhlen-Diagnose:** `/bmaps caves` nennt zusätzlich das letzte Ergebnis der Höhlenanzeige (z. B. „nicht in einer Höhle“, „keine Zonenkarte“) und ob die Kartensymbole gerade ausgeblendet sind. In 1.6.0 hat sich am Höhlencode nichts geändert; ein Zusammenhang mit den neuen Instanz-Funktionen war im Code nicht zu finden. Hinweis: In der Standardeinstellung „drinnen“ zeigt BetterMaps eine Höhlenkarte nur, solange du selbst in der Höhle stehst.

## 1.6.0

- **Instanzkarte öffnet sich von selbst.** Beim Betreten eines Dungeons oder Schlachtzugs öffnet sich das Instanzkartenfenster einmal je Besuch (nicht im Kampf – dann direkt danach – und nicht im Gamepad-Modus); beim Verlassen schließt es sich. Beides hat einen Schalter auf der Seite „Instanzen“ („Instanzkarte beim Betreten öffnen“, „Instanzkarte beim Verlassen schließen“), Standard an. Nach einem /reload in derselben Instanz öffnet es sich nicht erneut.
- **Raumerkennung.** In Instanzen nennt das Spiel Addons den Namen des Bereichs, in dem du stehst (Raum des Gebäudes oder benannter Geländeteil). BetterMaps gleicht ihn mit den Räumen aus den Spieldaten ab, zeigt „Raum: <Name>“ in der Kopfzeile und zentriert die Innenraum-Ansicht auf diesen Raum. Ehrlicher Hinweis: Das Spiel gibt Addons in Dungeons und Schlachtzügen **keine Spielerposition**, deshalb gibt es keinen genauen Punkt – nur den Raum.
- **Bosse werden raumgenau gelernt.** Beim Boss-Kill merkt sich BetterMaps den Raum, in dem du stehst, und setzt den Boss in die Raummitte (Merker „(raumgenau)“, Symbol leicht transparent); gemittelt wird nur innerhalb desselben Raums. Die Bossliste zeigt „Raum: …“ als zweite Zeile. Geteilt mit der Gilde wie bisher.
- **Kills werden über die Encounter-ID zugeordnet.** Die Bossdaten tragen jetzt die Begegnungs-IDs des Spiels; Kill- und Begegnungs-Ereignisse werden zuerst über die ID, erst danach über den Namen zugeordnet.
- **Quests in Instanzen:** Beim Annehmen oder Abgeben einer Quest, die zu einer Instanz gehört, merkt sich BetterMaps Quest, Questgeber und Ort (außerhalb: Zone und Koordinaten; innerhalb: Instanz und Raum); Begleitquests werden erkannt. Geteilt mit der Gilde (nur Geber und Orte, Titel liefert das Spiel). Neues Panel „Quests“ im Instanzfenster neben Bossen und Beute: Stufe, Titel, Plakette Gruppe/Schlachtzug/Dungeon, Status (im Questlog, erledigt, offen), Questgeber; ein Klick zeigt Ziele, Belohnungen, Geld, Erfahrung, Vor- und Folgequest sowie die Knöpfe „Auf der Karte zeigen“ und „Wegpunkt“. Questgeber erscheinen als „!“, Abgaben als „?“ auf der Instanzkarte. Neue Schalter auf der Seite „Instanzen“: „Quests in Instanzen lernen“, „Quests mit der Gilde teilen“, „Instanz-Questgeber auf der Zonenkarte“. `/bmaps quests` zählt das Gelernte (`debug`, `clear`).
- **Questdaten aus den Spieldaten:** Titel, Stufe, Ziele, Belohnungen und Folgequests der Instanzquests liegen dem Addon bei (`MapQuests.lua`, aus dem Questcache des Spiels gelesen); Quests, die der Client als Dungeonquest führt, tragen die Plakette „Dungeon“.
- **Zonenkarten-Punkte für Questgeber:** gelernte Questgeber von Instanzquests außerhalb der Instanz erscheinen als Punkte auf der Weltkarte, Titel „<Quest> (<Instanz>)“.
- **Kopierfenster statt Chatfeld:** Umschalt-Klick auf die Kartenmarkierung öffnet ohne offene Chat-Eingabe nicht mehr das Chatfeld; der Link erscheint stattdessen in einem Kopierfenster (Strg+C). Addon-Code befüllt nie Blizzards Chatfeld. Mit offener Chat-Eingabe fügt Umschalt-Klick den Link wie gewohnt ein.
- **Neue Daten:** Räume der Instanzgebäude und benannte Geländebereiche aller Instanzen (`MapInstances.lua`), Encounter-IDs (`MapBosses.lua`), Spielversion Build 70245.
- Texte versprechen kein punktgenaues Lernen der Bosspositionen mehr.

## 1.5.13

- **Gamepad-Modus: nur noch die Geländekarte.** Mit dem feineren Zoom aus 1.5.12 fror das Spiel im Gamepad-Modus wieder ein (der Zoom schreibt seine Stufen in Blizzards Zoom-Tabelle). Im Gamepad-Modus zeigt BetterMaps auf der Weltkarte jetzt ausschließlich die Geländekarte; Zoom, Punkte, Zonen-Info/Höhlen, Tooltips, „Ansicht merken“, „Karte folgt dir“ und Kartenwechsel bleiben dort fest aus. `/bmaps gamepad gelaende an|aus` schaltet die Geländekarte im Gamepad-Modus. Im Maus-Modus ist alles wie gewohnt.

## 1.5.12

- **Gamepad-Modus: Geländekarte und feinerer Zoom wieder da.** Ausgehend von der Kartenruhe aus 1.5.11 kehren Funktionen einzeln zurück. Im Gamepad-Modus sind jetzt die Geländekarte und der feinere Zoom an; Punkte, Zonen-Info/Höhlen und Tooltips bleiben vorerst aus, „Ansicht merken“, „Karte folgt dir“ und Kartenwechsel per Klick sowieso.
- Neu: `/bmaps gamepad gelaende|zoom|punkte|info|tooltips an|aus` schaltet die Teile im Gamepad-Modus einzeln, `/bmaps gamepad anzeige an|aus` alle zusammen; `/bmaps gamepad` zeigt den Stand.

## 1.5.11

- **Gamepad-Modus: Kartenruhe.** Statt einzelne Stellen zu flicken, tut BetterMaps im Gamepad-Modus auf der Weltkarte jetzt gar nichts mehr: keine eigenen Punkte (Flugpunkte, Kartenpunkte, Übergänge, Wegpunkt-Pin), keine Höhlen-, Gelände- und Zonen-Info-Anzeige, kein Zoom/„Ansicht merken“/„Karte folgt dir“, keine Hover-Abfrage, kein Kartenwechsel. Wechselt man mitten in der Sitzung in den Gamepad-Modus, blendet BetterMaps alles Eigene sofort aus. Pfeil, Punkt auf der Minikarte und Teilen laufen weiter. Im Maus-Modus ist alles wie gewohnt.
- **Eigener Tooltip:** BetterMaps schreibt nicht mehr in den gemeinsamen Tooltip des Spiels (`GameTooltip`), sondern nutzt einen eigenen (`BetterMapsTooltip`). Blizzards Quest-Anzeige auf der Karte liest `GameTooltip` laufend aus und lief dadurch zuletzt „im Namen von BetterMaps“ (Taint-Protokoll: `QuestPOIFrame:Refresh()`).

## 1.5.10

- **Behoben: Einfrieren im Gamepad-Modus beim Schließen der Karte mit der Karten-Taste (M).** Mit ESC ging es seit 1.5.9, mit M nicht: Beim Umschalten per Karten-Taste liest das Spiel den Anzeigezustand der Karte, und den hatte BetterMaps verunreinigt – im Gamepad-Modus hat BetterMaps beim Klick auf Übergangspfeile und Kartenpunkte die Karte über `C_Map.OpenWorldMap` gewechselt, wodurch Blizzards Öffnen-Routine „im Namen von BetterMaps“ lief.
- Im Gamepad-Schonmodus öffnet oder wechselt BetterMaps die Karte nicht mehr selbst; ein Klick auf Übergangspfeil oder Kartenpunkt zeigt stattdessen einen Hinweis im Chat. Zonen wechselt man im Gamepad-Modus über die Karte des Spiels.

## 1.5.9

- **Behoben (Ursache laut Taint-Protokoll): Einfrieren im Gamepad-Modus beim Schließen der Weltkarte, wenn der Zeiger auf einem BetterMaps-Kartenpunkt stand.** Wird ein Rahmen unter dem Zeiger ausgeblendet, ruft das Spiel dessen „Maus verlässt“-Skript mitten im Ausblenden auf – und der Tooltip, der dem Punkt gehörte, wurde im selben Vorgang mit ausgeblendet. Beides lief dadurch in Blizzards geschütztem Schließen der Karte (`WorldMapFrame:Hide()`).
- Kartenpunkte (Flugpunkte, Kartenpunkte, Übergänge, Wegpunkt-Pin) haben keine `OnEnter`/`OnLeave`-Skripte mehr: ein Hover-Wächter erkennt per Abfrage, welcher Punkt unter dem Zeiger liegt, und zeigt bzw. verbirgt den Tooltip im nächsten Bild. Der Tooltip hängt nur noch optisch neben dem Punkt und gehört ihm nicht mehr.
- Prüfstand: Dauerprüfung erweitert – keine BetterMaps-Rahmen mit OnShow/OnHide/OnEnter/OnLeave innerhalb der Weltkarte.

## 1.5.8

- **Behoben (Ursache laut Taint-Protokoll): Einfrieren im Gamepad-Modus beim Durchklicken der Zonen auf der Weltkarte.** BetterMaps hing sich per `hooksecurefunc` an Blizzard-Funktionen der Karte (Kartenwechsel, Zoom/Pan, Zoomstufen) sowie an die schwebende Markierung und den Klick auf die Kartenmarkierung. Im Forever-Client verunreinigt so ein Haken den restlichen Ablauf von Blizzards Funktion – beim Zonenwechsel wurden dadurch die Zoomwerte der Karte „im Namen von BetterMaps“ geschrieben, und beim Schließen der Karte verbot das Spiel der Gamepad-Steuerung `SetPreferredGamepadInteractTarget()`. Weil die Haken immer aktiv waren, half auch der Schonmodus nicht.
- **BetterMaps verwendet kein `hooksecurefunc` mehr.** Kartenwechsel, Zoom/Scroll und neu angelegte Zoomstufen bemerkt der unabhängige Kartenwächter im nächsten Bild; die schwebende Markierung wird im eigenen Bild-Takt geprüft; Umschalt+Klick auf die Kartenmarkierung (Link in den Chat) wird per Abfrage der Maustaste erkannt.
- Prüfstand: Dauerprüfung, dass BetterMaps kein `hooksecurefunc` enthält.

## 1.5.7

- **Behoben (Ursache laut Taint-Protokoll): Einfrieren im Gamepad-Modus beim Schließen der Weltkarte.** Zwei Steuerrahmen von BetterMaps hingen in der Weltkarte und hatten ein eigenes „beim Ausblenden“-Skript, dazu hingen sich mehrere Module an das Ein- und Ausblenden der Karte. Dieser Addon-Code lief damit mitten in Blizzards geschütztem Schließen der Karte (`WorldMapFrame:Hide()`) – im Gamepad-Modus wurde dann `SetPreferredGamepadInteractTarget()` verboten, und beim Klick auf „Ignorieren“ fror das Spiel ein.
- Neu: ein einziger unabhängiger Kartenwächter (nicht Teil der Karte) bemerkt Öffnen und Schließen im nächsten Bild und benachrichtigt die Module. Kein BetterMaps-Code läuft mehr innerhalb von Blizzards Öffnen/Schließen der Karte; auch die Gamepad-Erkennung fragt die Gamepad-Leiste nur noch ab, statt sich daran anzuhängen.
- Prüfstand: neue Dauerprüfung – kein `HookScript` auf OnShow/OnHide und keine BetterMaps-Rahmen mit OnShow/OnHide innerhalb der Weltkarte.

## 1.5.6

- **Behoben: Einfrieren im Gamepad-Modus trat mit 1.5.5 weiter auf.** Der Gamepad-Modus wurde nur erkannt, solange Blizzards Gamepad-Aktionsleiste gerade sichtbar war – bei geöffneter Weltkarte ist sie aber ausgeblendet, genau beim Markieren galt der Schonmodus also nicht. Jetzt gilt: War die Gamepad-Leiste in dieser Sitzung einmal sichtbar, bleibt der Schonmodus bis zum nächsten /reload an.
- **Mauszoom zurück:** Gibt es die Gamepad-Leiste im Spiel und war sie in der Sitzung nie sichtbar, spielt man mit der Maus – dann greift der Schonmodus nicht mehr wegen älterer Controller-Signale (Mausrad-Zoom, Kartenansicht merken usw. bleiben aktiv). Nach einem Wechsel vom Gamepad- zurück in den Maus-Modus bringt ein /reload den Zoom zurück.
- `/bmaps gamepad` zeigt jetzt den Zustand der Gamepad-Aktionsleiste (nicht vorhanden / sichtbar / in dieser Sitzung gesehen / ausgeblendet).

## 1.5.5

- **Behoben: Einfrieren im Gamepad-Modus nach Markieren auf der Karte und Schließen der Karte.** Das Taint-Protokoll des Spiels zeigte die Ursache: BetterMaps hat die Kartenmarkierung des Spiels selbst gesetzt und verfolgt (`C_Map.SetUserWaypoint`, `C_SuperTrack.SetSuperTrackedUserWaypoint`). Die Gamepad-Aktionsleiste des Spiels lief dadurch unter der Kennung von BetterMaps; beim Schließen der Karte wurde `SetPreferredGamepadInteractTarget()` verboten, die schwebende Markierung warf Fehler, und der Dialog „zu viele Fehler“ blockierte sich im Gamepad-Modus selbst – das Spiel fror ein.
- **Gamepad-Modus wird jetzt auch ohne angeschlossenen Controller erkannt** (an Blizzards Gamepad-Aktionsleiste). Im Schonmodus setzt, löscht und verfolgt BetterMaps die Kartenmarkierung des Spiels nicht mehr selbst und verändert die schwebende Markierung nicht; Pfeil, Punkt auf der Minikarte und Teilen laufen weiter, eine im Spiel gesetzte Markierung wird weiter übernommen.
- Die schwebende Markierung ersetzt keine Blizzard-Methode mehr (der Rückfall „GetTargetAlpha umhüllen“ ist entfernt); sie hängt sich nur noch per `hooksecurefunc` an.

## 1.5.4

- **Gamepad-Schonmodus greift sofort beim Laden, sobald ein Controller angeschlossen ist.** Bisher schaltete er erst nach dem ersten Gamepad-Signal in der Sitzung ein und wurde nur bei sauberem Ausloggen für die nächste Sitzung gemerkt – nach einem Absturz begann jede Sitzung ungeschützt, und BetterMaps hatte die Weltkarte womöglich schon verändert. Das konnte bei Controller-Spielern zu „blockiert“-/„verboten“-Meldungen wie `SetPreferredGamepadInteractTarget()` und zum Einfrieren führen. Ein neu angesteckter Controller schaltet den Schonmodus ebenfalls sofort ein.
- **Neu: `/bmaps gamepad immer`** – Schonmodus ohne jede Erkennung (z. B. einmal mit Maus und Tastatur einstellen, danach mit Controller spielen). `/bmaps gamepad on` kehrt zur automatischen Erkennung zurück, `/bmaps gamepad off` schaltet ab. `/bmaps gamepad` nennt jetzt auch die Zahl der angeschlossenen Controller.
- Hinweis: Wer mit Maus spielt und dauerhaft einen Controller angesteckt hat, bekommt den Schonmodus jetzt ebenfalls; abschalten mit `/bmaps gamepad off`.

## 1.5.3

- **Behoben: „insecure scripts exceeded execution limit“ bei vielen Fehlern auf einmal** – der Fehlerspeicher läuft bei jedem Lua-Fehler mit, auch bei Fehlern anderer Addons und des Spiels. Bei einer Fehlerflut hat das das Zeitlimit des Spiels überschritten. Jetzt werden höchstens 5 Fehler pro Sekunde vollständig erfasst; alles darüber wird nur gezählt und erscheint im Fehlerspeicher als „verworfen“. Die Fehleranzeige des Spiels bekommt weiterhin jeden Fehler.

## 1.5.2

- **Neu: Viertelnamen in Unterstadt und Eisenschmiede** – die Innenansicht der beiden Stadtkarten beschriftet jetzt die Viertel in ihrer Mitte, in der Addon-Sprache und schwarz umrandet: in Unterstadt Das Handwerksviertel, Das Kriegsviertel, Das Magieviertel, Das Schurkenviertel, Das Apothekarium und Das Königsviertel; in Eisenschmiede Das Militärviertel, Das Mystikerviertel, Das Düstere Viertel, Die Tüftlerstadt, Die Große Schmiede, Die Halle der Forscher und Der Hohe Sitz. Die Schrift bleibt beim Zoomen gut lesbar.
- Neuer Schalter „Viertelnamen in Städten“ auf der Seite „Karte“ (Standard an) und neuer Befehl `/bmaps caves labels on|off`.
- Namen und Positionen stammen aus den Spieldaten (den Gebäudegruppen jedes Viertels).

## 1.5.1

- **Behoben: Gamepad-Schonmodus ohne Controller** – der Gamepad-Schonmodus griff, sobald die Gamepad-Unterstützung des Spiels eingeschaltet war – auch ohne Controller. Dadurch fehlten feiner Zoom, Kartenansicht merken, Höhlen-Zoom und „Karte folgt dir“. Er wirkt jetzt nur noch, wenn tatsächlich ein Controller benutzt wird; ohne Controller ist alles wieder da. Wer den Schalter ausgeschaltet hatte, kann ihn wieder einschalten.
- **Zonen-Info: größere Schrift mit schwarzer Umrandung** – alle Zeilen der Zonen-Info sind 20 % größer und schwarz umrandet.

## 1.5.0

- **Neu: Zonen-Info beim Überfahren der Weltkarte** – unter dem Zonennamen des Spiels zeigt die Weltkarte jetzt den Stufenbereich der Zone unter der Maus (auf der Kontinentkarte) bzw. der offenen Zonenkarte (z. B. „Stufe 10–20“), darunter die empfohlene Einstiegsstufe (z. B. „Empfohlen ab Stufe 35“; nicht in Startgebieten) und darunter den Angel-Bereich (z. B. „Angeln: 1–75“ oder „Angeln: ab 150“, wenn nur der Mindestwert bekannt ist). Der Angel-Bereich reicht von der Mindestfertigkeit, ab der man in der Zone auswerfen kann, bis zu der Fertigkeit, ab der kein Fisch mehr entkommt. Die Stufenzeile ist nach deiner Stufe eingefärbt: rot darunter, gelb im Bereich, grün bis 4 Stufen darüber, grau darüber hinaus. Fehlende Zeilen entfallen einfach.
- Neuer Schalter „Zonen-Info auf der Karte“ auf der Seite „Karte“ (standardmäßig an) und neuer Befehl `/bmaps zones on|off` (ohne Wert: Stand und Anzahl der Zonen mit Daten).
- Die Werte sind eine gepflegte Tabelle mit den klassischen Bereichen, weil das Spiel selbst keine liefert. Insel Zephras und die Flusslande sind enthalten, Shen'dralas zeigt „Stufe: unbekannt“ mit Empfehlung ab Stufe 60; nur Hyjal fehlt noch.

## 1.4.2

- **Neu: Levelbereiche an Dungeon- und Raid-Eingängen** – der Tooltip jedes Dungeon- und Raid-Punkts auf der Weltkarte zeigt jetzt unter der Typzeile den Stufenbereich (z. B. „Stufe 17–26“, Raids „Stufe 60“). Auch die Instanzliste im Instanzkarten-Fenster zeigt den Bereich hinter dem Namen (z. B. „Die Todesminen (17–26)“). Die Bereiche sind eine gepflegte Tabelle, weil das Spiel selbst keine liefert.
- **Neuer Eingang: Feste Krol'dok** in den Flusslanden (Stufe 40–45).
- **Neuer Eingang: Ausgrabungsstätte: Sumpfland** im Sumpfland (Stufe 24–29); Rechtsklick öffnet die Instanzkarte.
- **Neuer Eingang: Die Halle der Thanen** in Eisenschmiede (Stufe 13–18).

## 1.4.1

- **Neu: Gamepad-Schonmodus gegen „blocked from an action only available to the Blizzard UI“ bei Controller-Spielern** – mit aktivem Gamepad schaltet das Spiel beim Öffnen und Schließen von Fenstern den Gamepad-Cursor um; geschieht das, nachdem BetterMaps die Weltkarte angefasst hat, kann das Spiel den Vorgang blockieren und den Dialog mit Deaktivieren/Ignorieren zeigen. Der neue **Gamepad-Schonmodus** (Schalter „Gamepad-Schonmodus“ auf der Seite „Karte“, standardmäßig an, wirkt nur bei aktivem Gamepad) überlässt die Weltkarte dem Spiel: Die Karte wird auf dem spieleigenen Weg geöffnet, Klicks auf Übergangspfeile und Instanzpunkte öffnen die Zielkarte über das Spiel, und das Optionsfenster öffnet das Addon nicht selbst, solange die Cursor-Umschaltung ansteht (eine Chatzeile nennt stattdessen den Weg über Esc).
- Im Gamepad-Schonmodus pausieren die feineren Zoomstufen, „Kartenansicht merken“, der automatische Höhlen-Zoom und „Karte folgt dir“; `/bmaps zoom`, `/bmaps zoom debug`, `/bmaps switch` und `/bmaps caves` zeigen an, dass sie pausiert sind. Spieler ohne Gamepad merken keinen Unterschied.
- Neuer Befehl `/bmaps gamepad on|off` (ohne Wert: Gamepad aktiv, Cursor-Umschaltung anstehend, Schonmodus, Verfügbarkeit des spieleigenen Kartenöffners).
- **Bessere Blockiert-Meldung:** Blockiert das Spiel eine Aktion von BetterMaps, nennt die Chatzeile jetzt die blockierte Funktion und bittet darum, den Bericht aus `/bmaps errors` zu schicken (je Funktion einmal, höchstens drei Zeilen pro Sitzung); jeder Fehlereintrag enthält außerdem den Gamepad-Zustand.

## 1.4.0

- **Neu: Kartenansicht merken** – das Spiel setzt die Weltkarte bei jedem Öffnen und bei jedem Kartenwechsel auf die Standardansicht zurück; in Höhlen zoomte die Karte einmal hinein und sprang nach dem nächsten Kartenwechsel wieder auf die Gesamtansicht. Der neue Schalter „Kartenansicht merken“ auf der Seite „Karte“ (standardmäßig an, abschaltbar) merkt sich je Karte die letzte Zoomstufe und Position und stellt sie beim Öffnen der Karte und beim Wechsel zurück auf diese Karte wieder her. Karten ohne gemerkte Ansicht behalten die Standardansicht des Spiels; im Kampf wird nichts wiederhergestellt, und ein gleichzeitig anstehender Höhlen-Zoom hat Vorrang. Gemerkt werden höchstens 150 Karten (die ältesten fallen heraus).
- Neue Befehle `/bmaps zoom keep on|off`, `/bmaps zoom keep clear` (alle gemerkten Ansichten vergessen) und `/bmaps zoom debug` (letzte Wiederherstellung, zuletzt gemerkte Ansicht, aktuelle Ansicht); `/bmaps zoom` zeigt zusätzlich, ob der Schalter an ist und wie viele Karten gemerkt sind.

## 1.3.0

- **Behoben: deutsche Namen bei englisch eingestelltem Addon** – Namen von Transporten, Instanzeingängen, Instanzen, Höhlen, Zonenübergängen und Bossen folgen jetzt der Addon-Sprache. Die Datentabellen des Addons enthalten deutsche und englische Namen aus den Spieldaten; sind Client- und Addon-Sprache gleich, gilt der Name aus dem Spiel-Client (inklusive Hotfixes), sonst der Tabellenname in der Addon-Sprache. Bossnamen gibt es nur auf Deutsch und Englisch.

## 1.2.3

- **Versionshinweis nur noch im Chat:** Wird in der Gilde eine neuere Version von BetterMaps, GuildAtlas oder BetterMessenger gesehen, erscheint jetzt nur noch eine Chatzeile je Addon und Sitzung; das Fenster in der Bildschirmmitte entfällt (Bibliothek BetterSync 1.0.3).

## 1.2.2

- **Behoben: geschützte Chatbefehle blockiert** – die eingebettete Bibliothek BetterSync hat beim Laden die Spieltabelle `SlashCmdList` neu zugewiesen und damit jeden getippten Chatbefehl verseucht; geschützte Befehle wie `/pvp`, `/cast` oder `/target` wurden dann bis zu einem Reload mit „Aktion verboten“ blockiert. Die Tabelle wird nicht mehr neu zugewiesen; es wird nur noch der eigene Eintrag der Bibliothek ergänzt.

## 1.2.1

- Behoben: verbotene Anmeldung am Kampflog (Client 12.x), die in Unterstadt und in Instanzen ein Blizzard-Fehlerfenster zeigte; Boss-Kills werden jetzt über BOSS_KILL, ENCOUNTER_END und das Anvisieren der Boss-Leiche erkannt.
- Gelernt wird nur noch in Dungeons und Schlachtzügen, nicht mehr in Städten oder Höhlen.
- `/bmaps bossdebug` zeigt, welche Kill-Quellen in dieser Sitzung gefeuert haben.

## 1.2.0

- Neue gemeinsame Bibliothek BetterSync-1.0 (auch in GuildAtlas und BetterMessenger; in GuildAtlas als AtlasSync by Atommoehre angezeigt): gelernte Boss-Positionen, Boss-Beute und kurze Fehlerzusammenfassungen werden per Addon-Flüstern an den Addon-Autor in der Gilde gesendet, wenn er online ist. Sonst nichts – keine Chats, keine persönlichen Daten.
- Beim ersten Start fragt ein Fenster „BetterSync – Datensammlung“ (mit GuildAtlas: „BetterSync & AtlasSync by Atommoehre“) einmal für alle drei Addons: „Einschalten“ oder „Ausschalten“. Vor der Entscheidung wird nichts gesendet; im Kampf erscheint es nicht.
- Beim Addon-Autor (Sammler-Modus) werden Positionen gemittelt und Beute gezählt wie beim Teilen in der Gilde; `/bmaps bossexport` enthält damit alles Gesammelte.
- Neuer Befehl `/bettersync` (status, on/off, fenster, flush, versions, clear, collector on/off) und der Schalter „Daten an den Addon-Autor senden“ auf der Einstellungsseite; ein Schalter setzt alle drei Addons.
- Versionshinweis über GuildAtlas, BetterMaps und BetterMessenger mit kleinem Fenster „Update verfügbar“ (nicht im Kampf). Die BMAPVER-Nachrichten bleiben für ältere Clients; der Hinweis kommt jetzt je Version einmal statt einmal je Sitzung, egal über welchen Weg.
- `/bmaps help` nennt `/bettersync`.
- Mauszeiger auf die schwebende Markierung und Mitteltaste klicken entfernt sie. Solange der Zeiger auf der Markierung steht, erscheint darunter eine kleine Zeile „Mitteltaste: entfernen“; Links- und Rechtsklicks erreichen weiter die Welt.

## 1.1.1

- Die Beute erscheint jetzt im Instanzfenster an Stelle der Bossliste, mit
  Zurück-Knopf. Der Kopf zeigt Porträt, Bossname und die Quelle der Beute
  („Beute laut Spiel“, „gesehen in der Gilde“, „mitgeliefert“) und einen Knopf
  „Auf der Karte zeigen“; so viele Gegenstände, wie in die Spalte passen, das
  Mausrad blättert. Esc führt erst zur Liste zurück und schließt dann das
  Fenster. Das separate Beutefenster entfällt.
- Maus-Legende unter der Bossliste und der Beute: welcher Klick was öffnet,
  vollständige Sätze im Tooltip; bei kleinem Fenster nur eine Zeile „?“.

## 1.1.0

- Instanzkarten: Bosse stehen jetzt an festen Positionen. Quellen in dieser
  Reihenfolge: Boss-Pins von Blizzards Dungeonkarte (wenn der Client sie
  liefert), im Spiel gelernte Positionen, eigene Platzierungen und die mit dem
  Addon gelieferten Positionen (grobe werden halbtransparent und mit „~“
  gezeigt).
- Positionen werden automatisch gelernt: beim Boss-Kill (und beim ersten
  Anvisieren oder Überfahren eines Bosses) merkt sich BetterMaps deinen Platz
  auf der Instanzkarte und mittelt bis zu 20 Messungen. Gelerntes wird mit der
  Gilde geteilt (neue `GQHNOTE`-Nachrichtentypen; ältere Versionen ignorieren
  sie).
- Bossliste: Linksklick zeigt die Beute des Bosses, Rechtsklick stellt das
  Stockwerk des Bosses ein, schiebt die Karte dorthin und lässt das Symbol
  2 Sekunden pulsieren. Ohne Position sagt der Chat, dass sie beim ersten Kill
  gelernt wird.
- Beutefenster neben der Instanzkarte (Linksklick auf Boss-Symbol oder
  Listeneintrag): Porträt, Gegenstände mit Symbol, Qualitätsfarbe und Platz,
  Gegenstands-Tooltip beim Überfahren, Umschalt-Klick setzt den Link in den
  Chat, Esc schließt. Die Beute stammt aus Blizzards Daten (wenn vorhanden),
  aus Gelootetem (grün und besser, 90 Sekunden nach einem Kill, mit der Gilde
  geteilt, Kennzeichen „gesehen ×n“) und aus der mitgelieferten Liste (nur
  Einträge, deren Name zum Spiel passt).
- Neue Befehle `/bmaps bossexport` (gelernte Positionen und Beute als
  Lua-Text) und `/bmaps bossdebug`; Seite Instanzen: Schalter für Lernen und
  Teilen und Knopf „Gelerntes exportieren“.
## 1.0.0

- Erste Version, herausgelöst aus GuildAtlas 4.10.8: alle Karten-Funktionen
  als eigenständiges Addon – Flugpunkte mit Stand, tieferer Karten-Zoom,
  Karte folgt dir, Gelände- und Höhlenkarten, Wegpunkte mit Pfeil,
  schwebender Markierung, Ping-Stil und Teilen mit der Gruppe, Kartenpunkte,
  Zonenübergänge und Instanzkarten mit Bossen und Notizen.
- Eigenes Hauptfenster mit den Seiten Start, Karte, Wegpunkte, Kartenpunkte,
  Übergänge, Instanzen und Einstellungen, eigener Minikarten-Knopf, Seite im
  Spielmenü (Optionen → AddOns → BetterMaps) und die Befehle `/bmaps` und
  `/bettermaps`.
- Übernimmt beim ersten Start einmalig die Karten-Einstellungen, den
  Wegpunkt, die Instanznotizen und Bosspositionen aus GuildAtlas, und je
  Charakter einmalig die entdeckten Flugpunkte (Kopie; GuildAtlas behält
  seine).
- Weist einmal je Konto darauf hin, wenn eine GuildAtlas-Version geladen ist,
  die die Karten-Funktionen noch selbst zeigt (vor 4.11.0).
- Geteilte Wegpunkte und Instanznotizen bleiben mit GuildAtlas 4.10.x
  kompatibel.
- Eigener Fehlerspeicher (`/bmaps errors`), Versionszeile beim Login und
  Hinweis auf neuere Versionen (beides abschaltbar).
