# BetterMaps

English manual: [README.md](README.md)

BetterMaps erweitert die Weltkarte von World of Warcraft: Forever.

- **Flugpunkte** der gezeigten Zone mit ihrem Stand je Charakter (entdeckt,
  noch nicht entdeckt, unbekannt, andere Fraktion).
- **Flugzeiten-Leiste** – im Flug zeigt eine Leiste unter der Minimap
  (verschiebbar) die Restzeit, berechnet aus den Flugpfaden des Spiels und
  kalibriert mit deinen eigenen Flügen.
- **Tieferer Karten-Zoom** – bis 4× über die Grenze des Spiels hinaus.
- **Karte folgt dir** in Städte und Gebiete mit eigener Karte.
- **Geländekarte** aus den Minimap-Kacheln unter der Zonen-, Kontinent- und
  Weltkarte – auf Wunsch als **„Nur Gelände“** ohne Blizzards gemalte Karte, mit
  goldenen Zonennamen, Stufenbereichen, Ortsnamen und Zonengrenzen – und
  **Höhlenkarten** für Höhlen und unterirdische Städte.
- **Wegpunkte** – Strg+Klick oder Mitteltaste auf die Karte, die
  Kartenmarkierung des Spiels, ein zuschaltbarer Richtungspfeil, eine
  schwebende Markierung im Ping-Stil und Teilen mit der Gruppe.
- **Laufweg zum Ziel** – eine rote Punktspur von deinem Standort zum
  Wegpunkt, zur Kartenmarkierung, zum Ziel der Quest-Suche oder zur verfolgten
  Quest, auf Weltkarte und Minikarte. Sie folgt Straßen und Gelände aus den
  Spieldaten deines Clients und macht Umwege um Wasser und Steilhänge
  (`/bmaps route`).
- **Kartenpunkte** – Transporte, Instanzeingänge und Geistheiler.
- **Zonenübergänge** – grüne Pfeile an den Wegen zwischen den Zonen.
- **Instanzkarten** – Karten von Dungeons und Schlachtzügen mit Bossen,
  Quests, eigenen Notizen und Teilen mit der Gilde; öffnen sich beim Betreten.
- **Spielerpfeil** – dein eigener Pfeil auf der Weltkarte größer (100–300 %)
  und in sieben Farben.
- **Data-Broker-Anzeige** – Zone, Unterzone und Koordinaten in Bazooka, Titan
  Panel oder ChocolateBar und im Tooltip des Minimap-Knopfs.
- **Zehn Sprachen** – folgt dem Spiel-Client oder einer Sprache deiner Wahl.

BetterMaps enthält die Karten-Funktionen des Addons GuildAtlas als eigenes
Addon. Die Geschwister-Addons sind **GuildAtlas** (Gilde, Berufe,
Namensplaketten-Symbole, Banner) und **BetterMessenger** (Messenger für
Flüstern und Chats).

## Installation

Den Ordner `BetterMaps` kopieren nach:

```
World of Warcraft\<Client-Ordner>\Interface\AddOns\BetterMaps\
```

Danach den Spiel-Client einmal ganz neu starten (neue Addon-Ordner werden nur
beim vollständigen Neustart erkannt) und in der Charakterauswahl unter
„AddOns“ prüfen, dass `BetterMaps` aktiviert ist.

## Das Hauptfenster

Öffnen mit `/bmaps` (oder `/bettermaps`), per Linksklick auf den Karten-Knopf
an der Minikarte oder über den Eintrag im Addon-Fach neben der Minikarte.
Das Fenster hat eine Seitenleiste mit diesen Seiten:

| Seite | Inhalt |
|---|---|
| Start | Kurzübersicht, die wichtigsten Befehle, Zähler des Fehlerspeichers |
| Karte | Flugpunkte, Karten-Zoom, Kartenansicht merken, nach Gebietswechsel zu mir springen, Karte folgt dir, Gelände, Höhlenkarten, Legende |
| Kartensymbole | alle Symbole von Weltkarte, Minikarte und Instanzansicht einzeln an/aus, „Alle an“, „Alle aus“, „Standard“ |
| Wegpunkte | Pfeil, Punkt auf der Minikarte, Teilen, schwebende Markierung, Ping-Stil, Ton |
| Kartenpunkte | Transporte, Instanzeingänge, Geistheiler, Punktgröße, Größe der Geistheiler-Punkte |
| Übergänge | Zonenübergangs-Pfeile, Pfeilgröße, ausgeblendete Pfeile zurückholen |
| Instanzen | Instanzkarten öffnen, Notizen aus der Gilde übernehmen |
| Einstellungen | Sprache, Minimap-Knopf, Versionshinweise, Fehlerspeicher |

Jede Einstellung wirkt sofort. `/bmaps hub <Seite>` öffnet eine Seite direkt
(`start`, `karte`, `symbole`, `wegpunkte`, `kartenpunkte`, `übergänge`, `instanzen`,
`einstellungen`; die englischen Wörter gehen ebenso). Esc schließt das
Fenster.

### Einstellung suchen

Das Suchfeld „Einstellung suchen…“ sitzt oben rechts in der Titelleiste des
Fensters und ist auf jeder Seite da. Ab einem Buchstaben erscheint darunter
eine Liste mit bis zu acht Vorschlägen: der Name der Einstellung, darunter
Seite und Abschnitt, in dem sie steht („Karte · Gelände“), und der Anfang
ihres Tooltips. Die Suche achtet nicht auf Groß- und Kleinschreibung und nicht
auf Umlaute (`gelande` und `Gelände` finden beide „Gelände“) und durchsucht
Namen, Tooltips, Seiten- und Abschnittstitel und die Wahlmöglichkeiten von
Auswahlfeldern. Bei mehreren Wörtern müssen alle passen. Zuerst kommen Namen,
die mit dem Suchtext beginnen, dann Namen, die ihn enthalten, dann Treffer in
Seite oder Abschnitt, dann Treffer im Tooltip. Auch die Seiten selbst sind
Vorschläge („Seite öffnen“).

- **Pfeil hoch/runter** bewegt die Auswahl, **Enter** wählt den markierten
  (oder den ersten) Vorschlag, **Esc** leert das Feld und schließt die Liste.
  Mit der Maus: Darüberfahren hebt hervor, ein Klick wählt.
- Die Wahl einer Einstellung öffnet ihre Seite, scrollt zu ihr und umrahmt sie
  kurz golden. Die Wahl einer Seite öffnet nur die Seite.
- Das × am rechten Ende leert das Feld; ein Klick außerhalb der Liste, ein
  Seitenwechsel oder das Schließen des Fensters schließt die Liste.
- `/bmaps suche <Text>` (englisch `/bmaps search <text>`) öffnet das Fenster,
  setzt den Text ins Feld und zeigt die Vorschläge; ohne Text bekommt nur das
  Feld den Fokus.

### Bedienung ohne Mausrad (Touch, Stream Deck, Tastatur)

Alle Listen und Seiten im Hauptfenster, im Instanzfenster (Bossliste, Beute,
Quests, Instanzauswahl) und im Fehlerprotokoll lassen sich auch ohne Mausrad
bewegen:

- **Wischen** – linke Maustaste (oder Finger) auf der Liste oder einer Zeile
  gedrückt halten und senkrecht ziehen; der Inhalt folgt dem Finger. Ein Klick
  nach einem Wisch löst keine Zeile aus, ein kurzes Tippen schon. In der
  Bossliste nimmt waagerechtes Ziehen den Boss wie gewohnt auf die Karte mit.
- **Scrollbalken anfassen** – über dem schmalen Scrollbalken der Seiten liegt
  eine 14 Pixel breite Greif-Fläche: Daumen ziehen scrollt, ein Tipp auf die
  Spur springt dorthin. Beim Darüberfahren wird der Daumen breiter.
- **Tasten** – unter *Tastenbelegungen → AddOns → BetterMaps* gibt es „Nach
  oben scrollen“, „Nach unten scrollen“, „Seite nach oben“ und „Seite nach
  unten“ (ideal für Stream-Deck-Tasten). Bewegt wird die Liste unter dem
  Mauszeiger, sonst die zuletzt benutzte. Bei offenem Hauptfenster oder
  Instanzfenster wirken Bild↑/Bild↓ auch ohne Belegung. Dazu kommt „In
  Instanzen zwischen Instanzkarte und Weltkarte wechseln“.

## Seite im Spielmenü

Spielmenü → Optionen → AddOns → BetterMaps hat einen Knopf, der das
Hauptfenster öffnet, Knöpfe für jede Seite und die Sprachwahl.

## Minimap-Knopf

- Linksklick: Hauptfenster
- Umschalt+Linksklick oder Rechtsklick: Einstellungen im Spielmenü
- Ziehen: Knopf verschieben

`/bmaps minimap` blendet ihn ein oder aus, `/bmaps minimap reset` setzt ihn
an den Standardplatz zurück, `/bmaps minimap debug` zeigt den Zustand des Knopfs (hilfreich,
falls ein anderes Addon ihn trotzdem zeigt).

## Flugpunkte auf der Weltkarte

Auf der Weltkarte erscheinen die Flugpunkte der gerade gezeigten Zone – und
zwar **alle**, die das Spiel für diese Karte kennt, also auch die noch nicht
entdeckten.

Die Lage der Punkte kommt dabei **live aus dem Spiel** (`C_TaxiMap`). Es
steckt keine von Hand gepflegte Koordinatenliste im Addon; kommt eine Zone
dazu oder verschiebt sich ein Punkt, stimmt die Anzeige ohne ein Update des
Addons.

### Warum das Addon selbst mitzählt, was entdeckt ist

Das Spiel liefert zu jedem Flugpunkt ein Feld „noch nicht entdeckt". In der
aktuellen Forever-Beta ist dieses Feld **nicht brauchbar**: dort gilt jeder
Punkt als entdeckt, auch die, die der Charakter nie angeflogen hat. Alles wäre
grün.

Deshalb führt BetterMaps eine **eigene Liste je Charakter**. Sie wird auf
zwei Wegen gefüllt:

1. **Am Flugmeister.** Wird das Flugmeister-Fenster geöffnet, liest das Addon
   die dortige Knotenliste. Jeder Punkt, den das Fenster als erreichbar oder
   als den aktuellen Standort führt, gilt ab sofort als entdeckt. Nicht
   erreichbare Punkte werden dabei **nicht** eingetragen – und eingetragene
   Punkte werden nie wieder ausgetragen. Zugleich merkt sich das Addon, dass
   dieser **Kontinent** abgeglichen wurde.
2. **Beim Entdecken.** Meldet das Spiel „Neuer Flugpunkt entdeckt", sucht das
   Addon den Flugpunkt, der der eigenen Position auf der Zonenkarte am
   nächsten liegt, und trägt ihn ein. Der neue Punkt ist damit sofort grün.

| Farbe | Bedeutung |
|---|---|
| grün | Flugpunkt ist **entdeckt** |
| gelb | Flugpunkt ist noch **nicht** entdeckt |
| weiß | **Status unbekannt** – dieser Kontinent wurde noch nie abgeglichen |
| grau | Flugpunkt der **anderen** Fraktion (hat Vorrang vor den drei anderen) |

Weiße Punkte verschwinden, sobald einmal ein **Flugmeister auf diesem
Kontinent** angesprochen wurde: danach ist jeder Punkt entweder grün oder
gelb. Das genügt einmal je Kontinent und Charakter. Beim ersten Öffnen der
Weltkarte auf einem noch nicht abgeglichenen Kontinent schreibt das Addon
einmal je Sitzung einen entsprechenden Hinweis in den Chat.

Die Liste hängt am **Charakter**, nicht am Konto (`BetterMapsCharDB` in
den `SavedVariables`), denn jeder Charakter hat seine eigenen Flugpunkte. Sie
bleibt über `/reload` und Neustart erhalten. `/bmaps flightreset` leert sie für
den gerade gespielten Charakter wieder.

Der Mauszeiger auf einem Symbol zeigt den Namen des Flugpunkts und seinen
Zustand. Geklickt wird durch das Symbol hindurch: Ziehen und Zoomen der Karte
funktioniert wie gewohnt weiter.

Standardmäßig erscheinen nur die eigenen und die neutralen Flugpunkte. Wer
auch die der Gegenseite sehen will, schaltet im Hauptfenster auf der Seite „Karte" „Auch
Flugpunkte der anderen Fraktion" ein.

Die Symbole behalten beim Zoomen ihre Größe; sie wird im Hauptfenster
zwischen 10 und 40 eingestellt.

Abschalten lässt sich die Anzeige im Hauptfenster oder mit
`/bmaps flight`. `/bmaps flights` schreibt zur Kontrolle in den Chat, welche
Karte gerade gilt, zu welchem Kontinent sie gehört, ob dieser Kontinent schon
abgeglichen ist, wie viele Knoten die Karte hat, wie viele davon angezeigt
werden und wie viele entdeckt, nicht entdeckt oder noch ohne Status sind –
dazu die ersten zehn Namen mit ihrem Zustand.

### Grenzen

- Angezeigt wird nur auf Karten, für die das Spiel überhaupt Flugpunkte
  liefert. Auf Kontinent- und Weltkarten bleibt die Anzeige deshalb je nach
  Client leer; die Zonenkarte ist der Regelfall.
- Solange ein Kontinent nicht abgeglichen ist, sind **alle** seine Punkte
  weiß. Das Addon rät nicht – es sagt lieber „unbekannt" als etwas Falsches.
- Der Abgleich am Flugmeister erfasst die Flugpunkte, die **dieser**
  Flugmeister anfliegt. Punkte auf demselben Kontinent, die von dort nicht
  erreichbar sind, bleiben deshalb gelb, bis sie entdeckt oder von einem
  anderen Flugmeister aus erreichbar sind.
- Der Abgleich beim Entdecken sucht den nächstgelegenen Punkt im Umkreis von
  etwa 8 % der Kartenbreite. Steht der Charakter beim Entdecken sehr weit vom
  Flugmeister entfernt, greift dieser Weg nicht; der Punkt wird dann beim
  nächsten Flugmeister-Besuch grün.
- Der Client zeigt Flugpunkte teilweise **selbst** an. Dann liegen zwei
  Symbole übereinander. Wen das stört, schaltet die Anzeige des Addons mit
  `/bmaps flight` ab – oder nutzt sie gerade deshalb, weil Blizzard die noch
  nicht entdeckten Punkte nicht zeigt.
- Das Addon zeichnet eigene Frames über den sichtbaren Kartenausschnitt und
  führt sie beim Zoomen und Verschieben der Karte nach. Es hängt sich nicht in
  die Pin-Verwaltung des Spiels ein. Blizzards eigene Flugpunkt-Symbole
  bleiben dadurch unberührt.
- Knoten mit gesperrten Werten oder einer Lage außerhalb der Karte werden
  übersprungen; `/bmaps flights` zählt sie als „nicht auswertbar".

## Tieferer Karten-Zoom

Die Weltkarte lässt sich weiter hineinzoomen, als das Spiel erlaubt – ähnlich
wie bei Carbonite. Die Einstellung „Karten-Zoom“ auf der Seite „Karte“ im
Hauptfenster bietet Aus / 2× / 3× / 4× (Standard 3×); `/bmaps zoom off|2|3|4`
tut dasselbe. Der Faktor bezieht sich auf die tiefste Zoomstufe des Spiels:
Bei 3× ist die tiefste Stufe dreimal so groß wie bisher. Das Addon hängt nur
zusätzliche Zoomstufen hinter die des Spiels (3 je Faktorstufe), Mausrad,
Zoomknöpfe und Verschieben funktionieren also wie gewohnt. Eine Änderung
wirkt bei offener Karte sofort, sonst beim nächsten Öffnen der Karte. Bei
starkem Zoom wird das Kartenbild weicher, weil das Spiel seine Kartenkacheln
nur hochskaliert.

Bewusste Ausnahme von der Dauerregel „keine Schreibzugriffe in Blizzards
Weltkarte“: Der Karten-Zoom hängt seine Stufen an Blizzards
`ScrollContainer.zoomLevels` an (seit 1.5.8 ohne Haken: ein unabhängiger
Kartenwächter bemerkt neu angelegte Zoomstufen im nächsten Bild; im
Gamepad-Schonmodus unterbleibt das ganz). Bei eingeschalteter Lua-Fehleranzeige kann deshalb beim
Öffnen der Karte eine harmlose „Aktion blockiert“-Meldung
(`ADDON_ACTION_BLOCKED`) erscheinen; die Karte funktioniert normal weiter. Der
Umbau aus 4.4.0/4.4.1 (Extra-Zoom ohne diesen Zugriff) ist in 4.4.2
zurückgenommen, weil Ziehen und Zoomen damit nicht zuverlässig liefen.

**Kartenansicht merken** (Schalter auf der Seite „Karte“, standardmäßig an;
`/bmaps zoom keep on|off`): Das Spiel setzt die Weltkarte bei jedem Öffnen und
bei jedem Kartenwechsel auf die Standardansicht zurück. Mit diesem Schalter
merkt sich das Addon je Karte die letzte Zoomstufe und Position und stellt sie
einen Frame nach dem Öffnen oder Kartenwechsel wieder her (über
`InstantPanAndZoom` der Karte selbst). Karten ohne gemerkte Ansicht behalten die
Standardansicht des Spiels. Im Kampf wird nichts wiederhergestellt, und ein
gleichzeitig anstehender Höhlen-Zoom hat Vorrang; sein Ergebnis wird danach
gemerkt. Änderungen in der ersten halben Sekunde nach dem Öffnen werden nicht
gespeichert, weil dann noch der Rücksprung des Spiels läuft. Seit 1.9.8 prüft
das Addon 0,2 und 0,6 Sekunden nach der Wiederherstellung nach: Hat das Spiel
den Zoom inzwischen wieder zurückgesetzt und du selbst nicht gezoomt oder
gezogen, stellt es die Ansicht erneut her (höchstens dreimal); bis diese
Nachkontrolle vorbei ist, wird nichts gespeichert, sodass der Rücksprung des
Spiels nie als deine Wahl gilt. Gemerkt werden
höchstens 150 Karten, die ältesten fallen heraus; `/bmaps zoom keep clear`
vergisst alle gemerkten Ansichten, `/bmaps zoom debug` zeigt die gemerkten
Karten, die letzte Wiederherstellung samt Nachkontrolle, die zuletzt gemerkte
und die aktuelle Ansicht.

**Nach Gebietswechsel zu mir springen** (Schalter auf der Seite „Karte“ direkt
unter „Kartenansicht merken“, standardmäßig an; `/bmaps zoom zone on|off`):
Beim Schließen merkt sich das Addon je Charakter die Ansicht und zusätzlich das
Gebiet, in dem du gerade stehst (`C_Map.GetBestMapForUnit`). Stehst du beim
nächsten Öffnen noch im selben Gebiet, kommt genau diese Ansicht zurück. Hast
du inzwischen das Gebiet gewechselt, verwirft das Addon die alte Ansicht, zeigt
die Karte deines Gebiets und zentriert sie auf deine Position
(`C_Map.GetPlayerMapPosition`) – mit der gemerkten Zoomstufe dieser Karte,
sonst mit der zuletzt benutzten Zoomdichte. Ist keine Zoomstufe bekannt, bleibt
die Standardansicht des Spiels; ist deine Position unbekannt, gilt der normale
Weg (gemerkte Ansicht der Karte). Dasselbe Zentrieren passiert bei offener
Karte, wenn „Karte folgt dir“ wegen eines Gebietswechsels die Karte wechselt.
Im Kampf, in Instanzen, im Gamepad-Schonmodus und bei anstehendem Höhlen-Zoom
wird nicht gesprungen. Der Schalter wirkt nur zusammen mit „Kartenansicht
merken“; ausgeschaltet bleibt die Ansicht vom Schließen auch nach einem
Gebietswechsel erhalten (wie bis 1.25.0). `/bmaps zoom debug` zeigt den
Schalter, die Spielerkarte jetzt und beim Schließen, den letzten
Gebietswechsel und den letzten Sprung.

## Karte folgt dir

Beim Betreten einer Stadt oder eines Gebiets mit eigener Karte zeigt die
offene Weltkarte automatisch diese Karte, beim Verlassen wieder die
Zonenkarte. Das gilt für die Innenkarten der Städte im Client: Sturmwind
(1453), Orgrimmar (1454), Eisenschmiede (1455), Donnerfels (1456), Darnassus
(1457) und Unterstadt (1458), und für jedes andere Gebiet, für das das Spiel
eine eigene Karte meldet. Das Addon fragt das Spiel kurz nach jedem
Gebietswechsel und bei offener Karte einmal pro Sekunde, welche Karte zu
deiner Position passt (`C_Map.GetBestMapForUnit`), und wechselt nur die
gezeigte Karte (`SetMapID`); selbst zoomt oder verschiebt es nichts. Ist
„Nach Gebietswechsel zu mir springen“ an (Standard), zentriert „Kartenansicht
merken“ die Karte nach einem solchen Gebietswechsel auf deine Position, auch
wenn die bisherige Kartenmitte außerhalb der neuen Karte lag. Ist „Karte folgt
dir“ aus, bleibt die offene Karte, wie sie ist.
Auch beim Öffnen der Karte prüft es im ersten Bild, ob das Spiel die
passende Karte zeigt (in Unterstadt öffnet das Spiel z. B. Tirisfal), und
schaltet bei offener Karte im Takt zurück, wenn die gezeigte Karte abweicht.
Meldet das Spiel in einer Hauptstadt nur die Zone, erkennt das Addon die
Stadtkarte am Zonen- oder Kleinkartennamen.

Hast du selbst in der Karte geblättert (anderes Gebiet, Kontinent), wartet
das Addon bis zum nächsten Gebietswechsel. Wählst du wieder deine eigene
Karte oder schließt du die Karte, ist die Sperre aufgehoben. Im Kampf wird
nicht umgeschaltet; das geschieht direkt nach dem Kampf. Die Einstellung
„Karte folgt dir“ auf der Seite „Karte“ (Standard an) und
`/bmaps switch on|off` schalten es ein und aus; `/bmaps switch debug` zeigt beste
Karte, gezeigte Karte, letzte Umschaltung und ob von Hand geblättert wurde,
außerdem die Prüfung beim Öffnen, den Rückfall über den Stadtnamen und die
Zahl der Umschaltungen seit Login.

## Gamepad-Schonmodus

Wird ein Controller benutzt, schaltet das Spiel beim Öffnen und Schließen von
Fenstern den Gamepad-Cursor um und blockiert diese Umschaltung („blocked from
an action only available to the Blizzard UI“), wenn ein Addon vorher die
Weltkarte angefasst hat. Der Schalter „Gamepad-Schonmodus“ auf der Seite
„Karte“ (standardmäßig an) überlässt die Weltkarte deshalb dem Spiel: Die Karte
wird auf dem spieleigenen Weg geöffnet, Klicks auf Übergangspfeile und
Instanzpunkte öffnen die Zielkarte über das Spiel, und feinerer Zoom,
Kartenansicht merken, Höhlen-Zoom und „Karte folgt dir“ pausieren.

Der Modus wirkt nur, wenn tatsächlich ein Controller benutzt wird – die
eingeschaltete Gamepad-Unterstützung des Spiels allein genügt nicht. Als
benutzt gilt ein Controller, sobald das Spiel ihn als aktiv meldet oder
Gamepad-Cursorsteuerung, Gamepad-Freelook oder eine anstehende
Cursor-Umschaltung erkannt wird. BetterMaps merkt sich das bis zum Ende der
Sitzung und für den nächsten Login, damit Controller-Spieler ab dem Start
geschützt sind; nach einer ganzen Sitzung ohne Controller wirkt der Modus nicht
mehr. Setzt der Modus mitten in der Sitzung ein, bleiben bereits angelegte
feinere Zoomstufen bis zum nächsten /reload. Unabhängig vom Schalter öffnet
BetterMaps die Weltkarte und die Optionen nie selbst, solange beim Spiel eine
Gamepad-Cursor-Umschaltung ansteht.

Seit 1.5.13 zeigt BetterMaps im Gamepad-Modus auf der Weltkarte nur noch die
Geländekarte; alles andere (Punkte, Zonen-Info, Höhlen, Tooltips, feinerer Zoom,
„Ansicht merken“, „Karte folgt dir“, Kartenwechsel) bleibt dort aus, weil der
Forever-Client im Gamepad-Modus sonst die Gamepad-Steuerung blockiert und
einfriert. `/bmaps gamepad gelaende an|aus` schaltet die Geländekarte im
Gamepad-Modus. Im Maus-Modus ist alles wie gewohnt.

Seit 1.5.5 erkennt BetterMaps den Gamepad-Modus des Spiels auch ohne
angeschlossenen Controller an Blizzards Gamepad-Aktionsleiste (seit 1.5.6:
war sie in der Sitzung einmal sichtbar, bleibt der Schonmodus bis zum
nächsten /reload; gibt es die Leiste und war sie nie sichtbar, ruht der
Schonmodus, damit der Mauszoom bleibt). Im Schonmodus
setzt, löscht oder verfolgt BetterMaps die Kartenmarkierung des Spiels nicht
mehr selbst (Pfeil, Minikarten-Punkt und Teilen laufen weiter); eine im Spiel
gesetzte Markierung wird weiterhin übernommen. Grund: Diese Aufrufe lösen die
Gamepad-Leiste des Spiels unter der Kennung von BetterMaps aus, beim Schließen
der Karte wurde dann `SetPreferredGamepadInteractTarget()` verboten und das
Spiel fror ein.

Seit 1.5.4 wirkt der Modus außerdem sofort ab dem Laden, sobald ein Controller
angeschlossen ist (auch nach einem Absturz, bei dem nichts gespeichert wurde),
und beim Anstecken eines Controllers während der Sitzung.

`/bmaps gamepad on|off` schaltet ihn ein und aus; `/bmaps gamepad immer` lässt
ihn ohne jede Erkennung wirken (einmal mit Maus und Tastatur einstellen, danach
mit Controller spielen). `/bmaps gamepad` zeigt, ob die Gamepad-Unterstützung
des Spiels an ist, ob ein Controller benutzt wurde (diese oder letzte Sitzung),
wie viele Controller angeschlossen sind, ob eine Cursor-Umschaltung ansteht und
ob der Modus wirkt.

## Zonen-Info

Fährst du auf der Kontinentkarte mit der Maus über eine Zone oder hast du eine
Zonenkarte offen und die Maus über der Karte, zeigt BetterMaps unter dem
Zonennamen des Spiels bis zu drei Zeilen: den Stufenbereich der Zone
(eingefärbt nach deiner Stufe: rot darunter, gelb im Bereich, grün bis 4 Stufen
darüber, grau darüber hinaus), die empfohlene Einstiegsstufe (nicht in
Startgebieten) und den Angel-Bereich – von der Mindestfertigkeit zum Auswerfen
bis zu der Fertigkeit, ab der kein Fisch mehr entkommt. Die Werte sind eine
gepflegte Tabelle mit den klassischen Bereichen; Zonen ohne Daten zeigen
nichts. Der Schalter „Zonen-Info auf der Karte“ auf der Seite „Karte“
(standardmäßig an) und `/bmaps zones on|off` schalten sie ein und aus;
`/bmaps zones` zeigt den Stand und die Anzahl der Zonen mit Daten.

## Geländekarte

Beim Hineinzoomen legt das Addon die Minimap-Kacheln des Spiels unter die
Weltkarte: Statt der gemalten Zonenkarte sieht man jedes Haus, jeden Weg und
jeden Fluss. Die Einstellung „Gelände“ auf der Seite „Karte“ im Hauptfenster
bietet Aus / Beim Hineinzoomen (Standard) / Immer / Nur Gelände; `/bmaps terrain
off|zoom|always|only` tut dasselbe. Wie Sturmwind zeigt die Geländekarte auch das
Innere von Eisenschmiede: Die Stadt ist fest in die Geländekacheln eingearbeitet
statt als eigene Höhlenkarte darübergelegt.

- **Beim Hineinzoomen**: Das Gelände blendet sich weich ein, sobald die Karte
  die tiefste Zoomstufe des Spiels erreicht, und bleibt über die Zusatzstufen
  des tieferen Karten-Zooms hinweg sichtbar.
- **Immer**: Das Gelände erscheint auf jeder Karte bis hinauf zur
  Azeroth-Weltkarte (beide Kontinente nebeneinander), solange die Karte
  höchstens 1200 echte Kacheln hat; größere Karten laden nur den Ausschnitt
  mit drei Kacheln Rand.
- **Nur Gelände** (seit 1.9.0): wie „Immer“, aber Blizzards gemalte Karte
  verschwindet vollständig – Satellitenbild auf dunkelblauem Grund
  (RGB 18/36/50), unabhängig von den beiden Reglern.
- **Kartenansicht-Knopf** (seit 1.24.0): Der kleine runde Knopf unten links
  in der Karte schaltet mit jedem Klick durch drei Ansichten – normale Karte
  (Blizzards Karte mit allen BetterMaps-Symbolen) → Gelände beim
  Hineinzoomen → nur Gelände → normale Karte. Eine Legende über dem Knopf
  zeigt die aktive Ansicht (weiß mit goldenem Punkt); ein Klick auf eine
  Zeile wählt diese Ansicht direkt. Die Legende erscheint, solange die Maus
  über Knopf oder Legende ist, und 2,5 Sekunden nach einem Klick, nie in der
  Instanzansicht. Der Tooltip nennt aktive und nächste Ansicht; das Symbol
  wechselt mit der Ansicht. Von „Immer“ (nur in den Einstellungen wählbar)
  führt der nächste Klick zur normalen Karte. `/bmaps terrain toggle` und die
  Tastenbelegung „Kartenansicht wechseln“ (Tastaturbelegung → AddOns →
  BetterMaps, standardmäßig ohne Taste) schalten ebenso im Kreis.
- **Beschriftung** (seit 1.9.0): Zonennamen groß in goldenen
  Großbuchstaben mit dunklem Rand, darunter der Stufenbereich in
  Fraktionsfarbe (blau Allianz, rot Horde, gelb umkämpft); Hauptstädte
  golden. Beim Hineinzoomen kommen die Ortsnamen kleiner in Creme-Weiß dazu;
  überlappende Ortsnamen werden weggelassen. Seit 1.9.8 werden die Namen beim
  Hineinzoomen kleiner: Bildschirmgröße = Grundgröße × (1 − Anteil ×
  Zoomstufe), ganz hineingezoomt mit dem Standard 50 % also halb so groß,
  nie kleiner als 6. Regler „Namen beim Hineinzoomen verkleinern (%)“ unter
  den Größenreglern (0–80 %, 0 = immer gleich groß) oder `/bmaps labels zoom
  <0–80>`. Auf der Weltkarte stehen nur die Zonennamen.
  **Zonengrenzen** zeichnet BetterMaps auf Wunsch als weiße Linien
  (Standard aus, nicht auf der Weltkarte). Schalter „Zonennamen“,
  „Ortsnamen“, „Stufenbereiche“, „Zonengrenzen“ im Abschnitt „Gelände“ oder
  `/bmaps labels zones|subs|levels|outlines on|off`; `/bmaps labels debug`
  zeigt den Stand. Die Namen kommen aus `MapZoneLabels.lua`, die Grenzen aus
  `MapOutlines.lua` (Clientdaten); Gasthäuser und Händler stehen nicht in den
  Clientdaten und fehlen deshalb bewusst.
  Schriftgröße: Regler „Zonen- und Städtenamen – Größe“ und „Ortsnamen –
  Größe“ (50–200 %, Standard 100 %) oder `/bmaps labels size zones|subs
  <50–200>`. Auf der Weltkarte erscheinen die Zonennamen etwas kleiner;
  überlappende Zonennamen werden dort um eine Zeile versetzt oder weggelassen
  (Startgebiete zuerst). Küstenmasken (1.9.1) schneiden Küstenkacheln entlang
  der echten Küstenlinie zu.
- **Kartenfenster-Größe:** Am Griff unten rechts am Kartenfenster ziehen
  macht das Fenster größer oder kleiner – die Karte skaliert mit (50–200 %).
  Regler „Kartenfenster – Größe“, Knopf „Zurücksetzen (100 %)“ und Schalter
  „Griff zum Ziehen anzeigen“ auf der Seite Karte oder `/bmaps scale
  <50–200>|reset|on|off`. Die maximierte Karte bleibt unberührt; im Kampf wird
  die Größe erst danach übernommen. Beschriftung und Zonengrenzen behalten
  dabei ihre eingestellte Bildschirmgröße (seit 1.9.2): Ein größeres Fenster
  bietet mehr Platz, dadurch werden weniger Namen ausgelassen; während des
  Ziehens am Griff zieht die Beschriftung in kurzen Schritten nach.
  `/bmaps labels debug` zeigt die Fenster-Skala. Den Griff gibt es nur im
  Fenstermodus; im Vollbild (Blizzards Maximieren-Knopf) ist die Karte
  bereits maximal groß.
- **Vollbild ohne schwarze Balken** (seit 1.9.5): Bei maximierter Karte werden
  die schwarzen Balken links und rechts der Karte durchsichtig, sodass die
  Spielwelt daneben sichtbar bleibt. Karte, Rahmen und Knöpfe bleiben wie sie
  sind; Klicks neben die Karte gehen weiterhin nicht in die Spielwelt.
  Schalter „Vollbild: schwarzen Rand ausblenden“ auf der Seite Karte
  (standardmäßig an) oder `/bmaps blackout an|aus|umschalten`
  (`/bmaps blackout debug` zur Diagnose).
- **Knopf „Meine Position“** (seit 1.12.0): Rechts neben dem runden
  Gelände-Knopf unten links sitzt ein zweiter runder Knopf mit dem
  Spielerpfeil. Ein Klick zentriert die Karte auf deine Position; stehst du
  auf einer anderen Karte, wechselt sie dorthin. Hineingezoomt bleibt der
  Zoom, ganz herausgezoomt nimmt BetterMaps die gemerkte Zoomdichte oder eine
  mittlere Stufe. Setzt das Spiel den Zoom nach dem Kartenwechsel zurück, wird
  die Ansicht sofort wiederhergestellt. Im Kampf nur ein Hinweis, im
  Gamepad-Schonmodus nichts; in Instanzen nur der Kartenwechsel; in der
  Dungeon-Ansicht ausgeblendet. Schalter „Knopf „Meine Position“ an der
  Weltkarte“ auf der Seite Karte (standardmäßig an), `/bmaps standort`
  (Alias `locate`), `/bmaps standort an|aus|umschalten|debug` und die
  Tastenbelegung „Karte auf meine Position“ (Tastaturbelegung → AddOns →
  BetterMaps, standardmäßig ohne Taste). Rechts daneben sitzt seit 1.19.0 der
  Knopf „Verfolgen“ (siehe unten).
- Das Gelände liegt über dem Kartenbild und der Erkundungs-Überlagerung des
  Spiels, aber unter allen Kartensymbolen (Quests, Flugpunkte,
  Symbole anderer Addons).
- Es zeigt auch **unerforschte Gebiete**: Die Minimap-Kacheln kennen keinen
  Erkundungsnebel.
- Die Kacheln stammen aus der Datei `MapTiles.lua` (Liste der
  Kachel-Datei-IDs je Kontinent). Ihr Datenstand gehört zu einem Spielpatch;
  neue oder geänderte Gebiete nach einem Patch erscheinen erst mit einer
  aktualisierten Liste. Wo die Liste keine Kachel hat (offenes Meer), zeigt
  sich der dunkle Untergrund.
- **Dunkler Untergrund und weiche Ränder** (seit 1.8.1): Ein dunkler,
  blaugrauer Untergrund deckt die gemalte Karte unter dem Gelände ab; Meer und
  Ränder der Kachelfläche stoßen dadurch nicht mehr mit harten schwarzen Kanten
  an die bunte Karte. Kacheln neben einer fehlenden Kachel laufen weich in den
  Untergrund aus. Der Regler „Untergrund abdunkeln“ (0–100 %, Standard 100 %)
  legt fest, wie stark die gemalte Karte abgedeckt wird; bei 0 % liegt das
  Gelände wie früher direkt auf der gemalten Karte, ohne weiche Ränder.
  „Deckkraft der Geländekarte“ (20–100 %, Standard 100 %) macht die ganze
  Geländeebene durchscheinend. Beide Regler stehen im Abschnitt „Gelände“ der
  Seite „Karte“ und wirken sofort.
- Zoomt man wieder unter die Schwelle heraus, blendet sich das Gelände in
  0,3 Sekunden aus, statt schlagartig zu verschwinden.
- **Flüssig beim Ziehen und Zoomen** (seit 1.9.4): Beim Öffnen einer Karte
  legt BetterMaps alle Kacheln der Karte einmal an – zuerst den sichtbaren
  Ausschnitt, den Rest in Schritten über die nächsten Bilder. Danach laufen
  die Kacheln beim Ziehen und Zoomen einfach mit der Karte mit, ohne
  Nachladen. Beim Zoomen wird nur die Beschriftung in kurzen Abständen
  angepasst. Beim Umschalten von Modus oder Zoomschwelle bleiben die Kacheln
  geladen und erscheinen sofort wieder.
- `/bmaps terrain debug` zeigt Karte, Kontinent-Instanz, Datenstand, Zahl der
  sichtbaren und gezeichneten Kacheln, Skala und Schwelle, die Frame-Ebenen
  und die Kachel unter der eigenen Figur.
- **Karten-Vorladen** (seit 1.14.0, drei Stufen seit 1.36.0): BetterMaps lädt
  Geländekacheln im Hintergrund vor, damit die Geländekarte beim Öffnen sofort
  steht. Das Spiel holt eine Kacheldatei erst, wenn sie tatsächlich gezeichnet
  wird; deshalb zeichnet BetterMaps jede Kachel einmal winzig und praktisch
  unsichtbar in der Bildschirmecke und fragt beim Spiel nach, ob sie angekommen
  ist. Auswahl „Karten-Vorladen“ im Abschnitt „Gelände“ der Seite „Karte“:
  - **Umgebung** (Standard): nur die Kacheln rund um dich auf deinem Kontinent,
    nächste zuerst, höchstens 300. Erst 5 Sekunden nach einem Ladebildschirm,
    neu nur bei einem Gebietswechsel (nicht bei jedem Untergebiet), höchstens 4
    Kacheln pro Bild und nur, wenn das letzte Bild flüssig war (unter 1/30 s),
    nie im Kampf und nicht im Flug. Bei geschlossener Karte behält BetterMaps
    höchstens 300 zusätzliche Kacheln; alle anderen Texturen werden 2 Sekunden
    nach dem Schließen geleert, damit das Spiel den Grafikspeicher freigeben
    kann.
  - **Alles**: das Verhalten bis 1.35 – beide Kontinente, bis 2600 Kacheln, aber
    ebenfalls gedrosselt (höchstens 8 pro Bild, gleiche Bedingungen). Braucht
    viel Grafikspeicher, nur für starke Rechner.
  - **Aus**: nichts vorladen; die Kacheln laden beim Öffnen der Karte, unten
    mittig steht dann „Kacheln werden geladen: x/y – nur beim ersten Mal“ (nie
    in der Instanzansicht). Eine Minute nach dem Schließen der Karte werden
    alle zusätzlich gehaltenen Texturen geleert.

  Sind beim Öffnen der Karte alle ihre Kacheln geladen, baut sie sich in einem
  Schritt auf und erscheint ohne Einblenden. Höchstens 48 Kacheln gleichzeitig
  in Arbeit, im Gamepad-Schonmodus nichts. Schalter „Geländekacheln im Speicher
  behalten“ (an) wirkt innerhalb dieser Grenzen. Befehle:
  `/bmaps vorladen aus|umgebung|alles|jetzt` (Alias `preload`, englisch
  `off|near|all|now`; `an` = umgebung, `umschalten` wechselt zwischen aus und
  umgebung); `/bmaps vorladen debug` zeigt Stufe, Zustand, Warteschlange,
  gehaltene und geleerte Texturen, „geladen laut Spiel“, Kacheln in Arbeit und
  Hänger, geladen/gesamt je Kontinent sowie Treffer/Fehlschläge.
- **Leerlauf** (seit 1.36.0): Bei geschlossener Weltkarte und ohne Wegpunkt,
  Laufweg oder Flug läuft von BetterMaps nur noch ein einziger Bild-Takt, der
  in fast allen Bildern nach einem Zählervergleich zurückkehrt und zweimal pro
  Sekunde kurz nachsieht. Alle anderen Treiber schlafen und werden gezielt
  geweckt (Karte öffnen, Wegpunkt setzen, Gebietswechsel). `/bmaps perf 5`
  misst alle Treiber getrennt nach „Karte geschlossen“ und „Karte offen“ und
  nennt Addon-Speicher, gehaltene Geländetexturen und die Vorlade-Stufe – die
  Zeilen stehen auch im Fehlerspeicher (`/bmaps errors show`) zum Weitergeben.

### Verfolgen

Seit 1.19.0 sitzt rechts neben „Meine Position“ ein dritter runder Knopf mit
Fadenkreuz: „Verfolgen“. Er ist für alle, die die Karte immer auf sich selbst
haben wollen, ohne bei jedem Öffnen „Meine Position“ zu drücken.

- **Beim Öffnen der Karte** stellt sie sich einmal wie nach einem Klick auf
  „Meine Position“ auf dich: Wechsel auf die Karte, auf der du stehst, und
  zentriert auf deine Position – ohne Meldung im Chat.
- **Solange die Karte offen ist,** läuft sie mit dir mit: Etwa viermal pro
  Sekunde prüft BetterMaps deine Position und zieht die Mitte nach, sobald du
  dich bewegst. Der Zoom wird dabei nie verändert.
- **Andere Karte:** Blätterst du auf eine andere Zone oder einen Kontinent,
  bleibt die Karte dort; die Verfolgung wirkt nur, solange die Karte zeigt,
  auf der du stehst. Beim nächsten Öffnen geht es wieder zu dir.
- **Ziehen pausiert:** Ziehst du die Karte mit der Maus, pausiert die
  Verfolgung bis zum Schließen der Karte. Ein Klick auf den Knopf oder auf
  „Meine Position“ nimmt sie sofort wieder auf und zentriert; ein Klick auf
  „Verfolgen“ bei laufender Verfolgung schaltet sie aus.
- **Mausrad:** Bei aktiver Verfolgung zoomt das Mausrad auf deine Figur statt
  auf den Mauszeiger, damit du in der Mitte bleibst. Pausiert oder
  ausgeschaltet zoomt es wie gewohnt auf den Mauszeiger.
- **Drei Zustände:** aus (wie die anderen runden Knöpfe), an (grüner Ring wie
  der Wegpunkt-Punkt, Symbol leicht grün getönt), pausiert (grüner Ring, Symbol
  halb durchsichtig). Der Tooltip nennt den Zustand.
- Im Kampf, im Gamepad-Schonmodus und wo deine Position nicht bekannt ist
  (z. B. in Instanzen), wartet die Verfolgung still. Ein Klick auf den Knopf im
  Gamepad-Schonmodus bringt den bekannten Hinweis.
- Der Knopf ist sichtbar wie „Meine Position“: Mit dessen Schalter oder
  `/bmaps standort aus` verschwinden beide, in der Dungeon-Ansicht ebenso.
- „Kartenansicht merken“ bleibt für den Zoom zuständig; die Ansichten, die die
  Verfolgung einstellt, werden nicht als deine Wahl gemerkt.
- **Standardmäßig aus**, damit die gemerkte Kartenansicht niemanden
  überrascht. Der Zustand bleibt gespeichert. Schalter „Meine Position auf der
  Weltkarte verfolgen“ auf der Seite Karte im Abschnitt Kartenfenster (direkt
  unter dem Schalter für den Knopf „Meine Position“),
  `/bmaps standort verfolgen an|aus|umschalten` (englisch
  `/bmaps locate follow on|off|toggle`) und die Tastenbelegung „Meine Position
  auf der Karte verfolgen (an/aus)“ (Tastaturbelegung → AddOns → BetterMaps,
  standardmäßig ohne Taste). `/bmaps standort debug` zeigt zusätzlich, ob die
  Verfolgung an ist, ob sie pausiert, wie oft sie zentriert hat und wann
  zuletzt.

## Unerforschte Gebiete

BetterMaps zeigt auf Zonenkarten auch die Gebiete, die du noch nicht erkundet
hast – ähnlich wie Leatrix Maps, MapUtils oder OpenMap, aber ohne Eingriff in
Blizzards Kartensymbole. Die Einstellung „Unerforschte Gebiete“ hat drei
Stufen:

- **Aufdecken** (Standard): Auf der normalen Weltkarte werden unerforschte
  Gebiete mit ihren Kartenbildern vollständig gezeichnet, ohne Abdunkelung –
  die Karte sieht aus, als wärst du schon überall gewesen. Auf der
  Geländekarte zeichnet BetterMaps nichts, das Gelände zeigt ohnehin alles.
- **Aufdecken und abdunkeln:** Auf der normalen Weltkarte aufgedeckt, aber
  dunkler gezeichnet; auf der Geländekarte liegen die unerforschten Gebiete in
  ihrer genauen Form leicht dunkler über dem Gelände.
- **Wie Blizzard (leer):** BetterMaps zeichnet nichts; die normale Weltkarte
  bleibt dort leer, wo du noch nicht warst, die Geländekarte zeigt alles.
- Sobald du ein Gebiet erkundest, wird es sofort normal dargestellt.
- Nur auf Zonenkarten, nicht auf Kontinent-, Welt- oder Instanzkarten; in der
  Dungeon-Ansicht und im Gamepad-Schonmodus ruht die Funktion. Beschriftungen,
  Höhlenkarten und alle Kartensymbole liegen weiter darüber.
- Deckt Leatrix Maps, MapUtils oder OpenMap die Karte bereits auf, zeichnet
  BetterMaps auf der Blizzard-Karte nichts zusätzlich; auf der Geländekarte
  gilt weiter die eigene Einstellung.
- Die Gebietsformen stammen aus den Spieldaten des Clients
  (`MapExploration.lua`, erzeugt mit `werkzeuge/unerforscht-auslesen.py`).
- Auswahl „Unerforschte Gebiete“ (Standard „Aufdecken“) und Regler „Stärke
  der Abdunkelung“ (10–80 %, Standard 35 %, wirkt nur bei „Aufdecken und
  abdunkeln“) im Abschnitt „Gelände“ der Seite „Karte“;
  `/bmaps unerforscht anzeigen|abdunkeln|ausblenden|umschalten` (`an` =
  abdunkeln, `aus` = wie Blizzard, `umschalten` wechselt der Reihe nach),
  `/bmaps unerforscht stärke <10-80>` (Alias `unexplored`),
  `/bmaps unerforscht debug` für Stufe, Karte, Kartenbild, Ebene, Flächen,
  Texturen und Darstellung.

## Höhlenkarten

Höhlen, Minen und Grabhügel erscheinen auf der Zonenkarte meist nur als
Felsen. Das Addon zeichnet ihr Inneres aus den Minimap-Kacheln des Spiels
für diese Gebäude auf die Zonenkarte, an der richtigen Stelle und richtig
gedreht. Die Einstellung „Höhlenkarten“ auf der Seite „Karte“ des
Hauptfensters bietet Aus / In der Höhle (Standard) / Immer;
`/bmaps caves off|inside|always` tut dasselbe.

- **In der Höhle**: Es wird nur die Höhle gezeichnet, in der du stehst. Als
  „drin“ gilt, wenn der Gebietsname der Minimap zur Höhle passt (in der Nähe
  des Eingangs) oder wenn deine Position im Umriss der Höhle liegt und das
  Spiel dich als „drinnen“ führt.
- **Immer**: Alle Höhlen auf der offenen Zonenkarte werden gezeichnet
  (höchstens 60 Höhlen und 600 Kacheln je Karte, darüber die dir nächsten).
- **Beim Betreten auf die Höhle zoomen** (Standard an): Betrittst du eine
  Höhle bei offener Karte oder öffnest du die Karte in einer Höhle, zoomt die
  Karte einmal so, dass die Höhle etwa 60 % des Ausschnitts füllt. Nicht im
  Kampf; `/bmaps caves zoom on|off`. Beim nächsten Kartenwechsel setzt das
  Spiel diesen Zoom zurück; mit „Kartenansicht merken“ (siehe Karten-Zoom)
  bleibt die Ansicht über Kartenwechsel erhalten.
- Auf Blizzards tiefster Zoomstufe steht am oberen Rand der Höhle ein kleines
  gelbes Namensschild.
- **Draufsicht, alle Stockwerke**: Die Kacheln sind eine Ansicht von oben.
  Höhlen mit mehreren Stockwerken zeigen alle Ebenen übereinander (untere
  zuerst); sich kreuzende Gänge lassen sich nicht nach Höhe unterscheiden.
- **Stockwerke** (Standard Alle / Oberes hervorheben,
  `/bmaps caves floors all|top`): Bei „Oberes hervorheben“ werden Kacheln, die
  von einer Kachel einer höheren Gruppe überdeckt werden, abgeblendet, die
  übrigen voll darüber gezeichnet. Die Gruppennummer ist nur eine Näherung
  für die Höhe.
- **Unterstadt** gilt als Innenraum: Auf ihrer Stadtkarte wird das Innere
  immer aus den Minimap-Kacheln gezeichnet (außer bei Aus), ohne Deckel
  60/600, und die Geländekacheln der Oberfläche entfallen. Auf Tirisfal gelten
  die normalen Regeln. Eisenschmiede ist keine Höhlenkarte mehr, sondern Teil
  der Geländekarte (siehe dort). „In der
  Stadt“ gilt, wenn Kleinkarten- oder Zonenname passen; bei Stadt-Innenräumen
  zoomt die Karte nicht.
- **Viertelnamen in Städten** (Standard an): Die Innenansicht von Unterstadt
  beschriftet die Viertel jeweils in ihrer Mitte, in der
  Addon-Sprache und schwarz umrandet; die Schrift behält beim Zoomen ihre
  Größe. Schalter „Viertelnamen in Städten“ auf der Seite „Karte“ oder
  `/bmaps caves labels on|off`. Namen und Positionen stammen aus den Spieldaten.
- Enthalten sind Höhlen, Minen, Grabhügel und andere benannte Innenräume mit
  Minimap-Kacheln auf den offenen Kontinenten; von den Hauptstädten nur
  Unterstadt und Eisenschmiede. Seit 1.6.2 gehören auch die 13 Eingangshöhlen
  der Instanzen dazu (z. B. Höhlen des Wehklagens, Todesminen, Gnomeregan,
  Maraudon); ihr Namensschild nennt zusätzlich „Eingang: <Instanz>“. Die Daten stammen aus der Datei `MapCaves.lua`; ihr
  Datenstand gehört zu einem Spiel-Patch (sichtbar auf der Seite „Karte“ und
  mit `/bmaps caves`).
- Erscheint eine Höhle im Spiel gespiegelt oder falsch herum gedreht, kehrt
  `/bmaps caves flip` die Drehrichtung um (gespeichert je Account; erneut
  eingeben macht es rückgängig).
- `/bmaps caves debug` zeigt Datenstand, Zahl der Höhlen dieser Instanz, die
  aktuelle Höhle mit Regel und Abstand, gezeichnete Höhlen und Kacheln, die
  Frame-Ebenen, die Drehrichtung und die letzte Zoom-Aktion, dazu ob die
  offene Karte eine Stadtkarte ist, ob die Oberfläche ausgeblendet ist und
  die Stockwerk-Einstellung.

## Wegpunkte

Ein Wegpunkt setzt die **Kartenmarkierung des Spiels** – denselben Pin, den
das Spiel selbst auf Weltkarte, Minikarte und als schwebende Markierung in
der Welt zeigt (verfolgt, also mit Entfernung am Bildschirmrand). Dazu gibt
es auf Wunsch einen zusätzlichen Richtungspfeil wie bei Questie.

- **Wegpunkt setzen**: Strg+Linksklick irgendwo auf die Weltkarte (Titel ist
  die Zone unter der Maus), Klick auf einen Kartenpunkt (siehe
  „Kartenpunkte“) oder `/bmaps way 52.3 41.8` (Prozent-Koordinaten der Karte,
  auf der du stehst; Komma geht auch). **Mittlere Maustaste oder
  Strg+Linksklick** setzen den Wegpunkt überall auf der Weltkarte: auf
  freier Fläche an der Mausposition (Titel = Gebiet unter der Maus), auf
  einem Symbol genau dort mit dem Namen des Symbols (Quest-Symbol, Ort,
  Flugpunkt, Quest-Suche, Kartenpunkt, Questpunkt, Übergang; bei Quests der
  Questname). Im Chat steht „Markierung gesetzt: <Titel>“ (Mitteltaste) bzw.
  „Wegpunkt gesetzt: <Titel>“ (Strg+Klick). Strg+Linksklick auf einen
  Übergang setzt den Wegpunkt, statt die Karte zu wechseln. Gezählt wird nur
  ein kurzer Klick (innerhalb von 0,6 Sekunden losgelassen, die Maus höchstens
  6 Pixel bewegt); Ziehen und Schwenken setzen nichts. BetterMaps liest die
  Tasten per Abfrage, solange die Weltkarte offen ist, und funktioniert so
  auch, wenn ein Symbol den Klick verschluckt; Links- und Rechtsklick ohne
  Strg bleiben unverändert, Bedienelemente auf und neben der Karte lösen
  nichts aus, die Kartenmarkierung des Spiels behandelt das Spiel selbst,
  und der Kartenausschnitt ändert sich nie. BetterMaps-eigene Symbole
  verarbeiten Mitteltaste und Strg+Klick selbst. Es gibt immer einen Wegpunkt; ein
  neuer ersetzt den alten. Er wird für das Konto gespeichert und übersteht
  `/reload` und Ausloggen (die Spiel-Markierung wird dann wieder gesetzt).
- **Kartenmarkierung des Spiels**: wird immer gesetzt und verfolgt, wo die
  Karte sie erlaubt. Erlaubt die angezeigte Karte keine Markierung (etwa ein
  Kontinent), rechnet BetterMaps die Stelle auf die Zonen- oder Elternkarte
  um; geht auch das nicht, sagt eine Chatzeile das, und Pfeil und
  Minikarten-Punkt von BetterMaps bleiben gesetzt. Verhindert eine
  Einstellung die Markierung („Spiel-Wegpunkt mitsetzen“ aus, Wegpunkt-System
  Naowh Forever, Gamepad-Schonmodus), sagt BetterMaps beim ersten
  ausdrücklichen Klick der Sitzung, welche. Setzt oder löscht du die Markierung über die
  Spieloberfläche (etwa per Strg+Klick auf die Karte), übernimmt das Addon
  sie nur intern (Pfeil, Ton, Teilen mit der Gruppe) und setzt sie nie neu –
  so bleibt Blizzards Pin unberührt und Umschalt+Klick darauf (in den Chat
  posten) funktioniert weiter. Bei Markierungen, die BetterMaps selbst
  gesetzt hat, fügt Umschalt+Klick auf den Pin den Link in die offene
  Chat-Eingabezeile ein (oder öffnet den Chat damit); hat das Spiel ihn schon
  eingefügt, kommt er nicht doppelt. Nur wo das Spiel keine
  Markierung erlaubt (etwa in manchen Instanzen), zeichnet das Addon einen
  eigenen grünen Punkt auf Welt- und Minikarte – sonst gäbe es doppelte
  Punkte.
- **Zusätzlicher Richtungspfeil** (Standard aus, Seite
  „Wegpunkte“): ein kleines Fenster (frei verschiebbar, die Position bleibt
  gespeichert) zeigt relativ zu deiner Blickrichtung grün zum Wegpunkt,
  darunter Titel und Entfernung („m“; das Spiel rechnet in Yards, die Zahl
  ist dieselbe). Auf einem anderen Kontinent wird der Pfeil grau und zeigt
  „anderer Kontinent“. Mit „Pfeil auch ohne Wegpunkt anzeigen“ (Standard an)
  bleibt der Pfeil immer sichtbar: ohne Ziel grau, nach Norden ausgerichtet
  wie ein Kompass, mit „Kein Wegpunkt“ und „Strg+Klick auf die Karte“. Wo
  das Spiel Blickrichtung oder Position nicht verrät, steht ein Hinweis da.
  Lädt die Pfeilgrafik des Addons nicht, nimmt der Pfeil Spielgrafiken
  (`Navigation-Tracked-Arrow`, `NPE_ArrowUp`, zuletzt einen Kreis ohne
  Drehung) oder einen Textpfeil.
- **Ankunft**: näher als 15 Yards wird der Pfeil zum Zielkreis mit
  „Angekommen“; mit „Bei Ankunft löschen“ (Standard an) verschwindet der
  Wegpunkt 5 Sekunden später. Rechtsklick auf den Pfeil löscht ihn sofort.
- **Einstellungen** auf der Seite „Wegpunkte“ im Hauptfenster: zusätzlicher Richtungspfeil an/aus, Pfeil auch ohne Wegpunkt,
  Pfeilgröße (60–160 %), „Wegpunkt auf der Weltkarte (grüner Punkt)“
  (Standard an; aus = BetterMaps zeichnet seinen grünen Punkt nicht mehr auf
  die Weltkarte, etwa wenn er sich mit Symbolen von Quest-Helfern oder anderen
  Wegpunkt-Addons überlagert – Pfeil, Minikarten-Punkt, Laufweg, Teilen und
  die Kartenmarkierung des Spiels bleiben), eigener Punkt auf der Minikarte
  (nur wenn das Spiel keine Markierung setzen kann), bei Ankunft löschen, schwebende Markierung
  immer zeigen, Ton beim Setzen und Löschen, Markierung im Ping-Stil, dazu
  der Knopf „Wegpunkt löschen“.
- **Ton** (Schalter „Ton beim Setzen und Löschen“, Standard an): Setzen eines
  Wegpunkts (Klick, Strg+Klick, Umschalt+Klick auf einen Übergang,
  `/bmaps way`) und Übernahme aus der Gruppe spielen den Markierungs-Ton des
  Spiels (`UI_MAP_WAYPOINT_SUPER_TRACK_ON`, sonst `UI_MAP_WAYPOINT_CLICK`,
  zuletzt `IG_MAINMENU_OPTION_CHECKBOX_ON`), Löschen spielt
  `UI_MAP_WAYPOINT_REMOVE` (sonst `IG_MAINMENU_OPTION_CHECKBOX_OFF`) – wie
  beim Ping- und Markierungssystem von MapUtils. Das Wiederherstellen nach
  `/reload` bleibt still; `/bmaps way debug` nennt die verwendeten
  Ton-Schlüssel.
- `/bmaps way` zeigt Wegpunkt und Entfernung, `/bmaps way clear` löscht ihn
  samt Spiel-Markierung, `/bmaps way debug` zeigt Spielerposition,
  Minikarten-Zoom und -Radius, die verwendeten Grafiken sowie, ob eine
  Spiel-Markierung vorhanden ist, ob die offene Karte sie erlaubt und ob sie
  verfolgt wird, woher die Markierung stammt (von BetterMaps / vom Spiel
  gesetzt), wie der Pin-Klick eingehängt ist (Mixin / pro Pin / keiner),
  die letzte Übernahme aus dem Spiel und für die Mitteltaste, ob
  `GetMouseFoci` vorhanden ist, das letzte Ereignis (Zeit, Symbol bzw.
  Vorlage und Ergebnis wie „Symbol ohne Position“, „kein Symbol unter der
  Maus“ oder „eigenes BetterMaps-Symbol“) und die letzte Markierung per
  Mitteltaste. Dazu kommt der letzte Klick (Mitteltaste oder
  Strg+Linksklick, Karte, Ziel, Ergebnis) mit dem Spiel-Wegpunkt: gesetzt
  auf welcher Karte oder nicht gesetzt mit Grund.
- Ab 3.0.1 ist der Richtungspfeil beim ersten Start einmalig aus (auch bei
  bestehenden Einstellungen); der frühere Schalter „Spiel-Wegpunkt
  mitsetzen“ entfällt, die Markierung wird immer gesetzt.

### Kurzbefehl `/bm`

- `/bm 52.3 41.8` setzt einen Wegpunkt auf der Karte, auf der du stehst, und
  schaltet den Richtungspfeil ein, falls er aus ist (einmal je Sitzung steht
  im Chat, wo er wieder ausgeht).
- Formate: `/bm 45 67`, `/bm 45,3 67,8`, `/bm 45,67`, `/bm 45.3, 67.8`,
  `/bm 45/67`, `/bm (45, 67)`, `/bm [45.3, 67.8]`.
- Titel: `/bm 45 67 Goldmine Eingang` – alles nach den Zahlen.
- Anderes Gebiet: `/bm Westfall 45 67`, `/bm Dun Morogh 30,5 60` (Name in der
  Sprache des Clients, Akzente und Groß-/Kleinschreibung egal, ein
  eindeutiger Anfang reicht).
- `/bm way clear` löscht den Wegpunkt, `/bm ziel` zeigt ihn, `/bm way debug`
  wie `/bmaps way debug`.
- Unterwegs zeigt der Pfeil neben der Entfernung die geschätzte Restzeit,
  etwa „230 m (0:33)“.
- Ist BetterMessenger installiert, geht alles, was nicht mit einer Zahl
  oder einem bekannten Gebietsnamen samt Zahlen beginnt (`/bm`, `/bm chat` …),
  unverändert an BetterMessenger. `/way` und
  `/wegpunkt` gibt es zusätzlich, wenn kein anderes Addon (etwa TomTom) sie
  belegt.

### Schwebende Markierung immer sichtbar

- Der Forever-Client blendet die schwebende Markierung in der Welt (der Pin
  „in der Luft“ mit Entfernungsangabe, Blizzards `SuperTrackedFrame`) sonst
  aus, sobald die Markierung weiter weg ist. Mit dem Schalter „Schwebende
  Markierung immer zeigen“ (Seite „Wegpunkte“, Standard an) bleibt sie aus
  jeder Entfernung sichtbar, mit Entfernungsangabe.
- Gilt nur für die eigene, verfolgte Kartenmarkierung und nur, solange das
  Spiel eine Entfernung größer 0 meldet (`C_Navigation.GetDistance`; fehlt
  diese Schnittstelle, reicht eine gesetzte Markierung). Das Addon ändert
  dabei nur die Deckkraft auf 0,9 – es blendet nichts selbst ein.
- Umsetzung: seit 1.5.8 prüft das Addon die Deckkraft von `SuperTrackedFrame`
  in seinem eigenen Bild-Takt und hebt sie nur an – ohne Haken und ohne eine
  Blizzard-Funktion zu ersetzen (BetterMaps nutzt seit 1.5.8 kein
  `hooksecurefunc` mehr, weil solche Haken im Forever-Client Blizzards
  Gamepad-Steuerung verunreinigen).
- Eingehängt wird einmalig nach dem Laden der Einstellungen (sonst beim
  nächsten ADDON_LOADED, PLAYER_LOGIN oder PLAYER_ENTERING_WORLD). Ist der
  Schalter beim Einloggen aus, wird gar nichts eingehängt; ein späteres
  Einschalten holt es nach, ein Ausschalten wirkt sofort.
- Nach jedem Ladebildschirm setzt das Addon die Verfolgung der eigenen
  Markierung erneut (bei eingeschaltetem Schalter, nur wenn sie nicht mehr
  verfolgt wird und nur bei Markierungen, die BetterMaps gesetzt hat;
  Markierungen aus der Spieloberfläche fasst es nie an).
- `/bmaps way debug` nennt Schalter, ob `SuperTrackedFrame` vorhanden ist, die
  Variante (Hook / Umhüllung / keine), ob `navFrame` vorhanden ist, die
  Entfernung, die aktuelle Deckkraft und ob sie gerade erzwungen wird.

### Markierung im Ping-Stil

- Mit dem Schalter „Markierung im Ping-Stil anzeigen“ (Seite „Wegpunkte“,
  Standard an) sieht die schwebende Markierung aus wie ein Ping des Spiels:
  Ping-Symbol auf Hintergrund und Stiel, darunter der Name in Klassenfarbe
  und die Entfernung (alle 0,2 Sekunden aus `C_Navigation.GetDistance`
  aktualisiert, in Metern bzw. Yards). Beim Setzen und bei der Übernahme
  pulsiert ein Ring mit Leuchten dreimal (auf das 2,2-Fache, ausblendend),
  danach bleibt die Markierung ruhig.
- Name: bei der eigenen Markierung und bei einer im Spiel gesetzten der
  eigene Name, bei einer aus der Gruppe übernommenen der Name des Absenders.
- Hinweis: Nachgebaut ist nur die Optik. Das Ping-System des Spiels selbst
  ist für Addons gesperrt; das Addon verwendet ausschließlich Blizzards
  Atlas-Namen (`Ping_Marker_Icon_NonThreat`, `Ping_GroundMarker_BG_…`,
  `Ping_GroundMarker_Pin_…`, `Ping_GroundMarker_Stroke_…`,
  `Ping_SpotGlw_…`) und eigene Frames. Fehlen diese Grafiken im Client,
  greift eine Rückfallkette (andere Ping-Varianten, dann
  `Waypoint-MapPin-Tracked`, zuletzt `Interface\COMMON\Indicator-Green`).
- Entfernen mit der Mitteltaste: Mauszeiger auf die schwebende Markierung in
  der Welt und die Mitteltaste klicken (innerhalb von 0,6 Sekunden gedrückt
  und losgelassen, ohne die Maus zu bewegen) entfernt die Markierung wie
  `/bmaps way clear`. Solange der Zeiger auf der Markierung steht, blendet
  sich darunter eine kleine Zeile „Mitteltaste: entfernen“ ein (nicht im
  Kampf, nicht mit einem Gegenstand am Cursor). Die Markierung fängt die
  Maus nie ab: Links- und Rechtsklicks erreichen weiter die Welt (Kamera,
  Ziel). Bei offener Weltkarte verarbeitet nur die Karte die Mitteltaste.
- Umsetzung: ein eigener Rahmen `BetterMapsPingMarker` als Kind von
  Blizzards `SuperTrackedFrame` (folgt so dem Weltpunkt und dessen
  Deckkraft). Blizzards eigenes Symbol, Entfernungstext und Rahmen werden
  per `SetAlpha(0)` ausgeblendet, solange das Overlay aktiv ist, und beim
  Ausschalten oder Löschen wieder auf 1 gesetzt; der Randpfeil des Spiels
  bleibt. Das Overlay erscheint nur bei einer verfolgten Nutzer-Markierung –
  verfolgst du eine Quest, bleibt Blizzards Optik unverändert.
- `/bmaps way debug` zeigt die Zeile „Ping-Optik“: Schalter, gewählte Grafiken
  (Symbol, Hintergrund, Glow), ob das Overlay sichtbar ist, den angezeigten
  Namen und die Uhrzeit des letzten Pulses.

### Teilen mit der Gruppe

- Bist du in einer Gruppe, schickt das Addon beim Setzen eines Wegpunkts
  die Kartenmarkierung als Link in den Gruppenchat (Instanzchat in einer
  Instanzgruppe, sonst Schlachtzug oder Gruppe). Es ist Blizzards eigener
  Kartenmarkierungs-Link – jeder kann ihn anklicken, auch ohne Addon, und
  bekommt die Markierung auf seiner Karte. Dahinter steht der Titel des
  Wegpunkts.
- Gruppenmitglieder mit BetterMaps oder GuildAtlas übernehmen die Markierung automatisch
  über eine unsichtbare Addon-Nachricht; der Chat meldet „<Name> hat eine
  Kartenmarkierung geteilt: <Titel>“. Eine eigene Markierung wird dabei
  ersetzt (mit Hinweis im Chat). Angenommen werden nur Nachrichten aus
  Gruppe, Schlachtzug oder Instanzgruppe, nicht die eigenen.
- Gesendet wird nur, wenn du selbst einen Wegpunkt setzt (mit BetterMaps
  oder über die Spieloberfläche) – nie nach
  /reload, nie ohne Gruppe, nie während einer Chat-Sperre und höchstens
  einmal alle 5 Sekunden („Wegpunkt wurde bereits geteilt, bitte kurz
  warten“). Der Knopf „An Gruppe senden“ (Seite „Wegpunkte“) und
  `/bmaps way share` schicken den aktuellen Wegpunkt erneut.
- Schalter „Wegpunkt beim Setzen mit der Gruppe teilen“ und „Markierungen
  der Gruppe übernehmen“, beide standardmäßig an.
- Das Ping-Rad des Spiels lässt sich von Addons nicht benutzen; deshalb
  teilt das Addon Blizzards teilbare Kartenmarkierung.

## Kartenpunkte

Die Weltkarte zeigt drei Arten von Punkten (nur Spielgrafiken, in der Optik
der Spielkarte):

- **Schiffe, Zeppeline und Tiefenbahn**: Anleger als Kontinent-Flugsymbol in
  der Farbe der Fraktion (Allianz, Horde, neutral), mit den Zielen im
  Tooltip („Schiff nach“, darunter je Ziel eine goldene Zeile).
- **Instanzeingänge**: Dungeons und Schlachtzüge mit dem Eingangssymbol des
  Spiels, immer 32 Pixel groß. Eingänge, die in den Spieldaten fehlen (etwa
  Feste Krol'dok und Die Versunkene Stadt im Schlingendorntal), sind von Hand
  eingetragen.
- **Geistheiler**: Friedhöfe als kleiner neongrüner Punkt (eigener
  Schieberegler, 6–32 Pixel, Standard 11), zur Laufzeit vom Spiel für die offene Karte
  gelesen (alle 60 Sekunden und bei jedem Kartenwechsel neu); liefert das
  Spiel keine, nimmt das Addon die gelernten und mitgelieferten Friedhöfe.

### Friedhöfe lernen

Die Spieldaten dieses Clients (und Blizzards aktuelle Spieldaten) enthalten keine
Friedhofsliste mehr, und das Spiel nennt Addons die Friedhöfe einer Karte nur,
solange du tot bist. Deshalb liefert BetterMaps die Friedhöfe der alten Welt mit
(103 Positionen auf den Zonenkarten) und lernt Friedhöfe außerhalb von Instanzen
selbst dazu – für fehlende und neue Zonen:

- **Als Geist** liefert das Spiel alle Friedhöfe der aktuellen (und der offenen)
  Karte auf einmal – BetterMaps merkt sie sich.
- **Erscheinungsort:** Wo du nach dem Freilassen als Geist erscheinst.
- **Geistheiler:** Visierst du einen Geistheiler an, fährst mit der Maus über
  ihn oder sprichst ihn an, merkt sich BetterMaps seinen Ort.

Gelernte Friedhöfe bleiben dauerhaft gespeichert (nahe Messungen werden
zusammengeführt, ein Geistheiler zählt mehr als die Spielliste, die mehr als der
Erscheinungsort; bis zu 400 Friedhöfe). Mit dem Schalter „Friedhöfe“ erscheinen
sie auch, wenn du lebst – auf Kontinentkarten mit höchstens 300 Punkten. Der
Tooltip nennt „im Spiel gelernt“ bzw. „mitgeliefert“. Grenze: Neue Forever-Zonen
ohne mitgelieferte Friedhöfe bleiben ohne Friedhöfe, bis du dort einmal stirbst
oder einen Geistheiler anschaust.

Klick auf einen Punkt setzt dort einen Wegpunkt (die Kartenmarkierung des
Spiels). Der aktive Punkt bekommt einen Ring wie ein verfolgtes Questziel;
ein weiterer Klick darauf löscht den Wegpunkt. Rechtsklick auf einen
Instanzeingang öffnet die Instanzkarte – nur wenn das Spiel eine hat (der
Tooltip zeigt dann „Rechtsklick | Instanzkarte“), sonst sagt ein Chat-Hinweis
das. Beim Hineinzoomen wachsen die Punkte bis auf das 1,2-Fache. Sonst ändert nichts den Kartenausschnitt. Auf Karten mit mehr als 300
Punkten (ganze Kontinente) zeigt die Liste des Addons nur Eingänge und
Transporte.

- Schalter und Punktgröße für Transporte und Geistheiler (12–32, Standard 20) sowie die Größe der
  Geistheiler-Punkte (6–32, Standard 11) stehen auf der Seite „Kartenpunkte“; `/bmaps poi transports|dungeons|graveyards on|off`
  macht dasselbe (`/bmaps poi on|off` schaltet alle drei).
- Namen folgen der Addon-Sprache: Die Liste des Addons enthält deutsche und
  englische Namen aus den Spieldaten. Sind Client- und Addon-Sprache gleich,
  gilt der Name aus dem Spiel-Client; sonst der Listenname in der
  Addon-Sprache.
- **Datenstand je Patch**: Transporte und Eingänge stammen aus der Datei
  `MapPoints.lua`, gelesen aus den Spieldateien eines Patches (`/bmaps poi`
  nennt den Build). Orte eines späteren Patches erscheinen, sobald die Datei
  erneuert ist.
- `/bmaps poi debug` zeigt Datenstand, die Zahlen je Art für die offene
  Karte, woher die Friedhöfe kommen („API liefert nichts“, wenn keine), wie
  viele Punkte gezeichnet sind, die gewählte Grafik je Art und den letzten
  Fehler, dazu „Friedhöfe gelernt: N gesamt, M auf dieser Karte“ und die
  letzte Friedhofs-Quelle.

## Kartensymbole

Die Seite „Kartensymbole“ im Hauptfenster (direkt unter „Karte“,
`/bmaps symbole` oder `/bmaps hub symbole`) sammelt an einem Ort jedes Symbol,
das BetterMaps auf die Karten zeichnet. Jedes lässt sich einzeln ein- und
ausschalten – praktisch, wenn sich Symbole mit denen anderer Addons (etwa
Quest-Helfern oder Wegpunkt-Addons) überlagern oder du eine aufgeräumte Karte
willst. Es sind dieselben Schalter wie auf den übrigen Seiten: Was du hier
änderst, gilt auch dort, und umgekehrt.

- **Auf der Weltkarte:** Flugpunkte, Flugpunkte der anderen Fraktion,
  Instanzeingänge, Schiffe/Zeppeline/Tiefenbahn, Geistheiler, Questgeber,
  Zonenübergangs-Pfeile, Wegpunkt (grüner Punkt), Laufweg, Zonennamen,
  Levelbereiche, Teilgebiete, Zonenumrisse, Höhlen-Beschriftungen und die
  Auswahl für unerforschte Gebiete (bei „Alle an“, „Alle aus“ und „Standard“
  bleibt sie unverändert).
- **Auf der Minikarte:** Wegpunkt-Punkt und Laufweg.
- **In der Instanzansicht** der Weltkarte: Boss-Symbole und die
  Hervorhebung des aktuellen Raums.

Oben auf der Seite schalten drei Knöpfe alles auf einmal: **„Alle an“**,
**„Alle aus“** und **„Standard“** (zurück zur Grundeinstellung – dabei sind
etwa die Flugpunkte der anderen Fraktion und die Zonenumrisse aus). Größen und
Feineinstellungen der Symbole bleiben auf ihren Seiten.

Nicht enthalten sind die Kartenmarkierung des Spiels (die zeichnet das Spiel
selbst), das Symbol der Quest-Suche (erscheint nur nach einer Suche und
verschwindet mit „löschen“) und das Instanzfenster. Geländekarte, Kartenknöpfe
sowie Kopfzeile, Bossliste und Etagenknöpfe der Instanzansicht bleiben immer
sichtbar.

Befehl: `/bmaps symbole` öffnet die Seite, `/bmaps symbole an|aus|standard`
schaltet alle Kartensymbole auf einmal und bestätigt es im Chat (englisch
`/bmaps symbols on|off|default`, auch `/bmaps icons`).

## Instanzkarten

Ein eigenes Fenster zeigt die Karten der Dungeons und Schlachtzüge. Öffnen:
Rechtsklick auf einen Instanzeingang der Weltkarte, `/bmaps dungeon` (aktuelle
bzw. zuletzt gezeigte Instanz), `/bmaps dungeon <Namensteil>` oder
Hauptfenster → Instanzen → „Instanzkarten öffnen“. Das Fenster ist verschiebbar und
größenänderbar (Griff unten rechts), Esc schließt es.

### In der Weltkarte

Öffnest du in einem Dungeon oder Schlachtzug die Weltkarte (Taste M), zeigt
sie die Instanzkarte statt der Zonenkarte der Umgebung. Der Client kennt für
keine Instanz eine eigene Weltkarten-Karte; BetterMaps legt die Instanzkarte
deshalb deckend auf die Kartenfläche (eingepasst, Seitenverhältnis bleibt).

- **Welche Karte:** Für 27 Instanzen ist es Blizzards gezeichnete Dungeonkarte
  der aktuellen Etage. Für die übrigen – darunter die neuen Forever-Dungeons und
  die Höhlen des Wehklagens, die Forever neu gebaut hat, sodass die alte
  gezeichnete Karte nicht mehr passt –
  zeichnet BetterMaps einen Grundriss aus den Innenraum-Kacheln (WMO) und dem
  Gelände der Spieldaten. Fremde Datenbanken werden nicht verwendet.
- **Kartenbilder aus dem Dungeon-Journal** (seit 1.11.0): Für Halle der Thanen,
  Ruinen von Lordaeron, Dalaran (Etage 1 Unterstadt, Etage 2 Stadt) und
  Ausgrabungsstätte: Sumpfland zeigt die Karte statt des Grundrisses die
  gezeichneten Karten aus dem Addon ForeverDungeonJournal von Exehn, auf den
  Grundriss eingepasst (Bosse und Raum bleiben an ihrer Stelle; bei unsicherer
  Einpassung nur das Bild, ohne Boss- und Raummarken). Auf acht Blizzard-
  Dungeonkarten decken kleine Flicken aus demselben Addon aufgedruckte
  Totenköpfe und Titelbanner ab. Schalter „Kartenbilder aus dem
  Dungeon-Journal“ auf der Seite „Instanzen“ (standardmäßig an) oder
  `/bmaps dungeon journal an|aus`.
- **Zweiter Ladeweg, Grundriss-Rückfall** (seit 1.9.8): Jede Kachel der
  Dungeonkarte wird zuerst über ihren Dateinamen
  (`Interface\WorldMap\<Ordner>\<Name>1` … `12`) und erst danach über ihre
  Datei-Nummer geladen. Fehlt danach mehr als die Hälfte der Kacheln der
  Etage, zeigen Weltkarte und Instanzfenster den Grundriss mit dem Hinweis
  „Kartenbild nicht ladbar – Grundriss“; beim nächsten Betreten (im Fenster
  auch über den Knopf „Blizzard-Karte“) wird das Kartenbild erneut versucht.
- **Etagen:** Unten links (an der Stelle des Gelände-Knopfs) kleine runde
  Knöpfe mit der Etagennummer; die gezeigte Etage ist golden. Die Etage folgt
  deinem Raum, wenn bekannt ist, auf welcher Etage er liegt (Spieldaten, deine
  frühere Wahl in diesem Raum oder Bosse, die dort gelernt wurden und auf der
  Dungeonkarte eine Etage haben). Eine von Hand gewählte Etage bleibt, bis du in
  einen Raum mit anderer Etage gehst, und wird für den Raum gemerkt.
- **Bosse:** Symbole wie im Instanzfenster (Porträt, Nummer), aber mit eigener
  Größe (Regler „Boss-Symbole in der Weltkarte – Größe“, 10–40, Standard 18, oder
  `/bmaps dungeon map größe 10–40`; Rangnummer und Name wachsen mit; der Regler
  „Boss-Symbole im Instanzfenster – Größe“ wirkt nur im Fenster). Mit dem
  Schalter „Boss-Symbole in der Instanzansicht“ (Seite „Instanzen“, Standard
  an) blendest du sie ganz aus; die Bossliste bleibt. Seit 1.9.9
  hängen die Symbole an der Instanzkarte selbst, ihre Bildschirmgröße bleibt in
  jeder Zoomstufe gleich; `/bmaps dungeon debug` zeigt in der Zeile „Marker“
  Elternteil, Größe, Skala und Bildschirmgröße der Symbole. Der Tooltip
  zeigt Name, „Boss x von y“ und die Quelle der Position. Anklicken lassen sich
  die Symbole nicht; die Beute steht im Instanzfenster (`/bmaps dungeon`). Die
  Instanzkarte nimmt keine Maus an: Ziehen und Zoomen der Weltkarte gehen überall
  auf ihr. Gezogen oder gelernt wird
  in der Weltkarte nicht – das bleibt im Fenster. Bosse ohne bekannte Position
  stehen oben rechts in einer Liste (höchstens 12 Zeilen).
- **Kopfzeile** oben links: Instanzname und „Raum: <Name>“. Der Kartenausschnitt
  wird nie verändert; im Grundriss ist der aktuelle Raum dezent golden markiert
  (Schalter „Aktuellen Raum hervorheben“ auf der Seite „Instanzen“, Standard
  an; die Kopfzeile nennt den Raum auch ohne Markierung).
- Solange die Instanzkarte zu sehen ist, sind Gelände, Beschriftung, Grenzen,
  Höhlenkarten, Flugpunkte, Kartenpunkte, Übergangspfeile, Wegpunkt-Pin und
  Zonen-Info ausgeblendet. Beim Verlassen der Instanz kommt alles zurück.
- **Weltkarte in Instanzen** (seit 1.27.0): Der Forever-Client hat keine eigenen
  Spielkarten für Dungeons und Schlachtzüge. Der Knopf „Weltkarte“ in der
  Kopfzeile zeigt deshalb die Zone mit dem Eingang der Instanz (Eingang in der
  Mitte, sonst der Kontinent); von dort blätterst du normal weiter. Der Knopf
  „Instanzkarte“ oben links holt die Instanzkarte zurück. Die Wahl gilt, bis du
  die Instanz verlässt. Tastenbelegung „In Instanzen zwischen Instanzkarte und
  Weltkarte wechseln“ (*Tastenbelegungen → AddOns → BetterMaps*), Befehle
  `/bmaps dungeon weltkarte|instanzkarte|karte`.
- Schalter „Instanzkarte in der Weltkarte zeigen“ auf der Seite „Instanzen“
  (standardmäßig an), `/bmaps dungeon map an|aus|umschalten`; `/bmaps dungeon
  debug` zeigt Zustand, Ansicht, Etage (mit Quelle), Raum, Bosse, Ebenen, Maus,
  Sichtbarkeit und je Etage den Ladeweg von Kachel 1 samt Fehlzahl.
  Nicht im Gamepad-Modus.

### Von selbst öffnen, Raum und Knopfleiste

- **Beim Betreten öffnen** (seit 1.9.6 standardmäßig aus, weil die Weltkarte
  den Dungeon selbst zeigt; beim Update einmalig ausgeschaltet): Betrittst du
  einen Dungeon oder Schlachtzug, öffnet sich das Fenster einmal je Besuch – nicht im Kampf (dann direkt danach) und
  nicht im Gamepad-Modus. Nach einem /reload in derselben Instanz öffnet es sich
  nicht erneut. Beim Verlassen der Instanz schließt es sich. Schalter auf der
  Seite „Instanzen“: „Instanzkarte beim Betreten öffnen“ und „Instanzkarte beim
  Verlassen schließen“ (Öffnen standardmäßig aus, Schließen an).
- **Weltkarte aufgeräumt:** Solange das Fenster offen ist, blendet BetterMaps
  Flugpunkte, Kartenpunkte, Übergangspfeile, Höhlenkarten, Wegpunkt-Pin und
  Zonen-Info auf der Weltkarte aus; beim Schließen kehren sie zurück (Schalter
  „Kartensymbole ausblenden, solange die Instanzkarte offen ist“). Die Größe der
  Boss-Symbole stellt der Schieberegler „Boss-Symbole im Instanzfenster – Größe“ ein (12–64,
  Standard 36), die Quest-Marker wachsen mit.
- **Raum:** In Instanzen nennt das Spiel Addons den Namen des Bereichs, in dem
  du stehst – einen Raum des Gebäudes oder einen benannten Geländeteil.
  BetterMaps gleicht ihn mit den Räumen aus den Spieldaten ab, zeigt „Raum:
  <Name>“ in der Kopfzeile und zentriert die Innenraum-Ansicht auf diesen Raum;
  gehst du in einen anderen Raum, folgt die Ansicht. Das Spiel gibt Addons in
  Dungeons und Schlachtzügen **keine Spielerposition**, deshalb gibt es keinen
  genauen Punkt – nur den Raum. `/bmaps dungeon debug` zeigt den aktuellen Raum,
  den Positionsstatus, die Zahl der Räume der Instanz sowie den rohen Zonentext
  und Minikarten-Text, den das Spiel gerade liefert.
- **Knopfleiste** über der rechten Spalte: **Bosse · Beute · Quests** wechselt
  zwischen Bossliste, Beute des gewählten Bosses und den Quests der Instanz.

### Quellen

- **Blizzard-Karte:** die Dungeonkarte des Spiels aus 4 × 3 Kacheln (sichtbar
  1002 × 668 Pixel). Mehrere Etagen haben Knöpfe mit der Etagennummer, „Karte“
  steht für eine Karte ohne Nummer.
- **Innenraum:** die Minimap-Kacheln der Instanz (WMO) und, wo vorhanden, das
  Gelände, gezeichnet wie die Höhlenkarten (Nord oben, West links). Mit
  „Gelände ein/aus“ lässt sich das Gelände ausblenden.
- Mausrad zoomt (0,5× bis 4×), mit der linken Maustaste wird die Karte
  verschoben.
- Die Daten stammen aus den Spieldateien (`MapInstances.lua`), Datenstand in
  Hauptfenster → Instanzen.
- **Journal-Kartenbilder:** gezeichnete Karten und Flicken aus
  ForeverDungeonJournal (`JournalMaps\`, `MapJournalArt.lua`), siehe
  „Danksagung und Quellen“.

### Bosse

Die Bossliste stammt aus den Spieldaten des Clients (`MapBosses.lua`, aus den
Begegnungsdaten eines Patches gelesen; Datenstand in `/bmaps dungeon debug`).
Jeder Boss ist ein rundes Symbol im WoW-Stil: ein kleines Porträt (wenn der
Client das Modell der Kreatur kennt; sonst das Boss-Symbol, sonst ein
Totenkopf auf dunklem Grund) in einem goldenen Ring, unten rechts in Gold die
Nummer in der Boss-Reihenfolge.

- **Bossliste** rechts im Fenster: alle Bosse der Instanz in Boss-Reihenfolge
  mit Mini-Porträt und Namen; platzierte Bosse tragen rechts ein grünes
  Häkchen. Lange Listen scrollen mit dem Mausrad („x weitere“).
- **Auf der Karte zeigen:** Rechtsklick auf einen Boss in der Liste blendet sein
  Namensschild ein und lässt das Symbol kurz pulsieren; liegt es außerhalb des
  Ausschnitts, wird die Karte so verschoben, dass es in der Mitte steht (der
  Zoom bleibt). Liegt der Boss auf einer anderen Etage oder in der anderen
  Ansicht (Blizzard-Karte/Innenraum), wechselt das Fenster dorthin. Bei noch
  bekannten Positionen steht in Statuszeile und Chat „<Name>: Position noch
  unbekannt – wird beim ersten Kill gelernt“. Linksklick öffnet die Beute.
- **Auswahl:** Der zuletzt angeklickte Eintrag bleibt hell hinterlegt. Ein
  Klick auf ein Boss-Symbol der Karte markiert umgekehrt den Eintrag und
  scrollt die Liste dorthin.
- **Platzieren:** einen Boss mit der linken Maustaste aus der Liste auf die
  Karte ziehen – ein Geist-Symbol folgt dem Zeiger, Loslassen über der Karte
  setzt die Position. Außerhalb der Karte losgelassen ändert sich nichts.
  Erst ab 4 Pixeln Bewegung gilt es als Ziehen, sonst als Klick.
- **Verschieben:** ein platziertes Symbol an eine andere Stelle ziehen – oder
  den Boss erneut aus der Liste auf die Karte ziehen.
- **Name und Beute:** Klick auf ein Symbol blendet den Namen darunter ein bzw.
  aus (gelb mit Schatten) und zeigt bzw. verbirgt die Beute in der rechten Spalte;
  Umschalt+Klick tut nichts. Der Tooltip zeigt Name,
  „Boss 2 von 5“ und wer die Position gesetzt hat.
- **Entfernen:** Rechtsklick auf ein Symbol → „Position entfernen“; der Boss
  verliert in der Liste sein Häkchen.
- Die Reihenfolge der Positionsquellen steht unter „Feste Positionen, Lernen
  und Beute“; gelernte Positionen lassen sich wie eigene per Rechtsklick
  entfernen.
- Die Symbole wachsen mit dem Zoom des Fensters mit, höchstens auf das
  1,4-Fache.
- Instanzen ohne Bossdaten zeigen in der Liste „Keine Bossdaten im Client.“;
  Boss-Notizen über das Rechtsklick-Menü gehen trotzdem.
- **Maus-Legende** unter der Bossliste (und unter der Beute): Linksklick auf
  einen Boss = Beute, Rechtsklick in der Liste = auf der Karte zeigen,
  Rechtsklick auf die Karte = neuer Eintrag, Mausrad = zoomen bzw. blättern;
  bei geöffneter Beute steht statt der Listenzeile Umschalt-Klick = Chat-Link.
  Der Tooltip zeigt die vollständigen Sätze (außerdem: Ziehen legt einen Boss
  ab, Rechtsklick auf ein eigenes oder gelerntes Symbol entfernt die Position,
  Rechtsklick auf einen Eintrag löscht ihn). Bei kleinem Fenster schrumpft die
  Legende auf eine Zeile „?“ mit demselben Tooltip.

### Feste Positionen, Lernen und Beute

- **Wo ein Boss steht**, kommt in dieser Reihenfolge aus: Boss-Pins von Blizzards Dungeonkarte (wenn der Client sie liefert), im Spiel gelernten Positionen, deiner eigenen Platzierung, den mitgelieferten Positionen (grobe sind halbtransparent, Tooltip „~ grobe Position“). Mitgelieferte Positionen können auch in der Innenraum-Ansicht liegen und einen Raumnamen tragen; die Bossliste zeigt dann „Raum: …“.
- **Raumgenau lernen:** In Dungeons und Schlachtzügen merkt sich BetterMaps beim Boss-Kill (erkannt über die Kill- und Begegnungs-Ereignisse des Spiels – zuerst über die Begegnungs-ID des Spiels, dann über den Namen – oder beim Anvisieren der Boss-Leiche; das Kampflog wird nicht benutzt) den Raum, in dem du stehst, und setzt den Boss in die Raummitte. Solche Positionen tragen den Merker „(raumgenau)“, das Symbol ist leicht transparent; die Bossliste zeigt „Raum: …“ als zweite Zeile. Gemittelt wird nur innerhalb desselben Raums (bis zu 20 Messungen). Wo das Spiel doch eine Position liefert, wird sie wie bisher genutzt. In den 90 Sekunden nach einem Kill merkt es sich außerdem die gelootete Beute (grün und besser). Beides wird mit der Gilde geteilt, solange „Gelerntes mit der Gilde teilen“ an ist. Das Lernen lässt sich auf der Seite Instanzen abschalten.
- **Gesichtet, Raum unbekannt:** Passt der Zonentext, den das Spiel beim Kill liefert, zu keinem Raum aus den Addon-Daten, gibt es weder Position noch Raum. BetterMaps merkt sich den Boss dann als „gesichtet“ zusammen mit diesem Zonentext und meldet einmal im Chat „<Boss>: gesichtet – Raum unbekannt (<Zonentext>)“. Siehst du einen Boss nur beim Anvisieren oder Überfahren, geschieht das ohne Chatzeile. Eine Sichtung setzt kein Symbol auf die Karte; die Beute wird trotzdem gelernt.
- **Raumprotokoll:** In Instanzen notiert BetterMaps jeden Zonentext, den das Spiel liefert, mit dem Minikarten-Text und ob er einem Raum zugeordnet werden konnte. Die mitgelieferte Datei `MapRoomsSeen.lua` kann solchen Texten einen Raum zuordnen; das Addon erkennt den Raum dann auch unter diesem Namen (zum Start ist sie leer).
- **Ansicht beim Öffnen:** Hat eine Instanz Blizzards Kachelkarte und eine Innenraum-Ansicht, öffnet das Fenster in der Innenraum-Ansicht, wenn alle bekannten Bosspositionen dort liegen und keine auf der Kachelkarte; sonst auf der Kachelkarte. Umschalten geht jederzeit.
- **Bossliste:** Linksklick zeigt die Beute an Stelle der Liste, Rechtsklick stellt das Stockwerk des Bosses ein, schiebt die Karte dorthin und lässt das Symbol pulsieren. Ein Klick auf ein Symbol in der Karte zeigt ebenfalls die Beute (und den Namen); ein Klick auf einen anderen Boss wechselt direkt.
- **Beute (im Instanzfenster):** Die rechte Spalte zeigt statt der Bossliste die Beute, gleich breit und hoch, und passt sich beim Vergrößern und Verkleinern des Fensters an. Kopf: Zurück-Pfeil („Zurück zur Bossliste“), Porträt im Goldring, Bossname und die Quelle („Beute laut Spiel“, „gesehen in der Gilde“, „mitgeliefert“); darunter ein Knopf „Auf der Karte zeigen“. Gegenstände mit Symbol, Qualitätsfarbe und Platz, so viele Zeilen wie passen, das Mausrad blättert; Überfahren zeigt den Gegenstands-Tooltip, Umschalt-Klick setzt den Link in den Chat. Solange Daten fehlen, steht dort „Wird geladen …“. Zurück-Pfeil, Esc (erst die Beute, dann das Fenster) und ein zweiter Klick auf dasselbe Boss-Symbol führen zur Liste zurück, ebenso ein Instanzwechsel oder das Schließen des Fensters. Mitgelieferte Einträge erscheinen nur, wenn ihr Name zum Gegenstandsnamen des Spiels passt.
- `/bmaps bossexport` schreibt die gelernten Positionen und die Beute als Lua-Text in ein Kopierfenster; `/bmaps bossdebug` zählt die Quellen und zeigt außerdem die Sichtungen ohne Position, die protokollierten Räume (davon einem Raum zugeordnet) und den Stand von BetterSync (Senden an/aus, Sammler-Modus, Warteschlange, empfangen).

### Eigene Notizen und Teilen

Rechtsklick in die Karte öffnet ein kleines Menü: Text eingeben und „Boss“,
„Quest“ oder „Notiz“ wählen (Enter legt eine Notiz an). Rechtsklick auf einen
eigenen Eintrag löscht ihn. „An Gilde senden“ schickt die Notizen und die
Bosspositionen der gezeigten Instanz an die Gilde – nur auf Knopfdruck.
Empfangenes wird übernommen, solange „Notizen und Bosspositionen aus der Gilde
übernehmen“ (Seite „Instanzen“) an ist; gleiche Notizen an derselben Stelle
kommen nicht doppelt, und eine empfangene Bossposition überschreibt nie eine,
die du schon hast. Eine Chatzeile nennt, wie viele von wem übernommen wurden.

### Grenzen

- Bosspositionen kommen nur von dir oder deiner Gilde – die Spieldaten dieses
  Clients liefern keine. In Dungeons und Schlachtzügen sind sie nur so genau wie
  der Raum.
- Kennt BetterMaps den Raum nicht (der Zonentext des Spiels passt zu keinem Raum
  der Addon-Daten), wird aus einem Kill keine Position, nur eine Sichtung mit
  dem Zonentext. Erkannt wird der Raum erst, wenn der Text in den mitgelieferten
  Daten einem Raum zugeordnet ist.
- Das Porträt braucht das Modell der Kreatur im Zwischenspeicher des Clients;
  Bosse, die du nie gesehen hast, zeigen den Totenkopf.
- Die Spielerposition erscheint nur in der Innenraum-Ansicht und nur, wenn das
  Spiel `UnitPosition` in Instanzen freigibt. `/bmaps dungeon debug` zeigt, ob es
  das tut.
- Blizzards Karten enthalten teils eigene, ältere Boss-Symbole.

## Quests

Quests, die zu einem Dungeon oder Schlachtzug gehören, zeigt das Instanzfenster
(Knopfleiste → **Quests**).

- **Lernen:** Beim Annehmen oder Abgeben einer solchen Quest merkt sich
  BetterMaps Quest, Questgeber und Ort – außerhalb Zone und Koordinaten,
  innerhalb Instanz und Raum. Begleitquests werden erkannt und tragen die
  Plakette „Begleit“.
- **Daten aus dem Spiel:** Titel, Stufe, Ziele, Belohnungen und Folgequests der
  Instanzquests liegen dem Addon bei (aus den Questdaten des Spiels gelesen).
  Quests, die das Spiel als Dungeonquest führt, tragen die Plakette „Dungeon“,
  Gruppen- und Schlachtzugsquests einen kurzen Merker. Seit 1.6.3 sind es 149
  Quests in 20 Instanzen; Quests, die nur über ihren Questtext zugeordnet sind,
  tragen die Plakette „vermutet“.
- **Mitgelieferte Orte:** Gesammelte Orte von Questgebern und Abgaben liegen dem
  Addon bei (`MapQuestsLearned.lua`, zum Start leer). Das Panel nutzt sie als
  dritte Quelle – erst das eigene Gelernte, dann das aus der Gilde, dann das
  Mitgelieferte; solche Orte tragen im Detail die Plakette „mitgeliefert“.
  Quests, die nur dort stehen, erscheinen mit dem dort hinterlegten Titel.
- **Panel:** je Quest eine Zeile mit Stufe, Titel, Plaketten, Status (im
  Questlog, erledigt, offen) und – wenn bekannt – dem Questgeber („bei NPC,
  Zone/Raum“). Ein Klick zeigt Ziele, Belohnungen (mit Gegenstands-Tooltip),
  Geld, Erfahrung, Vor- und Folgequest sowie die Knöpfe „Auf der Karte zeigen“
  (markiert den Questgeber) und „Wegpunkt“ (für Questgeber außerhalb der
  Instanz).
- **Marker (seit 1.9.9 standardmäßig aus):** Mit dem Schalter „Quest-Marker in
  der Instanzkarte“ erscheinen Questgeber als „!“ und Abgaben als „?“ in ihrem
  Raum im Instanzfenster; mit „Instanz-Questgeber auf der Zonenkarte“ erscheinen
  Questgeber außerhalb der Instanz als Punkte auf der Weltkarte, Titel „Quest
  (Instanz)“. Beide Schalter sind standardmäßig aus (beim Update von 1.9.8 oder
  älter einmalig ausgeschaltet) – einzelne Quests zeigt stattdessen die Suche.
- **Suche und X (seit 1.9.9):** Oben im Quest-Bereich des Instanzfensters steht
  ein Suchfeld (Questname, NPC, Zone oder Raum; Groß-/Kleinschreibung egal, ab
  2 Zeichen). Jede Zeile mit bekanntem Ort hat einen kleinen Knopf „Zeigen“.
  Dieselbe Suche gibt es im Hauptfenster auf der Seite Instanzen („Quest
  suchen“, höchstens 10 Treffer, Klick = Zeigen) und im Chat:
  `/bmaps quests find <Text>` (oder `suchen`) zeigt einen einzelnen Treffer
  sofort und listet mehrere nummeriert – `/bmaps quests show <Nr>` (oder
  `zeigen`) wählt einen davon.
- **Zeigen:** setzt genau ein Suchziel (bei offener Quest den Questgeber, bei
  einer Quest im Questlog die Abgabe; bleibt über /reload) und öffnet die
  Weltkarte. Steht der NPC auf einer anderen Karte als der gezeigten, wechselt
  die Karte einmal dorthin; Zoom und Ausschnitt bleiben unverändert. Außerhalb
  von Instanzen markiert ein rotes **X** die Koordinaten des NPC; im selben
  Dungeon oder Schlachtzug zeigt die Instanzkarte in der Weltkarte das X im Raum
  des NPC (dafür wird der Grundriss gezeigt, denn nur dort sind die Räume
  bekannt; ist die genaue Lage unbekannt, steht das X in der Kartenmitte). Der
  Tooltip nennt Quest und NPC und sagt „Geh dorthin“.
- **Im X stehen:** draußen in etwa 40 m Umkreis (bzw. 2 % der Kartenbreite,
  wenn die Kartengröße unbekannt ist), drinnen im Raum des NPC. Dann pulsiert
  das X gelb und wird anklickbar: Ein Klick visiert den NPC an (`/targetexact`)
  und markiert ihn mit einem **Stern**; der Chat bestätigt „<NPC> mit Stern
  markiert“. Dafür dient ein sicherer Knopf des Spiels – nur dein eigener Klick
  löst es aus. Im Schlachtzug dürfen nur Leiter und Assistenten markieren; sonst
  wird der NPC nur anvisiert.
- **Kampf:** Im Kampf öffnet sich die Karte nicht (sie geht direkt nach dem
  Kampf auf), und das X ist nicht anklickbar; der Knopf wird nach dem Kampf
  nachgezogen.
- **Ende:** Das X verschwindet, wenn die Quest angenommen (Questgeber) bzw.
  abgegeben (Abgabe) wurde, über den Knopf „X entfernen“ im Quest-Bereich oder
  auf der Seite Instanzen, mit `/bmaps quests clear-x` oder wenn du eine andere
  Quest zeigst. Beim Verlassen der Instanz wird ein Ziel darin entfernt, ein
  Ziel draußen bleibt.
- **Teilen:** Solange „Quests mit der Gilde teilen“ an ist, gehen gelernte
  Questgeber und Orte an Gildenmitglieder mit BetterMaps, und deren Gelerntes
  wird übernommen. Titel werden nicht gesendet; jeder Client holt sie aus dem
  Spiel. Ein Ort in einer Instanz landet in dem Raum, dessen Mitte zur
  mitgesendeten Raummitte passt (auch bei Gildenmitgliedern mit älteren
  Kartendaten); passt kein Raum, wird er verworfen. Mit deiner Einwilligung gehen Orte von Questgebern und Abgaben außerdem
  an den Addon-Autor (siehe „Daten an den Autor“).
- **Schalter** auf der Seite „Instanzen“: „Quests in Instanzen lernen“, „Quests
  mit der Gilde teilen“ (beide standardmäßig an), „Instanz-Questgeber auf der
  Zonenkarte“, „Quest-Marker in der Instanzkarte“ (beide standardmäßig aus).
- `/bmaps quests` zählt die gelernten Quests, `/bmaps quests debug` zeigt
  Einzelheiten (auch Suchziel, Abstand und Zustand des sicheren Knopfs),
  `/bmaps quests clear` löscht sie (zur Bestätigung den Befehl wiederholen).

## Zonenübergänge

Wie bei Questie zeigen grüne Pfeile auf einer Zonenkarte, wo der Weg ins
Nachbargebiet führt – etwa dort, wo die Straße vom Brachland ins
Steinkrallengebirge steigt. Der Pfeil zeigt über die Grenze ins
Nachbargebiet; auf der Karte des Nachbargebiets zeigt derselbe Übergang
zurück. Pfeile erscheinen nur auf Zonen- und Kleinkarten, nicht auf
Kontinent- oder Weltkarten, und verändern nie von selbst den Kartenausschnitt.

- Die Pfeile haben eine dünne schwarze Umrandung und bleiben so auf hellen
  und dunklen Kartenflächen gut sichtbar.
- Tooltip: „Nach <Gebiet>“, darunter „Zonenübergang“ (auf Straßen „,
  Straße“). Pfeile auf Straßen sind voll deckend, die übrigen leicht
  durchscheinend.
- Linksklick wechselt die Weltkarte in das Gebiet, in das der Pfeil führt
  (das Gebiet aus dem Tooltip). Ist die Zielkarte unbekannt, meldet der Chat
  „Zielkarte unbekannt“ und es passiert nichts. Das Addon springt danach
  nicht sofort zur Karte deines Standorts zurück. Umschalt+Linksklick setzt
  einen Wegpunkt am Übergang (mit Kartenmarkierung des Spiels).
  Rechtsklick blendet diesen Pfeil aus; `/bmaps passages reset` oder
  der Knopf „Ausgeblendete Pfeile wiederherstellen“ zeigt alle wieder.
- Ist ein Wegpunkt gesetzt, werden die Pfeile ins Gebiet des Wegpunkts
  1,4-fach groß und voll deckend gezeichnet – der Weg dorthin.
- Schalter (Standard an) und Pfeilgröße (16–40, Standard 24, wächst beim
  Hineinzoomen bis zum 1,2-Fachen) stehen auf der Seite
  „Übergänge“; `/bmaps passages on|off` tut dasselbe.
- **Aus Geländedaten berechnet**: Die Übergänge in `MapPassages.lua` sind
  aus den Geländedaten des Spiels eines Patches berechnet (`/bmaps passages`
  nennt den Build). Die Berechnung kann einzelne Lücken oder Fehltreffer
  haben – steile Rampen, Tunnel oder schmale Pfade können fehlen. Ein
  falscher Pfeil lässt sich per Rechtsklick ausblenden.
- Welche Zone auf welcher Seite eines Übergangs liegt, bestimmt das Addon
  über die Kontinentkarte: Punkte 60 Yards vor und hinter dem Übergang
  (notfalls 150 und 300) werden auf die Kontinentkarte umgerechnet, das Spiel
  nennt die Zone an dieser Stelle. Klappt das nicht, folgt die frühere
  Bestimmung über die beste Karte zur Weltposition; scheitert auch sie, wird
  der Pfeil trotzdem gezeichnet und die Richtung über den Zonennamen
  abgeglichen.
- `/bmaps passages debug` zeigt Datenstand, die offene Karte mit Typ, die
  Kontinentkarte, wie viele Übergänge auf dieser Instanz liegen, wie viele
  gezeichnet und ausgeblendet sind, jeden Übergang im Bild mit Ziel,
  mapA/mapB, Methode (b Kontinentkarte, c beste Karte, d Namensabgleich),
  den Seiten der früheren Bestimmung (rawA/rawB), Winkel, key und ob er
  gezeichnet wurde (sonst mit Grund), die Zahl der wegen „keine Seite passt“
  verworfenen Übergänge, den Übergang, der dir am nächsten ist, und die
  Pfeilgrafik (Datei, Atlas oder Farbfläche). Die Ausgabe landet zusätzlich
  im Fehlerspeicher. Bitte mitschicken, wenn ein Pfeil falsch ist oder fehlt.

## Fehlerspeicher

Blockiert das Spiel eine Aktion des Addons oder tritt ein Lua-Fehler auf,
schreibt das Addon ihn in seine gespeicherten Variablen – damit man ihn an den
Autor schicken und der Fehler behoben werden kann.

- **Was aufgezeichnet wird:** blockierte und verbotene Aktionen
  (`ADDON_ACTION_BLOCKED`, `ADDON_ACTION_FORBIDDEN`) aller Addons – bei den
  eigenen mit Aufrufstapel – und Lua-Fehler. Jeder Eintrag hat Zeit, Art
  (Lua, blockiert, verboten, Modul), Addon (`BetterMaps`, wenn Meldung
  oder Stapel es nennen, sonst `other` bzw. der Name des blockierten Addons),
  Meldung (höchstens 500 Zeichen), Aufrufstapel (höchstens 1500), Addon-
  Version, Client-Build, Karten-Nummer und Zone. Dieselbe Meldung derselben
  Art innerhalb von 60 Sekunden erhöht nur einen Zähler. Höchstens 200
  Einträge bleiben (die ältesten fallen heraus), Einträge anderer Addons
  höchstens 50. „verworfen“ zählt, was weggefallen ist.
- **Diagnose:** Die Debug-Befehle (`/bmaps passages debug`, `/bmaps caves debug`,
  `/bmaps switch debug`, `/bmaps poi debug`, `/bmaps way debug`, `/bmaps terrain debug`,
  `/bmaps dungeon debug`, `/bmaps hub debug`, `/bmaps mapdebug`, `/bmaps zoom`,
  `/bmaps debug`) schreiben ihre Chat-Ausgabe zusätzlich als Eintrag der Art
  „Diagnose“ in den Fehlerspeicher (ohne Farbcodes, höchstens 1500 Zeichen).
  Höchstens 15 solche Einträge bleiben, die ältesten fallen zuerst heraus;
  sie zählen nicht gegen die 50 Einträge anderer Addons.
- **Fehlerbehandler:** Beim Laden setzt sich das Addon einmal vor den
  Fehlerbehandler des Spiels. Der bisherige Behandler – das Fehlerfenster des
  Spiels oder BugGrabber/BugSack – bekommt jeden Fehler unverändert weiter;
  das Addon nimmt nur eine Abschrift. Ersetzt ein anderes Addon den Behandler
  später, greift das Addon nicht erneut ein.
- **Chat:** Wird eine eigene Aktion blockiert, meldet der Chat das einmal pro
  Sitzung: „BetterMaps: eine Aktion wurde vom Spiel blockiert – /bmaps
  errors“.
- **Fenster:** `/bmaps errors show` oder „Fehler anzeigen“ auf der Seite
  „Einstellungen“. Die Liste zeigt die letzten 30 Einträge (Mausrad blättert).
  Ein Klick auf einen Eintrag zeigt unten den vollen Text; er ist gleich
  markiert, Strg+C kopiert ihn. „Alles kopieren“ legt alle Einträge
  (höchstens 60 KB) ins Textfeld, „Leeren“ leert den Fehlerspeicher.
- **Schalter:** „Fehler aufzeichnen“ auf der Seite „Einstellungen“ (Standard
  an). Aus: Es wird nichts aufgezeichnet; der Fehlerbehandler bleibt
  verkettet, reicht Fehler aber nur weiter.
- **Die Datei:** Das Spiel schreibt
  `WTF\Account\<Konto>\SavedVariables\BetterMaps.lua` erst bei
  `/reload` oder beim Ausloggen – nach einem Fehler also erst `/reload`, dann
  die Datei schicken. Für die Ursache einer blockierten Aktion zusätzlich
  `/console taintLog 1` einschalten (schreibt `Logs\taint.log`;
  `/console taintLog 0` schaltet es wieder aus).
- **Auslesen:** `werkzeuge\fehler-lesen.py` (im Entwicklungsordner) gibt den
  Fehlerspeicher der neuesten Datei lesbar aus; `--addon BetterMaps` liest
  `BetterMaps.lua`.

## Befehle

```
/bmaps                          Hauptfenster auf/zu
/bmaps hub <Seite>              Hauptfenster auf einer Seite; /bmaps hub debug prüft die Beschriftungen
/bmaps suche [Text]             Einstellung im Hauptfenster suchen (englisch: search)
/bmaps options                  Einstellungen im Spielmenü
/bmaps lang auto|<Code>         Sprache des Addons (en, de, fr, es, ru, pt, it, ko, zhCN, zhTW)
/bmaps minimap [reset|debug]    Minimap-Knopf an/aus, zurück an seinen Platz oder Zustand
/bmaps symbole [an|aus|standard]  Seite Kartensymbole; alle Kartensymbole an, aus oder auf Standard
/bmaps flight                   Flugpunkte auf der Weltkarte an/aus
/bmaps flights                  Flugpunkte der offenen Karte auflisten
/bmaps flightreset              entdeckte Flugpunkte dieses Charakters vergessen
/bmaps flugzeit an|aus|sperren|zurücksetzen|vorschau|liste|löschen  Flugzeiten-Leiste; debug
/bmaps mapdebug                 Diagnose der Symbole auf der offenen Weltkarte
/bmaps perf [Sekunden]          misst die Rechenzeit der Karte pro Bild (1–30 s, Standard 5)
/bmaps zoom off|2|3|4           tieferer Karten-Zoom
/bmaps zoom keep on|off|clear   Kartenansicht je Karte merken; clear vergisst alle
/bmaps zoom zone on|off         nach Gebietswechsel zu mir springen (Karte auf deine Position)
/bmaps zoom debug               Diagnose der gemerkten Kartenansicht
/bmaps switch on|off|debug      Karte folgt dir
/bmaps maptile <fileDataID>     Textur 10 Sekunden lang zeigen
/bmaps terrain off|zoom|always|only|toggle  Geländekarte (toggle = nächste Ansicht); /bmaps terrain debug
/bmaps vorladen aus|umgebung|alles|jetzt  Geländekacheln im Hintergrund vorladen; debug
/bmaps unerforscht anzeigen|abdunkeln|ausblenden|umschalten|stärke <10-80>  unerforschte Gebiete aufdecken, abdunkeln oder leer lassen; debug
/bmaps labels zones|subs|levels|outlines on|off  Beschriftung; /bmaps labels debug
/bmaps labels size zones|subs <50-200>  Schriftgröße der Beschriftung in Prozent
/bmaps labels zoom <0-80>         Namen beim Hineinzoomen verkleinern (Prozent)
/bmaps scale <50-200>|reset|on|off  Größe des Kartenfensters; /bmaps scale debug
/bmaps blackout an|aus|umschalten  durchsichtige Balken neben der maximierten Karte; debug
/bmaps standort                 Karte auf deine Position; an|aus|umschalten (Knopf), debug
/bmaps standort verfolgen an|aus|umschalten  Karte läuft mit deiner Position mit (Knopf „Verfolgen“)
/bmaps caves off|inside|always  Höhlenkarten; zoom on|off, flip, floors all|top, debug
/bmaps way <x> <y>              Wegpunkt; /bmaps way clear|share|debug
/bmaps poi [Art] on|off         Kartenpunkte; /bmaps poi debug
/bmaps dungeon [Name]           Instanzkarten; /bmaps dungeon debug (Raum, Zonentext, Positionsstatus)
/bmaps dungeon map an|aus|umschalten  Instanzkarte in der Weltkarte
/bmaps dungeon weltkarte|instanzkarte|karte  in einer Instanz: Weltkarte, Instanzkarte, umschalten
/bmaps dungeon journal an|aus        Kartenbilder aus dem Dungeon-Journal
/bmaps dungeon map größe 10–40     Größe der Boss-Symbole in der Weltkarte
/bmaps bossexport               gelernte Boss-Positionen und Beute als Lua-Text
/bmaps bossdebug                Boss-Positionen, Beute, Sichtungen, Räume, BetterSync-Stand
/bmaps quests [debug|clear]     gelernte Instanzquests: Zählung, Einzelheiten, löschen
/bmaps quests find <Text>       Quest/NPC suchen; show <Nr> wählt einen Treffer; clear-x entfernt das X
/bmaps passages on|off|reset    Zonenübergänge; /bmaps passages debug
/bmaps errors [show|clear|test] Fehlerspeicher
/bmaps version                  eigene Version und höchste gesehene Version
/bmaps debug                    Version, Sprache, Module, Stand von GuildAtlas
/bmaps help                     Befehle auflisten
/bettersync on|off|status       Daten an den Autor: an, aus, Stand
```

Deutsche Wörter gehen ebenso: `folgen`, `gelaende`, `hoehlen`, `wegpunkt`,
`kartenpunkte`, `instanz`, `uebergaenge`, `fehler`, `symbole`. `/bm` gehört zu
BetterMessenger und wird von BetterMaps nicht benutzt.

## Zusammen mit GuildAtlas

- **Übernahme:** Beim ersten Start kopiert BetterMaps einmalig die
  Karten-Einstellungen von GuildAtlas (Zoom, Gelände, Höhlen,
  Wegpunkt-Optionen, Kartenpunkte, Übergänge, Sprache, Versionshinweise,
  Schalter des Fehlerspeichers) samt aktuellem Wegpunkt, Pfeilposition,
  Instanznotizen, Bosspositionen und Instanzfenster. Das geschieht nur,
  solange BetterMaps noch seine Standardwerte hat; GuildAtlas behält seine
  Daten. Jeder Charakter übernimmt außerdem einmalig seine entdeckten
  Flugpunkte. Eine Chatzeile nennt, was übernommen wurde.
- **Hinweis:** GuildAtlas bis 4.10.x zeigt die Karten-Funktionen noch selbst.
  Ist so eine Version geladen, weist BetterMaps einmal je Konto darauf hin,
  GuildAtlas auf 4.11.0 zu aktualisieren. Ab 4.11.0 hat GuildAtlas die
  Karten-Funktionen nicht mehr, dann gibt es keinen Hinweis.
- **Zusammenspiel:** Geteilte Wegpunkte (`GQHWAY`) sowie Instanznotizen und
  Bosspositionen (`GQHNOTE`) laufen über dieselben Addon-Nachrichten wie in
  GuildAtlas – BetterMaps-Nutzer und Gildenmitglieder mit GuildAtlas 4.10.x
  tauschen sie untereinander aus.

## Versionshinweis

BetterMaps tauscht seine Versionsnummer mit anderen BetterMaps-Nutzern in
Gilde und Gruppe aus (Addon-Nachricht `BMAPVER`). Hat jemand eine neuere
Version, meldet eine Chatzeile je Sitzung: „BetterMaps by Atommoehre: neue
Version X (du hast Y). Update über CurseForge.“ Dieser Hinweis und die
Versionszeile beim Login lassen sich auf der Seite „Einstellungen“
abschalten.

## Gespeicherte Daten

`BetterMapsDB` (Konto: Einstellungen, Wegpunkt, Instanznotizen,
Bosspositionen, Fehlerspeicher) und `BetterMapsCharDB` (Charakter: entdeckte
Flugpunkte); außerdem gelernte Boss-Positionen und Beute (`bossLearned`,
`lootLearned`, `itemNames`), Sichtungen ohne Position (`bossSeen`), das
Raumprotokoll (`roomsSeen`), gelernte Friedhöfe (`graveyardsLearned`), gelernte
Flugzeiten (`flightTimes`, `flightTimeNodes`) und
zwischengespeicherte Blizzard-Bossdaten.
BetterMaps sendet nur dann etwas an andere Spieler, wenn du einen Wegpunkt
teilst, Instanznotizen an die Gilde schickst, Gelerntes mit der Gilde teilst
(abschaltbar) oder für den Versionsvergleich.

## Daten an den Autor

GuildAtlas, BetterMaps und BetterMessenger teilen sich eine kleine
Bibliothek, BetterSync (in GuildAtlas heißt sie AtlasSync by Atommoehre). Sie sammelt von BetterMaps gelernte Boss-Positionen (mit Raumname und Merker „raumgenau“), Sichtungen von Bossen ohne Position (mit dem Zonentext), die Namen der Instanzräume, die du durchquerst (Zonen- und Minikarten-Text), Orte von Questgebern und Abgaben bei Instanzquests (Quest-ID, NPC-ID und Name, außerhalb Zone und Koordinaten, innerhalb Instanz und Raum), Boss-Beute (Gegenstandsnummer, Anzahl, Name), gelernte Friedhöfe (Kontinent, Weltkoordinaten, Zahl der Messungen, Quelle, Karte) und kurze Fehlerzusammenfassungen und sendet sie an den Addon-Autor.

Beim ersten Start nach der Installation fragt ein kleines Fenster mitten auf
dem Bildschirm einmal (für alle drei Addons gemeinsam), ob das geschehen darf:
„Einschalten“ oder „Ausschalten“. Bis zur Entscheidung wird nichts gesendet;
die Daten warten nur lokal. Im Kampf erscheint das Fenster nicht (es folgt nach
dem Kampf). Seit BetterMaps 1.7.0 (BetterSync Stand 4) nennt der Text auch
Instanzräume und Questgeber-Orte; deshalb erscheint das Fenster einmal erneut,
auch wenn du schon zugestimmt hattest.

- Gesendet wird nur an den Addon-Autor, per Addon-Flüstern, wenn er in deiner
  Gilde online ist. Nachrichten von Spielern außerhalb der Gilde werden
  verworfen. Weil Addon-Nachrichten nur Gildenmitglieder erreichen, empfängt der
  Autor nur von Spielern seiner Gilde und nur, solange er online ist; bis dahin
  warten die Daten lokal.
- Sonst wird nichts gesammelt – keine Chats, keine persönlichen Daten.
  Fehlerzähler sind Daten über das Addon selbst. Den Absendernamen sieht nur
  der Autor.
- Jederzeit ab- oder anschaltbar: `/bettersync off` / `/bettersync on`, der
  Schalter „Daten an den Addon-Autor senden“ in den Einstellungen oder
  `/bettersync fenster`, das das Entscheidungsfenster erneut zeigt. Der Schalter
  gilt für alle drei Addons zugleich.
- `/bettersync status` zeigt Warteschlange, Sammler und Statistik,
  `/bettersync versions` die eigenen und die höchsten in der Gilde gesehenen
  Versionen.
- Versionshinweis: Jeder Client sendet die Liste seiner Versionen dieser Addons
  an die Gilde (nach dem Login und alle 30 Minuten). Hat jemand eine neuere
  Version, kommt nur eine Chatzeile – je Addon und Version höchstens einmal
  pro Sitzung, nach dem nächsten Login wieder einmal. Ein Fenster in der
  Bildschirmmitte gibt es dafür nicht (mehr).

Beim Addon-Autor (Sammler-Modus) werden empfangene Positionen gemittelt und Beute gezählt wie
beim Teilen in der Gilde; `/bmaps bossexport` enthält damit alles Gesammelte. Der Speicher
beim Autor fasst bis zu 20.000 Einträge. Gesammelte Positionen, Raumtexte, Quest-Orte und Friedhöfe
können in spätere Versionen als mitgelieferte Daten einfließen.

## Danksagung und Quellen

- **ForeverDungeonJournal von Exehn:** Die Kartenbilder der Instanzkarten
  (gezeichnete Karten für Halle der Thanen, Ruinen von Lordaeron, Dalaran und
  Ausgrabungsstätte: Sumpfland sowie die Flicken auf Blizzards Dungeonkarten)
  stammen aus ForeverDungeonJournal 1.6.2 von Exehn. Übernommen sind
  ausschließlich diese Bilder – keine Bosse, Positionen, Eingänge,
  Etagenübergänge, Quests, Beute oder Texte. Die Lage der gezeichneten Karten
  in der Welt hat BetterMaps selbst aus dem Grundriss der Spieldaten bestimmt.
- Alle übrigen Karten- und Instanzdaten stammen aus den Spieldateien.

## Bibliotheken

LibStub, CallbackHandler-1.0, LibDataBroker-1.1 und LibDBIcon-1.0 sind für
den Minimap-Knopf enthalten.

BetterSync-1.0 (eigene Bibliothek, gemeinsam für GuildAtlas, BetterMaps
und BetterMessenger; die neueste Version gewinnt; in GuildAtlas als AtlasSync by Atommoehre angezeigt) trägt die Daten an den Autor.

## Sprachen

BetterMaps spricht zehn Sprachen:

| Sprache | Kurzcode | Clientcode |
|---|---|---|
| Englisch | `en` | enUS, enGB |
| Deutsch | `de` | deDE |
| Französisch | `fr` | frFR |
| Spanisch | `es` | esES, esMX |
| Russisch | `ru` | ruRU |
| Portugiesisch (Brasilien) | `pt` | ptBR |
| Italienisch | `it` | itIT |
| Koreanisch | `ko` | koKR |
| Chinesisch (vereinfacht) | `zhCN` | zhCN |
| Chinesisch (traditionell) | `zhTW` | zhTW |

**Sprache wählen.** Die Einstellung „Automatisch (Client)“ (`auto`, Standard)
richtet sich nach der Sprache des Spiel-Clients. Eine feste Sprache lässt sich
an drei Stellen wählen:

- Spielmenü → Optionen → AddOns → BetterMaps: Auswahlliste mit den
  Sprachnamen in der jeweiligen Sprache;
- Hauptfenster, Seite „Einstellungen“: Sprachknöpfe;
- `/bmaps lang <Code>` mit Kurzcode (`fr`) oder Clientcode (`frFR`);
  `/bmaps lang auto` schaltet zurück auf automatisch. Ein unbekannter Code
  gibt die Liste der gültigen Codes aus.

Nach dem Wechsel weist BetterMaps darauf hin, dass die Änderung nach
`/reload` vollständig wirkt.

**Rückfall.** Fehlt ein Text in der gewählten Sprache, erscheint der
englische; fehlt auch der, steht der interne Schlüsselname da. Alle zehn
Sprachen haben denselben Umfang: Hauptfenster, Knöpfe, Tooltips,
Einstellungen, Hilfe, Fehler- und Debug-Ausgaben, Quest-Panel sowie
Einwilligungsfenster und Meldungen von BetterSync (BetterSync-1.0 Stand 5
holt seine Texte beim Addon ab).

**Namen aus den Spieldaten.** Die Namen von Transporten, Eingängen,
Instanzen, Höhlen, Zonenübergängen, Orten und Bossen stammen aus den
Spieldaten; die Datentabellen des Addons enthalten sie nur deutsch und
englisch. Sind Client- und Addon-Sprache gleich, gilt der Name des
Spiel-Clients (inklusive Hotfixes). In den übrigen Sprachen nimmt BetterMaps
den Namen, den das Spiel selbst liefert (also die Clientsprache), sonst den
englischen.

### Grenzen

- Namen aus den Spieldaten (Instanzen, Bosse, Orte, Zonenübergänge, Höhlen)
  liegen im Addon nur deutsch und englisch vor; siehe oben.
- Geistheiler werden über den NPC-Namen nur auf Deutsch und Englisch
  erkannt; die Erkennung über die NPC-ID wirkt in allen Sprachen.
- Pfeilglyphen und sehr lange Übersetzungen in schmalen Spalten des
  Hauptfensters sind im Spiel noch zu prüfen.
- Die Übersetzungen sind noch nicht von Muttersprachlern geprüft. Wer einen
  falschen oder holprigen Text findet, schreibt bitte einen Kommentar auf
  CurseForge.

### Übersetzen

- `Locales.lua` enthält die Mechanik: `ns.registerLocale(code)`, die
  Texttabelle `ns.L` mit Rückfall auf Englisch, `ns.applyLanguage`,
  `ns.languageCode`, `ns.hasText` und `ns.dataName` (Namen aus den
  Datentabellen).
- Der Ordner `Locales/` hat eine Datei je Sprache: `enUS.lua` (Basis mit 929
  Texten), `deDE.lua`, `frFR.lua`, `esES.lua`, `ruRU.lua`, `ptBR.lua`,
  `itIT.lua`, `koKR.lua`, `zhCN.lua`, `zhTW.lua`. Jede Datei beginnt mit
  `local L = ns.registerLocale("<code>")`, danach folgen Zeilen
  `L.KEY = "…"`.
- Eine Übersetzung verbessern: in der Datei der Sprache den Text hinter `=`
  ändern. Platzhalter wie `%s` und `%d` in derselben Reihenfolge lassen,
  Farbcodes (`|cff…|r`) unverändert lassen. Neue Texte kommen zuerst in
  `enUS.lua` und dann in die Übersetzungen – nie als Klartext in den Code.
- Korrekturen gern als Kommentar auf CurseForge.
