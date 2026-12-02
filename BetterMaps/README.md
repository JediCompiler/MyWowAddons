# BetterMaps

Deutsche Anleitung: [README.de.md](README.de.md)

BetterMaps extends the world map of World of Warcraft: Forever.

- **Flight points** of the shown zone with their status per character
  (discovered, not yet discovered, unknown, other faction).
- **Flight timer bar** – while flying, a bar below the minimap (movable) shows
  the remaining flight time, calculated from the game's flight paths and
  calibrated with your own flights.
- **Deeper map zoom** – up to 4× beyond the game's own limit.
- **Map follows you** into cities and areas with their own map.
- **Terrain map** from the minimap tiles under the zone, continent and world
  map – optionally as **"Terrain only"** without Blizzard's painted map, with
  gold zone names, level ranges, place names and zone borders – and
  **cave maps** for caves and underground cities.
- **Waypoints** – Ctrl+click or middle-click on the map, the game's own map
  marker, an optional direction arrow, a floating marker in ping style and
  sharing with your group.
- **Route to the destination** – a red dot trail from your position to your
  waypoint, the map pin, the quest search target or the tracked quest, on the
  world map and the minimap. It follows roads and terrain from your client's
  own game data and goes around water and steep slopes (`/bmaps route`).
- **Map points** – transports, dungeon entrances and spirit healers.
- **Zone passages** – green arrows at the paths between zones.
- **Instance maps** – maps of dungeons and raids with bosses, quests, your own notes
  and sharing with the guild; opens by itself when you enter.
- **Player arrow** – your own arrow on the world map larger (100–300 %) and
  in seven colors.
- **Data broker display** – zone, subzone and coordinates in Bazooka, Titan
  Panel or ChocolateBar and in the tooltip of the minimap button.
- **Ten languages** – follows the game client or a language of your choice.

BetterMaps contains the map features of the addon GuildAtlas as a separate
addon. Its sister addons are **GuildAtlas** (guild, professions, nameplate
icons, banners) and **BetterMessenger** (messenger for whispers and chats).

## Installation

Copy the folder `BetterMaps` to:

```
World of Warcraft\<client folder>\Interface\AddOns\BetterMaps\
```

Then restart the game client completely (new addon folders are only picked up
on a full restart) and make sure `BetterMaps` is enabled under "AddOns" on the
character selection screen.

## The main window

Open it with `/bmaps` (or `/bettermaps`), with a left-click on the map button
at the minimap or with the entry in the addon compartment next to the minimap.
The window has a sidebar with these pages:

| Page | Contents |
|---|---|
| Start | short overview, the most important commands, error log counter |
| Map | flight points, map zoom, remember map view, jump to me after a zone change, map follows you, terrain, cave maps, legend |
| Map symbols | every symbol on the world map, the minimap and in the dungeon view on/off, "All on", "All off", "Defaults" |
| Waypoints | arrow, minimap dot, sharing, floating marker, ping style, sound |
| Map points | transports, dungeon entrances, spirit healers, point size, spirit healer dot size |
| Passages | zone passage arrows, arrow size, restore hidden arrows |
| Instances | open the instance maps, accept notes from the guild |
| Settings | language, minimap button, version notices, error log |

Every setting applies immediately. `/bmaps hub <page>` opens a page directly
(`start`, `map`, `symbols`, `waypoints`, `points`, `passages`, `instances`, `settings`;
German words like `karte` or `wegpunkte` work as well). Esc closes the window.

### Searching for a setting

The search field "Search setting…" sits at the top right of the window's title
bar and is there on every page. Type at least one letter and a list of up to
eight suggestions appears below the field: the name of the setting, below it
the page and section where it lives ("Map · Terrain") and the beginning of its
tooltip. The search ignores upper and lower case and umlauts (in German,
`gelande` and `Gelände` both find "Gelände"), and searches names, tooltips, page
and section titles and the choices of selection fields. With several words, all
of them have to match. Names that start with the search come first, then names
that contain it, then matches in the page or section, then matches in the
tooltip. The pages themselves are suggestions too ("Open page").

- **Arrow up/down** moves the selection, **Enter** picks the marked suggestion
  (or the first one), **Esc** empties the field and closes the list. With the
  mouse: hover highlights, a click picks.
- Picking a setting opens its page, scrolls to it and outlines it in gold for
  a moment. Picking a page just opens it.
- The × at the right end of the field empties it; a click outside the list,
  changing the page or closing the window closes the list.
- `/bmaps search <text>` (German `/bmaps suche <Text>`) opens the window, puts
  the text into the field and shows the suggestions; without text the field
  just gets the focus.

### Using it without a mouse wheel (touch, Stream Deck, keyboard)

Every list and page in the main window, in the instance window (boss list,
loot, quests, instance picker) and in the error log can be moved without a
mouse wheel:

- **Swipe** – hold the left mouse button (or a finger) on the list or a row
  and drag vertically; the content follows the finger. A click after a swipe
  does not trigger the row, a short tap does. In the boss list, dragging
  horizontally still takes the boss onto the map.
- **Grab the scrollbar** – a 14 pixel wide grip area lies over the narrow
  scrollbar of the pages: dragging the thumb scrolls, a tap on the track jumps
  there. The thumb gets wider while hovered.
- **Keys** – under *Key Bindings → AddOns → BetterMaps* there are "Scroll up",
  "Scroll down", "Page up" and "Page down" (handy for Stream Deck keys). They
  move the list under the mouse pointer, otherwise the one used last. While
  the main window or the instance window is open, Page Up/Page Down work
  without a binding. There is also "Switch between instance map and world map
  in instances".

## Game menu page

Game menu → Options → AddOns → BetterMaps has a button that opens the main
window, buttons for each page and the language switch.

## Minimap button

- Left-click: main window
- Shift+left-click or right-click: settings in the game menu
- Drag: move the button

`/bmaps minimap` shows or hides it, `/bmaps minimap reset` moves it back to
its default position, `/bmaps minimap debug` shows the state of the button (helpful if
another addon still shows it).

## Flight points on the world map

The world map shows the flight points of the displayed zone – **all** of them
that the game knows for this map, including those not yet discovered.

The positions come **live from the game** (`C_TaxiMap`). The addon contains no
hand-maintained list of coordinates; if a zone is added or a flight point
moves, the display stays correct without an addon update.

### Why the addon keeps track of discovered flight points itself

The game provides an "undiscovered" field for each flight point. In the
current Forever beta this field is **not usable**: every flight point counts
as discovered there, including those the character has never visited.
Everything would be green.

BetterMaps therefore keeps **its own list per character**. It is filled
in two ways:

1. **At the flight master.** When the flight master window opens, the addon
   reads its list of nodes. Every flight point that the window lists as
   reachable or as the current location counts as discovered from then on.
   Unreachable flight points are **not** added – and flight points once added
   are never removed. At the same time the addon notes that this
   **continent** has been synchronised.
2. **On discovery.** When the game reports "New flight point discovered", the
   addon looks for the flight point closest to your position on the zone map
   and adds it. The new point turns green immediately.

| Colour | Meaning |
|---|---|
| green | flight point is **discovered** |
| yellow | flight point is **not yet** discovered |
| white | **status unknown** – this continent has never been synchronised |
| grey | flight point of the **other** faction (takes precedence over the other three) |

White points disappear as soon as you have talked to **a flight master on
this continent** once: after that every point is either green or yellow. Once
per continent and character is enough. When you first open the world map on
a continent that has not been synchronised yet, the addon writes a hint to
the chat once per session.

The list belongs to the **character**, not to the account
(`BetterMapsCharDB` in the `SavedVariables`), because every character has
its own flight points. It survives `/reload` and restarts. `/bmaps flightreset`
clears it for the character you are currently playing.

Hovering over an icon shows the name of the flight point and its status.
Clicks pass through the icons: dragging and zooming the map works as usual.

By default only your own faction's and neutral flight points are shown. To
see the other side's as well, turn on "Also show the other faction's flight
points" on the "Map" page of the main window.

The icons keep their size when zooming; the size is set in the settings
window between 10 and 40.

The display can be turned off in the main window or with `/bmaps flight`.
`/bmaps flights` writes a summary to the chat: which map is currently shown,
which continent it belongs to, whether that continent has been synchronised,
how many nodes the map has, how many of them are shown, and how many are
discovered, not discovered or without status – plus the first ten names with
their status.

### Limits

- Flight points are only shown on maps for which the game provides any.
  Depending on the client, continent and world maps may therefore stay empty;
  the zone map is the normal case.
- As long as a continent has not been synchronised, **all** of its points are
  white. The addon does not guess – it prefers "unknown" to something wrong.
- Synchronising at a flight master covers the flight points that **this**
  flight master serves. Points on the same continent that cannot be reached
  from there stay yellow until they are discovered or become reachable from
  another flight master.
- Synchronising on discovery looks for the nearest point within roughly 8 % of
  the map width. If the character is very far from the flight master at the
  moment of discovery, this does not apply; the point then turns green at the
  next flight master visit.
- The client sometimes shows flight points **itself**. Two icons then lie on
  top of each other. If that bothers you, turn off the addon's display with
  `/bmaps flight` – or keep it precisely because Blizzard does not show the
  undiscovered points.
- The addon draws its own frames over the visible part of the map and keeps
  them in place while you zoom and move the map. It does not hook into the
  game's pin handling. Blizzard's own flight point icons remain untouched.
- Nodes with locked values or a position outside the map are skipped;
  `/bmaps flights` counts them as "not evaluable".

## Deeper world map zoom

The world map can be zoomed in further than the game allows, similar to
Carbonite. The setting "Map zoom" on the "Map" page of the main window offers
Off / 2× / 3× / 4× (default 3×); `/bmaps zoom off|2|3|4` does the same. The
factor refers to the game's deepest zoom level: with 3× the deepest step is
three times as large as before. The addon only appends extra zoom steps
behind the game's own ones (3 per factor step), so the mouse wheel, zoom
buttons and dragging keep working as usual. A change takes effect at once on
an open map, otherwise the next time the map is opened. At high zoom the map
art becomes softer, because the game only scales up its map tiles.

Deliberate exception to the permanent rule "no writes into Blizzard's world
map": the map zoom appends its steps to Blizzard's `ScrollContainer.zoomLevels`
(since 1.5.8 without a hook: an independent map watcher notices newly created
zoom levels on the next frame; in gamepad safe mode this does not happen at
all). With the Lua error display
switched on, opening the map can therefore show a harmless "action blocked"
message (`ADDON_ACTION_BLOCKED`); the map keeps working normally. The rebuild
from 4.4.0/4.4.1 (extra zoom without this access) was taken back in 4.4.2,
because dragging and zooming did not work reliably with it.

**Remember map view** (switch on the "Map" page, on by default;
`/bmaps zoom keep on|off`): the game resets the world map to its default view
every time it is opened and on every map change. With this switch the addon
remembers the last zoom level and position for each map and restores them one
frame after the map was opened or changed (via the map's own
`InstantPanAndZoom`). Maps without a saved view keep the game's default view.
Nothing is restored during combat, and a cave zoom that is due at the same
moment takes precedence; its result is remembered afterwards. Changes in the
first half second after opening the map are not saved, because the game's own
reset runs then. Since 1.9.8 the addon checks again 0.2 and 0.6 seconds after
the restore: if the game has reset the zoom in the meantime and you did not
zoom or drag yourself, it restores the view again (at most three times); until
this follow-up check is over nothing is saved, so the game's reset never counts
as your choice. At most 150 maps are kept, the oldest are dropped;
`/bmaps zoom keep clear` forgets all saved views, `/bmaps zoom debug` shows the
saved maps, the last restore with its follow-up check, the last saved view and
the current view.

**Jump to me after a zone change** (switch on the "Map" page right below
"Remember map view", on by default; `/bmaps zoom zone on|off`): when you close
the map, the addon remembers the view per character and also the zone you are
standing in (`C_Map.GetBestMapForUnit`). If you are still in the same zone the
next time you open the map, exactly that view comes back. If you have changed
zones in the meantime, the addon drops the old view, shows the map of your zone
and centers it on your position (`C_Map.GetPlayerMapPosition`) – with the
remembered zoom level of that map, otherwise with the zoom density you used
last. If no zoom level is known, the game's default view stays; if your
position is unknown, the normal path applies (remembered view of the map). The
same centering happens while the map is open when "Map follows you" switches
the map because of a zone change. There is no jump in combat, in instances, in
gamepad safe mode or while a cave zoom is pending. The switch only works
together with "Remember map view"; switched off, the view from closing is kept
even after a zone change (as up to 1.25.0). `/bmaps zoom debug` shows the
switch, the player map now and at closing, the last zone change and the last
jump.

## Map follows you

When you enter a city or an area with its own map, the open world map
switches to that map automatically, and back to the zone map when you leave.
This covers the inner city maps of the client: Stormwind (1453), Orgrimmar
(1454), Ironforge (1455), Thunder Bluff (1456), Darnassus (1457) and the
Undercity (1458), and every other area for which the game reports its own
map. The addon asks the game which map fits your position
(`C_Map.GetBestMapForUnit`) shortly after each change of area and once per
second while the map is open, and only changes the map shown (`SetMapID`);
it does not zoom or pan on its own. With "Jump to me after a zone change" on
(the default), "Remember map view" centers the map on your position after such
a zone change, even if the previous map center lay outside the new map. With
"Map follows you" off, the open map stays as it is.
It also checks in the first frame after the map is opened whether the game
shows the right map (in the Undercity the game opens Tirisfal, for example),
and while the map is open it switches back on its tick if the map shown
differs. If the game only reports the zone inside a capital city, the addon
recognises the city map by the zone or minimap zone name.

If you have browsed the map yourself (another zone, the continent), the
addon stays quiet until your next change of area. Choosing your own map
again or closing the map lifts the block. In combat the map is not switched;
that happens right after the fight. The setting "Map follows you" on the
"Map" page (default on) and `/bmaps switch on|off` turn it on and off;
`/bmaps switch debug` shows the best map, the map shown, the last switch,
whether you have browsed by hand, the check on opening, the city fallback by
name and the number of switches since login.

## Gamepad safe mode

When a controller is used the game switches the gamepad cursor whenever a
window opens or closes, and it blocks that switch ("blocked from an action only
available to the Blizzard UI") when an addon has touched the world map before.
The switch "Gamepad safe mode" on the "Map" page (default on) therefore leaves
the world map to the game: the map is opened the game's own way, clicks on
passage arrows and dungeon points open the target map through the game, and
finer zoom, remembering the map view, cave zoom and "map follows you" pause.

The mode only takes effect when a controller is actually used – the game's
gamepad support being switched on is not enough. BetterMaps counts a
controller as used as soon as the game reports it as active, or gamepad cursor
control, gamepad freelook or a pending gamepad cursor switch is detected. It
remembers this until the end of the session and for the next login, so
controller players are protected right from the start; after a whole session
without a controller the mode is no longer in effect. Finer zoom levels already
added stay until the next /reload when the mode starts mid-session.
Independent of the switch, BetterMaps never opens the world map or the options
itself while the game has a gamepad cursor switch pending.

Since 1.5.13 BetterMaps shows only the terrain map on the world map in gamepad
mode; everything else (pins, zone info, caves, tooltips, finer zoom, "remember
map view", "map follows you", map switching) stays off there, because otherwise
the Forever client blocks its gamepad controls and freezes in gamepad mode.
`/bmaps gamepad gelaende on|off` switches the terrain map in gamepad mode. In
mouse mode everything works as usual.

Since 1.5.5 BetterMaps also detects the game's gamepad mode without a
connected controller, by Blizzard's gamepad action bar (since 1.5.6: once it
was visible in the session, safe mode stays until the next /reload; if the bar
exists and was never visible, safe mode rests so mouse zoom stays). In safe mode
BetterMaps no longer sets, clears or super-tracks the game's map pin itself
(arrow, minimap dot and sharing keep working); a map pin set in the game is
still adopted. Reason: these calls ran the game's gamepad bar under
BetterMaps' identity, closing the map then got
`SetPreferredGamepadInteractTarget()` forbidden and the game froze.

Since 1.5.4 the mode also takes effect right from loading as soon as a
controller is connected (even after a crash where nothing was saved), and when
a controller is plugged in during the session.

`/bmaps gamepad on|off` turns it on and off; `/bmaps gamepad always` makes it
take effect without any detection (set it once with mouse and keyboard, then
play with a controller). `/bmaps gamepad` shows whether the game's gamepad
support is on, whether a controller was used (this session or last session),
how many controllers are connected, whether a cursor switch is pending and
whether the mode is in effect.

## Zone info

When you move the mouse over a zone on a continent map, or have a zone map
open with the mouse over the map, BetterMaps shows up to three lines below the
game's zone name: the level range of the zone (colored by your level: red
below, yellow inside, green up to 4 levels above, gray beyond), the
recommended level to enter it (not in starting zones) and the fishing range,
from the minimum skill needed to cast up to the skill from which no fish gets
away any more. The values are a maintained table with the classic ranges;
zones without data show nothing. The switch "Zone info on the map" on the
"Map" page (default on) and `/bmaps zones on|off` turn it on and off;
`/bmaps zones` shows the state and the number of zones with data.

## Terrain map

When you zoom in, the addon lays the game's own minimap tiles under the
world map, so you can see every house, path and river instead of the painted
zone map. The setting "Terrain" on the "Map" page of the main window offers
Off / When zoomed in (default) / Always / Terrain only; `/bmaps terrain
off|zoom|always|only` does the same. Like Stormwind, the terrain map also shows
the inside of Ironforge: the city is built into the terrain tiles instead of
being laid over them as a separate cave map.

- **When zoomed in**: the terrain fades in as soon as the map reaches the
  game's own deepest zoom level and stays through the extra steps of the
  deeper map zoom.
- **Always**: the terrain is shown on every map up to the Azeroth world map
  (both continents side by side), as long as the map has no more than 1200
  real tiles; larger maps load only the visible part plus a three-tile
  margin.
- **Terrain only** (since 1.9.0): like "Always", but Blizzard's painted map
  disappears completely – satellite view on a dark blue background
  (RGB 18/36/50), regardless of the two sliders.
- **Map view button** (since 1.24.0): the small round button at the bottom
  left of the map cycles through three views with each click – normal map
  (Blizzard's map with all BetterMaps symbols) → terrain when zoomed in →
  terrain only → normal map. A legend above the button shows the active view
  (white with a gold dot); click a line to choose that view directly. The
  legend appears while the mouse is over the button or the legend and for
  2.5 seconds after a click, never in the dungeon view. The tooltip names the
  active view and the next one; the icon changes with the view. From "Always"
  (only selectable in the settings) the next click goes to the normal map.
  `/bmaps terrain toggle` and the key binding "Switch map view" (Key Bindings
  → AddOns → BetterMaps, unbound by default) cycle the same way.
- **Labels** (since 1.9.0): zone names in large gold capitals with a dark
  outline, the level range below in the faction colour (blue Alliance, red
  Horde, yellow contested); capitals in gold. When zoomed in, place names are
  added, smaller and in cream white; overlapping place names are left out.
  Since 1.9.8 the names get smaller when zooming in: screen size = base size ×
  (1 − share × zoom level), so with the default 50% they are half the size
  when fully zoomed in, never smaller than 6. Slider "Shrink names when
  zooming in (%)" below the size sliders (0–80%, 0 = always the same size) or
  `/bmaps labels zoom <0–80>`. The world map shows zone names only. **Zone borders** can be drawn as white lines (off by default, not on
  the world map). Switches "Zone names", "Place names", "Level ranges",
  "Zone borders" in the "Terrain" section, or
  `/bmaps labels zones|subs|levels|outlines on|off`; `/bmaps labels debug`
  shows the state. Names come from `MapZoneLabels.lua`, borders from
  `MapOutlines.lua` (client data); inns and vendors are not part of the client
  data and are missing on purpose.
  Label size: sliders "Zone and city names – size" and "Place names – size"
  (50–200%, default 100%) or `/bmaps labels size zones|subs <50–200>`. On the
  world map zone names are drawn a little smaller; overlapping zone names are
  moved down one line or left out there (starting zones first).
  Coast masks (1.9.1) cut coast tiles along the real coastline.
- **Map window size:** drag the grip at the bottom right of the windowed map
  to make it larger or smaller – the map scales along (50–200%). Slider
  "Map window – size", "Reset (100%)" and the switch "Show the resize grip"
  on the Map page, or `/bmaps scale <50–200>|reset|on|off`. The maximized map
  is left alone; in combat the size is applied after combat. Labels and zone
  borders keep their set screen size (since 1.9.2): a larger window offers
  more room, so fewer names are left out; while dragging the grip they follow
  in short steps. `/bmaps labels debug` shows the window scale. The grip only
  exists in the windowed map; in fullscreen (Blizzard's maximize button) the
  map is already as large as it gets.
- **Fullscreen without black bars** (since 1.9.5): in the maximized map the
  black bars to the left and right of the map become transparent, so you
  still see the game world next to it. The map, its frame and buttons stay
  as they are; clicks next to the map still do not reach the world. Switch
  "Fullscreen: hide the black border" on the Map page (on by default) or
  `/bmaps blackout on|off|toggle` (`/bmaps blackout debug` for diagnostics).
- **"My position" button** (since 1.12.0): right of the round terrain button
  at the bottom left there is a second round button with the player arrow.
  A click centers the map on your position; if you stand on another map, it
  switches there. When zoomed in the zoom is kept, when fully zoomed out
  BetterMaps uses the saved zoom density or a middle step. If the game resets
  the zoom after the map switch, the view is restored right away. In combat
  only a note, in gamepad safe mode nothing; in instances only the map
  switch; hidden in the dungeon view. Switch “"My position" button on the
  world map” on the Map page (on by default), `/bmaps locate` (alias
  `standort`), `/bmaps locate on|off|toggle|debug` and the key binding
  "Center map on my position" (Key Bindings → AddOns → BetterMaps, unbound by
  default). Since 1.19.0 the "Follow me" button sits right next to it (see
  below).
- The terrain lies above the game's map art and the exploration overlay, but
  below all map icons (quests, flight points).
- It also shows **unexplored areas**: the minimap tiles have no fog of war.
- The tiles come from the file `MapTiles.lua` (a list of tile file IDs per
  continent). Its data state belongs to a game patch; new or changed areas
  after a patch only appear once the list has been updated. Where the list
  has no tile (open sea), the dark background shows instead.
- **Dark background and soft edges** (since 1.8.1): a dark blue-grey
  background covers the painted map under the terrain, so seas and the edges
  of the tile area no longer meet the colourful map with hard black lines.
  Tiles next to a missing tile fade softly into the background. The slider
  "Darken background under terrain" (0–100 %, default 100 %) sets how strongly
  the painted map is covered; at 0 % the terrain lies directly on the painted
  map as before, without soft edges. "Terrain map opacity" (20–100 %, default
  100 %) makes the whole terrain layer translucent. Both sliders are in the
  "Terrain" section of the "Map" page and take effect immediately.
- When you zoom back out below the threshold, the terrain fades out over
  0.3 seconds instead of vanishing at once.
- **Smooth dragging and zooming** (since 1.9.4): when a map opens, BetterMaps
  lays out all of its tiles once – the visible part first, the rest in steps
  over the next frames. After that the tiles simply move with the map while
  you drag and zoom, without reloading. Zooming only adjusts the labels at
  short intervals. Switching the mode or crossing the zoom threshold keeps the
  tiles loaded, so they reappear instantly.
- `/bmaps terrain debug` shows the map, the continent instance, the data state,
  how many tiles are visible and drawn, scale and threshold, the frame levels
  and the tile under your character.
- **Map preloading** (since 1.14.0, three levels since 1.36.0): BetterMaps
  preloads terrain tiles in the background so the terrain map is complete as
  soon as you open the map. The game only fetches a tile file when it is
  actually drawn, so BetterMaps draws each tile once in a tiny, practically
  invisible spot in the corner of the screen and asks the game whether it has
  arrived. Choice "Map preloading" in the "Terrain" section of the "Map" page:
  - **Surroundings** (default): only the tiles around you on your continent,
    nearest first, at most 300. Only 5 seconds after a loading screen, rebuilt
    only when you enter a new zone (not for every subzone), at most 4 tiles per
    frame and only when the last frame was smooth (under 1/30 s), never in
    combat and not during a flight. While the map is closed BetterMaps keeps at
    most 300 extra tiles; all other textures are emptied 2 seconds after you
    close the map so the game can free the graphics memory.
  - **Everything**: the behaviour up to 1.35 – both continents, up to 2600
    tiles, but throttled as well (at most 8 per frame, same conditions). Needs
    a lot of graphics memory, only for powerful computers.
  - **Off**: nothing is preloaded; tiles load when you open the map, and a
    line at the bottom centre shows "Loading map tiles: x/y – only the first
    time" (never in the dungeon view). One minute after you close the map all
    extra textures are emptied.

  When you open the map and all its tiles are loaded, it is built in one step
  and shown without fading in. At most 48 tiles loading at the same time,
  nothing in gamepad safe mode. The switch "Keep terrain tiles in memory" (on)
  works within these limits. Commands: `/bmaps preload off|near|all|now`
  (alias `vorladen`, German words `aus|umgebung|alles|jetzt`; `on` = near,
  `toggle` switches between off and near); `/bmaps preload debug` shows the
  level, the state, the queue, held and emptied textures, "loaded according to
  the game", tiles in flight and stalls, loaded/total per continent and cache
  hits/misses.
- **Idle** (since 1.36.0): With the world map closed and no waypoint, route
  or flight, BetterMaps runs a single frame handler that returns after a
  counter check in almost every frame and takes a short look twice a second.
  All other drivers sleep and are woken when needed (opening the map, setting
  a waypoint, entering a zone). `/bmaps perf 5` measures every driver,
  separately for "map closed" and "map open", and reports the addon memory,
  the terrain textures held and the preload level – the lines also go to the
  error log (`/bmaps errors show`) so you can pass them on.

### Follow me

Since 1.19.0 a third round button with a crosshair sits right of "My
position": "Follow me". It is for everyone who always wants the map on
themselves without clicking "My position" every time they open it.

- **When the map opens** it centers on you once, just like after a click on
  "My position": it switches to the map you are standing on and centers on
  your position – without a chat message.
- **While the map is open** it keeps up with you: about four times a second
  BetterMaps checks your position and moves the center along as soon as you
  move. The zoom is never changed.
- **Other maps:** if you browse to another zone or continent, the map stays
  there; following only works while the map shows the one you are standing
  on. The next time you open the map it returns to you.
- **Dragging pauses:** if you drag the map with the mouse, following pauses
  until the map is closed. A click on the button or on "My position" resumes
  it right away and centers; a click on "Follow me" while following is running
  switches it off.
- **Mouse wheel:** while following is active, the mouse wheel zooms onto your
  character instead of the cursor, so you stay in the middle. Paused or
  switched off, it zooms onto the cursor as usual.
- **Three states:** off (like the other round buttons), on (green ring like
  the waypoint dot, icon slightly tinted green), paused (green ring, icon half
  transparent). The tooltip names the state.
- In combat, in gamepad safe mode and where your position is unknown (for
  example in instances), following waits quietly. A click on the button in
  gamepad safe mode shows the familiar notice.
- The button is visible like "My position": its switch or `/bmaps locate off`
  hides both, and so does the dungeon view.
- "Remember map view" stays in charge of the zoom; views set by following are
  not remembered as your choice.
- **Off by default**, so the remembered map view surprises no one. The setting
  is saved. Switch "Follow my position on the world map" on the Map page in
  the Map window section (right below the switch for the "My position"
  button), `/bmaps locate follow on|off|toggle` (German
  `/bmaps standort verfolgen an|aus|umschalten`) and the key binding "Follow
  my position on the map (on/off)" (Key Bindings → AddOns → BetterMaps,
  unbound by default). `/bmaps locate debug` also shows whether following is
  on, whether it is paused, how often it has centered and when it last did.

## Unexplored areas

BetterMaps also shows the areas of a zone map that you have not explored yet –
similar to Leatrix Maps, MapUtils or OpenMap, but without touching Blizzard's
map pins. The setting "Unexplored areas" has three levels:

- **Reveal** (default): on the regular world map unexplored areas are drawn
  completely with their map images, without darkening – the map looks as if
  you had been everywhere. On the terrain map BetterMaps draws nothing, the
  terrain shows everything anyway.
- **Reveal and darken:** revealed on the regular world map but drawn darker;
  on the terrain map the unexplored areas appear slightly darker in their
  exact shape.
- **Like Blizzard (blank):** BetterMaps draws nothing; the regular world map
  stays blank where you have not been yet, the terrain map shows everything.
- As soon as you explore an area it is shown normally right away.
- Zone maps only, not continent, world or instance maps; the feature rests in
  the dungeon view and in gamepad safe mode. Labels, cave maps and all map
  icons stay on top.
- If Leatrix Maps, MapUtils or OpenMap already reveal the map, BetterMaps
  draws nothing extra on the Blizzard map; on the terrain map its own setting
  still applies.
- The area shapes come from the client's game data (`MapExploration.lua`,
  generated with `werkzeuge/unerforscht-auslesen.py`).
- Choice "Unexplored areas" (default "Reveal") and slider "Darkening strength"
  (10–80 %, default 35 %, only used by "Reveal and darken") in the "Terrain"
  section of the "Map" page; `/bmaps unexplored show|dim|hide|toggle` (`on` =
  dim, `off` = like Blizzard, `toggle` cycles through the levels),
  `/bmaps unexplored strength <10-80>` (alias `unerforscht`),
  `/bmaps unexplored debug` for level, map, map art, layer, areas, textures
  and display mode.

## Cave maps

Caves, mines and barrows usually show up on the zone map as a plain rock.
The addon draws their interior from the game's own minimap tiles of these
buildings on the zone map, at the right place and with the right rotation.
The setting "Cave maps" on the "Map" page of the main window offers
Off / Inside the cave (default) / Always; `/bmaps caves off|inside|always` does
the same.

- **Inside the cave**: only the cave you are standing in is drawn. The addon
  counts you as inside when the minimap's area name matches the cave (near
  its entrance), or when your position lies within the cave's outline and
  the game says you are indoors.
- **Always**: every cave on the open zone map is drawn (at most 60 caves and
  600 tiles per map; beyond that the ones nearest to you).
- **Zoom to the cave when entering** (default on): when you enter a cave with
  the map open, or open the map inside a cave, the map zooms once so the cave
  fills about 60 % of the view. Not in combat; `/bmaps caves zoom on|off`.
  The game resets this zoom on the next map change; with "Remember map view"
  (see the map zoom section) the view is kept across map changes.
- At the game's deepest zoom level a small yellow name label sits at the top
  edge of the cave.
- **Top view, all floors**: the tiles are a view from above. Caves with
  several floors show all floors on top of each other (lower floors first),
  so overlapping passages cannot be told apart by height.
- **Floors** (All by default / Highlight upper, `/bmaps caves floors all|top`):
  with "Highlight upper", tiles covered by a tile of a higher group are drawn
  faded, the others on top with full opacity. The group number is only an
  approximation of the height.
- **Undercity** is treated as an interior: on its city map the interior is
  always drawn from the minimap tiles (except when Off), without the 60/600
  limit, and the surface terrain tiles stay away. On Tirisfal Glades the usual
  rules apply. Ironforge is no longer a cave map but part of the terrain map
  (see there). You count as being in
  the city when the minimap or zone name matches it; the map does not zoom
  for city interiors.
- **District names in cities** (default on): the interior view of Undercity
  names its districts in the middle of each district, in the
  addon language, with a black outline; the text keeps its size when you zoom.
  Switch "District names in cities" on the "Map" page or
  `/bmaps caves labels on|off`. Names and positions come from the game data.
- Only caves, mines, barrows and other named interiors with minimap tiles on
  the open continents are included; of the capital cities only Undercity and
  Ironforge. Since 1.6.2 the 13 instance entrance caves are included as well
  (e.g. Wailing Caverns, Deadmines, Gnomeregan, Maraudon); their name label also
  shows "Entrance: <instance>". The data comes from the file `MapCaves.lua`; its data state belongs to
  a game patch (shown on the "Map" page and by `/bmaps caves`).
- If a cave appears mirrored or turned the wrong way in the game,
  `/bmaps caves flip` reverses the direction of rotation (saved per account;
  enter it again to undo).
- `/bmaps caves debug` shows the data state, the number of caves in this
  instance, the current cave with rule and distance, the drawn caves and
  tiles, the frame levels, the rotation direction and the last zoom action,
  plus whether the open map is a city map, whether the surface is hidden and
  the floors setting.

## Waypoints

A waypoint sets the **game's map marker** – the same pin the game itself
shows on the world map, on the minimap and as a floating marker in the world
(super-tracked, so with the distance at the screen edge). On request there is
an additional direction arrow like Questie's.

- **Set a waypoint**: Ctrl+left-click anywhere on the world map (the title is
  the zone under the cursor), click a map point (see "Map points") or type
  `/bmaps way 52.3 41.8` (percent coordinates of the map you are on; a comma
  works too). **Middle-click or Ctrl+left-click** set the waypoint anywhere
  on the world map: on open map area at the cursor (title = the area under
  the cursor), on an icon exactly there with the icon's name (quest icon,
  place, flight point, quest finder, map point, quest point, passage; the
  quest name for quests). The chat says "Marker set: <title>" (middle-click)
  or "Waypoint set: <title>" (Ctrl+click). Ctrl+left-click on a passage sets
  the waypoint instead of switching the map. Only a short click counts
  (released within 0.6 seconds, the mouse moved at most 6 pixels); dragging
  and panning set nothing. BetterMaps polls the buttons while the world map
  is open, so it also works when an icon swallows the click; left and right
  click without Ctrl stay unchanged, controls on and next to the map trigger
  nothing, the game's own map pin is left to the game, and the map view
  never changes. BetterMaps's own icons handle middle-click and Ctrl+click
  themselves. There is always one waypoint; a new one replaces the old one.
  It is saved for the account and survives `/reload` and logging out (the
  game's marker is set again).
- **The game's map marker**: always set and tracked where the map allows it.
  If the shown map allows no marker (a continent, for example), BetterMaps
  converts the spot to the zone or parent map; if that fails too, a chat line
  says so and the BetterMaps arrow and minimap dot stay set. If a setting
  prevents the marker ("Also set the game's waypoint" off, Naowh Forever as
  waypoint system, gamepad safe mode), BetterMaps names it on the first
  explicit click of the session.
  If you set or clear the marker through the game's own interface (for
  example Ctrl+click on the map), the addon only takes it over internally
  (arrow, sound, sharing with the group) and never sets it again, so
  Blizzard's pin stays untouched and Shift+click on it (post it in the chat)
  keeps working. For markers BetterMaps has set itself, Shift+click on the
  pin inserts the link into the open chat input line (or opens the chat with
  it); if the game has already inserted it, nothing is added twice. Only
  where the game allows no marker (for example in some
  instances) does the addon draw its own green point on the world map and the
  minimap – otherwise there would be duplicate points.
- **Additional direction arrow** (default off, "Waypoints"
  page): a small window (drag it anywhere, the position is saved)
  points green to the waypoint relative to the direction you are facing,
  with the title and the distance below (in yards; the German text says "m"
  for the same number). On another continent the arrow turns grey and says
  "other continent". With "Show the arrow without a waypoint too" (default
  on) the arrow always stays visible: without a target it is grey, pointing
  north like a compass, with "No waypoint" and "Ctrl+click on the map".
  Where the game does not tell the facing or position a note says so. If the
  addon's arrow graphic does not load, the arrow uses game graphics
  (`Navigation-Tracked-Arrow`, `NPE_ArrowUp`, finally a circle without
  rotation) or a text arrow.
- **Arrival**: within 15 yards the arrow becomes a target circle with
  "Arrived"; with "Clear on arrival" (default on) the waypoint is cleared 5
  seconds later. Right-click the arrow to clear the waypoint at once.
- **Settings** on the "Waypoints" page of the main window:
  additional direction arrow on/off, arrow without a waypoint, arrow size
  (60–160 %), "Waypoint on the world map (green dot)" (on by default; off =
  BetterMaps no longer draws its green dot on the world map, for example when
  it overlaps with the markers of quest helpers or other waypoint addons – the
  arrow, the minimap dot, the route, sharing and the game's map pin stay), own
  dot on the minimap (only when the game cannot set a marker), clear on
  arrival, always show the floating marker, sound when
  setting and clearing, marker in ping style, and a button "Clear
  waypoint".
- **Sound** (switch "Sound when setting and clearing", default on): setting a
  waypoint (click, Ctrl+click, Shift+click on a passage, `/bmaps way`) and
  adopting one from your group plays the game's map pin sound
  (`UI_MAP_WAYPOINT_SUPER_TRACK_ON`, otherwise `UI_MAP_WAYPOINT_CLICK`, last
  `IG_MAINMENU_OPTION_CHECKBOX_ON`), clearing plays
  `UI_MAP_WAYPOINT_REMOVE` (otherwise `IG_MAINMENU_OPTION_CHECKBOX_OFF`) – like
  the ping and marker system of MapUtils. Restoring the waypoint after
  `/reload` stays silent; `/bmaps way debug` names the sound keys in use.
- `/bmaps way` shows the waypoint and the distance, `/bmaps way clear` clears it
  together with the game's marker, `/bmaps way debug` shows the player
  position, minimap zoom and radius, the graphics in use and whether a game
  marker exists, whether the open map allows it and whether it is tracked,
  where the marker comes from (set by BetterMaps / by the game), how the pin
  click is hooked (mixin / per pin / none), the last takeover from the game,
  and for the middle button whether `GetMouseFoci` exists, the last event
  (time, icon or template and result such as "icon without position", "no
  icon under the mouse" or "own BetterMaps icon") and the last marker set by
  middle-click. It also shows the last click (middle-click or Ctrl+left-click,
  map, target, result) with the game waypoint: set on which map, or not set
  with the reason.
- From 3.0.1 the direction arrow is switched off once on the first start
  (also for existing settings); the former switch "Also set the game's
  waypoint" is gone, the marker is always set.

### Short command `/bm`

- `/bm 52.3 41.8` sets a waypoint on the map you are on and turns the
  direction arrow on if it is off (once per session the chat says where to
  turn it off again).
- Formats: `/bm 45 67`, `/bm 45,3 67,8`, `/bm 45,67`, `/bm 45.3, 67.8`,
  `/bm 45/67`, `/bm (45, 67)`, `/bm [45.3, 67.8]`.
- Title: `/bm 45 67 Gold mine entrance` – everything after the numbers.
- Another zone: `/bm Westfall 45 67`, `/bm Dun Morogh 30.5 60` (name in your
  client's language, accents and case do not matter, a unique beginning is
  enough).
- `/bm way clear` clears the waypoint, `/bm ziel` shows it, `/bm way debug`
  works like `/bmaps way debug`.
- On the way the arrow shows the estimated time to arrival next to the
  distance, e.g. "230 yd (0:33)".
- With BetterMessenger installed, everything that does not start with a
  number or a known zone name plus numbers (`/bm`, `/bm chat` …) goes
  unchanged to BetterMessenger. `/way` and
  `/wegpunkt` are added when no other addon (such as TomTom) uses them.

### Floating marker always visible

- The Forever client otherwise hides the floating marker in the world (the
  pin "in the air" with the distance, Blizzard's `SuperTrackedFrame`) once
  the marker is further away. With the switch "Always show the floating
  marker" (Waypoints page, default on) it stays visible from any distance,
  with the distance shown.
- Applies only to your own super-tracked map pin and only while the game
  reports a distance above 0 (`C_Navigation.GetDistance`; without that API
  a set map pin is enough). The addon only raises the opacity to 0.9 – it
  never shows anything by itself.
- How: since 1.5.8 the addon checks the opacity of `SuperTrackedFrame` in its
  own frame update and only raises it – without a hook and without replacing
  any Blizzard function (since 1.5.8 BetterMaps no longer uses
  `hooksecurefunc`, because such hooks taint Blizzard's gamepad controls in
  the Forever client).
- It hooks in once after the settings are loaded (otherwise on the next
  ADDON_LOADED, PLAYER_LOGIN or PLAYER_ENTERING_WORLD). If the switch is off
  at login, nothing is hooked at all; switching it on later catches up,
  switching it off takes effect at once.
- After every loading screen the addon super-tracks your own map pin again
  (with the switch on, only when it is no longer tracked and only for
  markers BetterMaps has set; markers set through the game's interface are
  never touched).
- `/bmaps way debug` shows the switch, whether `SuperTrackedFrame` exists, the
  method (hook / wrapper / none), whether `navFrame` exists, the distance,
  the current opacity and whether it is being forced.

### Marker in ping style

- With the switch "Show the marker in ping style" (Waypoints page, default
  on) the floating marker looks like a ping from the game: ping icon on its
  background and stem, below it the name in class colour and the distance
  (updated every 0.2 seconds from `C_Navigation.GetDistance`, in yards or
  metres). When a marker is set or adopted, a ring with a glow pulses three
  times (growing to 2.2×, fading out), then the marker stays calm.
- Name: your own name for your own marker and for one set through the game,
  the sender's name for one adopted from your group.
- Note: only the look is rebuilt. The game's ping system itself is locked
  for addons; the addon only uses Blizzard's atlas names
  (`Ping_Marker_Icon_NonThreat`, `Ping_GroundMarker_BG_…`,
  `Ping_GroundMarker_Pin_…`, `Ping_GroundMarker_Stroke_…`, `Ping_SpotGlw_…`)
  and its own frames. If the client lacks these graphics, a fallback chain
  applies (other ping variants, then `Waypoint-MapPin-Tracked`, last
  `Interface\COMMON\Indicator-Green`).
- Remove with the middle mouse button: hover the floating marker in the
  world and click the middle mouse button (pressed and released within 0.6
  seconds, without moving the mouse) to remove the marker, like
  `/bmaps way clear`. While the pointer is on the marker, a small line
  "Middle button: remove" fades in below it (not in combat, not with an item
  on the cursor). The marker never catches the mouse: left and right clicks
  still reach the world (camera, targeting). With the world map open only
  the map handles the middle button.
- How: an own frame `BetterMapsPingMarker` as a child of Blizzard's
  `SuperTrackedFrame` (so it follows the world point and its opacity).
  Blizzard's own icon, distance text and border are hidden with
  `SetAlpha(0)` while the overlay is active and set back to 1 when it is
  switched off or the marker is cleared; the game's edge arrow stays. The
  overlay only appears for a super-tracked user waypoint – while you track
  a quest, Blizzard's look stays unchanged.
- `/bmaps way debug` shows the line "Ping style": switch, chosen graphics
  (icon, background, glow), whether the overlay is visible, the name shown
  and the time of the last pulse.

### Sharing with your group

- When you are in a group, setting a waypoint posts the map pin as a link
  to group chat (instance chat in an instance group, otherwise raid or
  party). It is Blizzard's own map pin link – everyone can click it, even
  without the addon, and gets the pin on their map. The waypoint's title
  follows the link.
- Group members with BetterMaps or GuildAtlas adopt the pin automatically through an
  invisible addon message; the chat says "<name> shared a map pin:
  <title>". Your own pin is replaced (with a chat notice). Only messages
  from party, raid or instance group are accepted, never your own.
- It only sends when you set a waypoint yourself (with BetterMaps or through
  the game's own interface) – never after /reload,
  never outside a group, never while chat is locked and at most once every
  5 seconds ("Waypoint was already shared, please wait a moment"). The
  button "Send to group" (Waypoints page) and `/bmaps way share` send the
  current waypoint again.
- Switches "Share the waypoint with your group when set" and "Adopt map
  pins from your group", both on by default.
- The game's ping wheel cannot be used by addons; that is why the addon
  shares Blizzard's shareable map pin.

## Map points

The world map shows three kinds of points (game graphics only, in the style
of the game's map):

- **Ships, zeppelins and the tram**: docks shown as the continent flight
  symbol in the faction's colour (Alliance, Horde, neutral), with the
  destinations in the tooltip ("Ship to", then one golden line per
  destination).
- **Instance entrances**: dungeons and raids with the game's entrance
  symbol, always 32 pixels. Entrances missing from the game data (such as
  Krol'dok Stronghold and The Sunken City in Stranglethorn Vale) are added by
  hand.
- **Spirit healers**: graveyards as a small neon-green dot (own size
  slider, 6–32 pixels, default 11), read from the game at runtime for the open
  map (renewed every 60 seconds and on every map change); if the game returns
  none, the addon uses the learned and shipped graveyards.

### Learning graveyards

The game data of this client (and Blizzard's current game data) no longer
contains a graveyard list, and the game only tells addons the graveyards of a
map while you are dead. So BetterMaps ships the graveyards of the old world
(103 positions on the zone maps) and learns graveyards outside instances itself
– for missing and new zones:

- **As a ghost** the game returns all graveyards of the current (and the open)
  map at once – BetterMaps remembers them.
- **Spawn point:** where you appear as a ghost after releasing.
- **Spirit healers:** when you target a spirit healer, hover over it or talk to
  it, BetterMaps remembers its place.

Learned graveyards are saved permanently (nearby measurements are merged; a
spirit healer counts more than the game list, which counts more than the spawn
point; up to 400 graveyards). With the "Graveyards" switch they also appear
while you are alive – on continent maps with at most 300 points. The tooltip
says "learned in game" or "bundled with the addon". Limit: new Forever zones
without bundled graveyards stay without graveyards until you die there once or
look at a spirit healer.

Click a point to set a waypoint there (the game's map marker). The active
point gets a ring like a tracked quest objective; click it again to clear the
waypoint. Right-click an instance entrance to open its instance map – only if
the game has a map for it (the tooltip then says "Right-click | Instance
map"); otherwise a chat note says so. Zooming in makes the points grow up to
1.2 times. Nothing
else changes the map view. On maps with more than 300 points (whole
continents) only entrances and transports are shown from the addon's list.

- Switches and the point size of transports and spirit healers (12–32, default 20) and the spirit healer
  dot size (6–32, default 11) are on the "Map points" page; `/bmaps poi transports|dungeons|graveyards on|off`
  does the same (`/bmaps poi on|off` switches all three).
- Names follow the addon language: the addon's list carries German and
  English names from the game data. When the client and addon language
  match, the name from the game client wins; otherwise the list name in the
  addon language is shown.
- **Data state per patch**: transports and entrances come from the file
  `MapPoints.lua`, read from the game files of one patch (`/bmaps poi` shows
  the build). Places added by a later patch appear once the file is updated.
- `/bmaps poi debug` shows the data state, the numbers per kind for the open
  map, where the graveyards come from ("the game returns none" if nothing),
  how many points are drawn, the graphic chosen for each kind and the last
  error, plus "Graveyards learned: N total, M on this map" and the last
  graveyard source.

## Map symbols

The "Map symbols" page in the main window (right below "Map",
`/bmaps symbols` or `/bmaps hub symbols`) gathers every symbol BetterMaps draws
on the maps in one place. Each one can be switched on and off individually –
handy when symbols overlap with those of other addons (such as quest helpers
or waypoint addons) or when you want a tidy map. These are the same switches
as on the other pages: whatever you change here also applies there, and the
other way round.

- **On the world map:** flight points, flight points of the other faction,
  instance entrances, ships/zeppelins/tram, spirit healers, quest givers, zone
  passage arrows, waypoint (green dot), route, zone names, level ranges,
  subzones, zone outlines, cave labels and the choice for unexplored areas
  (left unchanged by "All on", "All off" and "Defaults").
- **On the minimap:** waypoint dot and route.
- **In the dungeon view** of the world map: boss markers and the highlight
  of the current room.

At the top of the page three buttons switch everything at once: **"All on"**,
**"All off"** and **"Defaults"** (back to the default settings – among others,
the flight points of the other faction and the zone outlines are off then).
Sizes and fine-tuning of the symbols stay on their own pages.

Not included are the game's map pin (the game draws it itself), the quest
search marker (only appears after a search and disappears with "clear") and
the instance window. The terrain map, the map buttons and the header, boss
list and floor buttons of the dungeon view always stay visible.

Command: `/bmaps symbols` opens the page, `/bmaps symbols on|off|default`
switches all map symbols at once and confirms it in chat (German
`/bmaps symbole an|aus|standard`, also `/bmaps icons`).

## Instance maps

A window of its own shows the maps of dungeons and raids. Open it with a right-click on a dungeon entrance on the world map, `/bmaps dungeon` (current or last shown instance), `/bmaps dungeon <part of name>` or main window → Instances → "Open instance maps". The window can be moved and resized (grip bottom right); Esc closes it.

### In the world map

When you open the world map (M key) in a dungeon or raid, it shows the instance map instead of the zone map of the surroundings. The client has no world map of its own for any instance, so BetterMaps lays the instance map opaquely onto the map canvas (fitted, the aspect ratio is kept).

- **Which map:** for 27 instances it is Blizzard's drawn dungeon map of the current floor. For the others – including the new Forever dungeons and Wailing Caverns, which Forever rebuilt so that the old drawn map no longer fits – BetterMaps draws a floor plan from the interior tiles (WMO) and the terrain of the game data. No third-party databases are used.
- **Map images from the Dungeon Journal** (since 1.11.0): for Hall of Thanes, Ruins of Lordaeron, Dalaran (floor 1 Underbelly, floor 2 city) and Excavation Site: Wetlands the map shows the drawn maps from the addon ForeverDungeonJournal by Exehn instead of the floor plan, fitted to the floor plan (bosses and room stay in place; if the fit is uncertain, only the image without boss and room markers). On eight Blizzard dungeon maps small patches from the same addon cover printed skulls and title banners. Switch "Map images from the Dungeon Journal" on the Instances page (on by default) or `/bmaps dungeon journal on|off`.
- **Second loading path, floor plan fallback** (since 1.9.8): every tile of the dungeon map is loaded by its file name (`Interface\WorldMap\<folder>\<name>1` … `12`) first and only then by its file number. If more than half of the tiles of the floor are still missing, the world map and the instance window show the floor plan with the note "Map image could not be loaded – floor plan"; the map image is tried again the next time you enter (in the window also via the "Blizzard map" button).
- **Floors:** small round buttons with the floor number at the bottom left (where the terrain button sits); the floor shown is gold. The floor follows your room when it is known which floor the room is on (game data, your earlier choice in that room, or bosses learned there that have a floor on the dungeon map). A floor chosen by hand stays until you walk into a room on another floor and is remembered for that room.
- **Bosses:** symbols as in the instance window (portrait, number), but with their own size (slider "Boss icons in the world map - size", 10–40, default 18, or `/bmaps dungeon map size 10-40`; rank number and name scale along; the slider "Boss icons in the instance window - size" only affects the window). The switch "Boss markers in the dungeon view" (Instances page, on by default) hides them completely; the boss list stays. Since 1.9.9 the symbols hang below the instance map itself, so their size on the screen stays the same at every zoom level; `/bmaps dungeon debug` shows parent, size, scale and screen size of the symbols in the line "Markers". The tooltip shows the name, "Boss x of y" and the source of the position. The symbols cannot be clicked; the loot is in the instance window (`/bmaps dungeon`). The instance map does not take the mouse: dragging and zooming the world map work everywhere on it. Nothing is dragged or learned in the world map – that stays in the window. Bosses without a known position are listed at the top right (at most 12 lines).
- **Header** at the top left: instance name and "Room: <name>". The visible part of the map is never changed; in the floor plan the current room is marked subtly in gold (switch "Highlight the current room" on the Instances page, on by default; the header names the room even without the highlight).
- While the instance map is shown, terrain, labels, borders, cave maps, flight points, map points, passage arrows, the waypoint pin and the zone info are hidden. Everything returns when you leave the instance.
- **World map in instances** (since 1.27.0): the Forever client has no maps of its own for dungeons and raids. The "World map" button in the header therefore shows the zone with the instance's entrance (entrance centered, otherwise the continent); from there you browse as usual. The "Instance map" button at the top left brings the instance map back. The choice holds until you leave the instance. Key binding "Switch between instance map and world map in instances" (*Key Bindings → AddOns → BetterMaps*), commands `/bmaps dungeon world|instance|map`.
- Switch "Show the instance map in the world map" on the Instances page (on by default), `/bmaps dungeon map on|off|toggle`; `/bmaps dungeon debug` shows state, view, floor (with its source), room, bosses, frame levels, mouse, visibility and, per floor, the loading path of tile 1 with the number of failed tiles. Not in gamepad mode.

### Opening by itself, room and button bar

- **Open when entering** (off by default since 1.9.6, because the world map shows the dungeon itself; switched off once by the update): entering a dungeon or raid opens the window once per visit – not in combat (then right after it) and not in gamepad mode. After a /reload inside the same instance it does not open again. Leaving the instance closes it. Switches on the Instances page: "Open the instance map when entering" and "Close the instance map when leaving" (opening off by default, closing on).
- **Tidy world map:** while the window is open, BetterMaps hides flight points, map points, passage arrows, cave maps, the waypoint pin and the zone info on the world map; they return when it closes (switch "Hide map symbols while the instance map is open"). The slider "Boss icons in the instance window - size" sets the size of the boss icons (12–64, default 36); quest markers scale along.
- **Room:** inside instances the game tells addons the name of the area you are in – a room of the building or a named part of the terrain. BetterMaps matches it with the rooms from the game data, shows "Room: <name>" in the header and centres the interior view on that room; when you walk into another room it follows. The game gives addons **no player position** in dungeons and raids, so there is no exact dot – only the room. `/bmaps dungeon debug` shows the current room, the position state, the number of rooms of the instance and the raw zone text and minimap text the game provides at that moment.
- **Button bar** above the right column: **Bosses · Loot · Quests** switches between the bosses list, the loot of the selected boss and the quests of the instance.

### Sources

- **Blizzard map:** the game's dungeon map made of 4 × 3 tiles (visible 1002 × 668 pixels). Several levels get buttons with the level number; "Map" stands for a map without a number.
- **Interior:** the minimap tiles of the instance (WMO) and, where present, the terrain, drawn like the cave maps (north up, west left). "Terrain on/off" hides the terrain.
- The mouse wheel zooms (0.5× to 4×); drag the map with the left button.
- The data comes from the game files (`MapInstances.lua`); data build in main window → Instances.
- **Journal map images:** drawn maps and patches from ForeverDungeonJournal (`JournalMaps\`, `MapJournalArt.lua`), see "Acknowledgements and sources".

### Bosses

The list of bosses comes from the game data of the client (`MapBosses.lua`, read from the encounter data of one patch; data build in `/bmaps dungeon debug`). Each boss is a round symbol in WoW style: a small portrait (if the client knows the creature's model; otherwise the boss icon, otherwise a skull on a dark background) inside a golden ring, with its number in the boss order at the bottom right in gold.

- **Bosses list** on the right side of the window: all bosses of the instance in boss order, each with a mini portrait and its name; placed bosses carry a green check mark on the right. The mouse wheel scrolls long lists ("x more").
- **Show on the map:** right-clicking a boss in the list shows its name label and lets the symbol pulse briefly; if it lies outside the visible part, the map is moved so that it sits in the middle (the zoom stays). If the boss is on another floor or in the other view (Blizzard map/interior), the window switches there. For bosses without a known position the status line and the chat say "<name>: position still unknown – it is learned at the first kill". Left-click opens the loot.
- **Selection:** the entry clicked last stays highlighted. The other way round, clicking a boss symbol on the map selects its entry and scrolls the list to it.
- **Placing:** drag a boss from the list onto the map with the left mouse button - a ghost symbol follows the pointer, releasing it over the map sets the position. Released outside the map nothing changes. Only a movement of 4 pixels or more counts as dragging, otherwise it is a click.
- **Moving:** drag a placed symbol to another spot - or drag the boss from the list onto the map again.
- **Name and loot:** a click on a symbol shows or hides its name below it (yellow, with shadow) and shows or hides its loot in the right column; Shift+click does nothing. The tooltip shows the name, "Boss 2 of 5" and who set the position.
- **Removing:** right-click a symbol → "Remove position"; the boss loses its check mark in the list.
- The order of the position sources is described under "Fixed positions, learning and loot"; learned positions can be removed with a right-click like your own.
- Symbols grow with the zoom of the window, at most 1.4 times.
- Instances without boss data show "No boss data in the client." in the list; boss notes via the right-click menu still work.
- **Mouse legend** below the bosses list (and below the loot): left-click a boss = loot, right-click in the list = show on the map, right-click on the map = new entry, mouse wheel = zoom or scroll; while the loot is shown, Shift-click = chat link instead of the list line. Its tooltip has the full sentences (also: dragging places a boss, right-click on your own or a learned symbol removes the position, right-click on an entry deletes it). In a small window the legend shrinks to a single "?" line with the same tooltip.

### Fixed positions, learning and loot

- **Where a boss stands** comes from, in this order: Blizzard's dungeon map pins (if the client provides them), positions learned in play, your own placement, the positions shipped with the addon (rough ones are half transparent, tooltip "~ rough position"). Shipped positions can also lie in the interior view and carry a room name; the bosses list then shows "Room: …".
- **Learning per room:** in dungeons and raids, at a boss kill (recognised by the game's kill and encounter events – matched by the game's encounter ID first, then by name – or when you target the boss corpse; the combat log is not used) BetterMaps notes the room you are in and places the boss in the middle of that room. Such positions are marked "(room-accurate)" and the symbol is slightly transparent; the bosses list shows "Room: …" as a second line. Measurements are only averaged within the same room (up to 20). Where the game does give a position, it is used as before. Within 90 seconds after a kill it also notes the looted items (green and better). Both are shared with the guild while "Share what was learned with the guild" is on. Switch learning off on the Instances page.
- **Seen, room unknown:** if the zone text the game provides at the kill matches no room from the addon data, there is neither a position nor a room. BetterMaps then remembers the boss as "seen" together with that zone text and says once in the chat "<boss>: seen – room unknown (<zone text>)". If you only see a boss by targeting or hovering over it, this happens without a chat line. A sighting does not put a symbol on the map; the loot is learned anyway.
- **Room log:** inside instances BetterMaps notes every zone text the game provides, with the minimap text and whether it could be matched to a room. The shipped file `MapRoomsSeen.lua` can assign a room to such texts; the addon then also recognises the room under that name (it starts empty).
- **View when opening:** if an instance has Blizzard's tiled map and an interior view, the window opens in the interior view when all known boss positions lie there and none on the tiled map; otherwise on the tiled map. You can switch at any time.
- **Bosses list:** left-click shows the loot in place of the list, right-click switches to the boss's floor, moves the map there and lets the symbol pulse. A click on a symbol on the map shows the loot as well (and shows the name); clicking another boss switches directly.
- **Loot (inside the instance window):** the right column shows the loot instead of the bosses list, same width and height, and follows when the window is resized. Head: back arrow ("Back to the bosses list"), portrait in the golden ring, boss name and the source ("loot according to the game", "seen in the guild", "shipped"); below it a button "Show on the map". Items with icon, quality colour and slot, as many lines as fit, the mouse wheel scrolls; hover shows the item tooltip, Shift-click puts the link into the chat. While data is still loading it says "Loading …". The back arrow, Esc (first the loot, then the window) and a second click on the same boss symbol return to the list; changing the instance or closing the window does so as well. Shipped entries are only shown when their name matches the game's item name.
- `/bmaps bossexport` writes the learned positions and loot as Lua text into a copy window; `/bmaps bossdebug` counts the sources and also shows the sightings without a position, the logged rooms (and how many were matched to a room) and the BetterSync state (sending on/off, collector mode, queue, received).

### Own notes and sharing

Right-click the map to open a small menu: type a text and choose "Boss", "Quest" or "Note" (Enter adds a note). Right-click an own entry to delete it. "Send to guild" sends the notes and the boss positions of the shown instance to the guild - only when you press the button. Received entries are added while "Accept notes and boss positions from the guild" (Instances page) is on; the same note at the same spot is not added twice, and a received boss position never overwrites one you already have. A chat line tells how many were taken over from whom.

### Limits

- Boss positions only come from you or your guild - the game data of this client provides none. Inside dungeons and raids they are only as exact as the room.
- If BetterMaps does not know the room (the game's zone text matches no room of the addon data), a kill gives no position, only a sighting with the zone text. The room is only recognised once the text is assigned to a room in the shipped data.
- The portrait needs the creature's model in the client's cache; bosses you have never seen show the skull.
- The player position only appears in the interior view and only when the game allows `UnitPosition` inside instances. `/bmaps dungeon debug` shows whether it does.
- Blizzard's maps partly contain their own, older boss symbols.

## Quests

Quests that belong to a dungeon or raid are shown in the instance window (button bar → **Quests**).

- **Learning:** accepting or turning in such a quest notes the quest, the quest giver and the place – outside the instance the zone and the coordinates, inside the instance and the room. Escort quests are recognised and get an "Escort" badge.
- **Data from the game:** title, level, objectives, rewards and follow-up quests of the instance quests are shipped with the addon (read from the game's quest data). Quests the game marks as dungeon quests carry a "Dungeon" badge, group and raid quests a short marker. Since 1.6.3 there are 149 quests in 20 instances; quests assigned only through their quest text carry a "likely" badge.
- **Shipped places:** collected places of quest givers and turn-ins ship with the addon (`MapQuestsLearned.lua`, empty at the start). The panel uses them as a third source – first your own learned data, then the guild's, then the shipped data; such places carry a "shipped" badge in the details. Quests that are only listed there appear with the title stored there.
- **Panel:** one line per quest with level, title, badges, status (in the quest log, done, open) and the quest giver if known ("at <NPC>, <zone/room>"). A click shows objectives, rewards (with item tooltip), money, experience, previous and follow-up quest and the buttons "Show on the map" (marks the giver) and "Waypoint" (for givers outside the instance).
- **Markers (off by default since 1.9.9):** with the switch "Quest markers in the instance map" quest givers appear as "!" and turn-ins as "?" in their room in the instance window; with "Instance quest givers on the zone map" givers outside the instance appear as points on the world map, titled "<quest> (<instance>)". Both switches are off by default (and are switched off once when updating from 1.9.8 or older) – single quests are shown through the search instead.
- **Search and X (since 1.9.9):** the Quests panel of the instance window has a search field at the top (quest name, NPC, zone or room, case does not matter, from 2 characters). Every line with a known place gets a small button "Show". The same search is on the Instances page of the main window ("Search quest", at most 10 results, a click shows the quest) and in the chat: `/bmaps quests find <text>` shows a single result right away and lists several numbered results – `/bmaps quests show <no.>` picks one.
- **Show:** sets exactly one search target (the quest giver for an open quest, the turn-in for a quest in your log; it stays over /reload) and opens the world map. If the NPC stands on another map than the one shown, the map switches to it once; zoom and position are not changed. Outside instances a red **X** marks the NPC's coordinates; inside the same dungeon or raid the instance map in the world map shows the X in the NPC's room (the floor plan is shown for that, as rooms are only known there; if the exact spot is unknown, the X sits in the middle of the map). The tooltip names quest and NPC and says "Go there".
- **Standing in the X:** outside within about 40 m (or 2% of the map width if the map size is unknown), inside in the NPC's room. The X then pulses yellow and becomes clickable: a click targets the NPC (`/targetexact`) and marks it with a **star**; the chat confirms "<NPC> marked with a star". This uses a secure button of the game (only a real click by you does it). In a raid only the leader and assistants may set marks – otherwise the NPC is only targeted.
- **Combat:** in combat the map does not open (it opens right after combat) and the X cannot be clicked; the button is updated after combat.
- **End:** the X disappears when the quest is accepted (giver) or turned in (turn-in), with the button "Remove X" in the Quests panel or on the Instances page, with `/bmaps quests clear-x`, or when another quest is shown. Leaving the instance removes a target inside it; a target outside stays.
- **Sharing:** while "Share quests with the guild" is on, learned givers and places go to guild members with BetterMaps, and theirs are taken over. Titles are not sent; every client takes them from the game. A place inside an instance goes into the room whose centre matches the sent room centre (also with guild members on older map data); if no room matches, it is ignored. With your consent, places of quest givers and turn-ins also go to the addon author (see "Data for the author").
- **Switches** on the Instances page: "Learn quests in instances", "Share quests with the guild" (both on by default), "Instance quest givers on the zone map", "Quest markers in the instance map" (both off by default).
- `/bmaps quests` counts the learned quests, `/bmaps quests debug` shows details (also the search target, distance, state of the secure button), `/bmaps quests clear` deletes them (repeat the command to confirm).

## Zone passages

Like Questie, green arrows on a zone map show where the way leads into the
neighbouring zone – for example where the road from the Barrens climbs into
Stonetalon Mountains. The arrow points across the border into the
neighbouring zone; on the map of the neighbouring zone the same passage
points back. Arrows appear on zone maps and micro maps only, not on
continent or world maps, and never change the map view on their own.

- The arrows have a thin black outline, so they stay visible on light and
  dark map areas.
- Tooltip: "To <zone>", then "Zone passage" (", road" if the passage is on a
  road). Arrows on roads are fully opaque, the others slightly transparent.
- Left-click switches the world map to the zone the arrow leads to (the
  zone from the tooltip). If the destination map is unknown, the chat says
  "Target map unknown" and nothing happens. The addon then does not jump
  back to the map of your position right away. Shift+left-click sets a
  waypoint at the passage (with the game's map marker). Right-click hides
  that arrow; `/bmaps passages reset` or the button "Restore
  hidden arrows" shows all of them again.
- With a waypoint set, the arrows leading into the waypoint's zone are drawn
  1.4 times larger and fully opaque – the way there.
- Switch (default on) and arrow size (16–40, default 24, grows up to 1.2
  times when zooming in) are on the "Passages" page;
  `/bmaps passages on|off` does the same.
- **Calculated from terrain data**: the passages in `MapPassages.lua` are
  calculated from the game's terrain data of one patch (`/bmaps passages`
  shows the build). The calculation can have single gaps or false hits –
  steep ramps, tunnels or narrow paths may be missing. Right-click hides a
  wrong arrow.
- The addon works out which zone lies on which side of a passage through
  the continent map: points 60 yards before and behind the passage (if
  needed 150 and 300) are converted to continent map coordinates and the
  game names the zone at that spot. If that fails, the earlier method via the
  best map for the world position follows; if that fails too, the arrow is
  still drawn and its direction is matched by the zone name.
- `/bmaps passages debug` shows the data state, the open map with its type,
  the continent map, how many passages lie on this instance, how many are
  drawn and hidden, each passage in view with destination, mapA/mapB,
  method (b continent map, c best map, d name match), the sides of the
  earlier method (rawA/rawB), angle, key and whether it was drawn (otherwise
  with the reason), the number of passages rejected because "no side
  matches", the passage nearest to you and the arrow graphic (file, atlas or
  colour). The output is also written to the error log. Please include it
  when you report a wrong or missing arrow.

## Error log

When the game blocks an action of the addon, or a Lua error happens, the
addon writes it into its saved variables so it can be sent to the author and
fixed.

- **What is recorded:** blocked and forbidden actions (`ADDON_ACTION_BLOCKED`,
  `ADDON_ACTION_FORBIDDEN`) of all addons – for our own with the call stack –
  and Lua errors. Each entry has time, kind (Lua, blocked, forbidden, module),
  addon (`BetterMaps` when the message or the stack names it, otherwise
  `other` or the blocked addon's name), message (at most 500 characters),
  call stack (at most 1500), addon version, client build, map ID and zone.
  The same message of the same kind within 60 seconds only raises a counter.
  At most 200 entries are kept (the oldest drop out); entries of other addons
  at most 50. "dropped" counts what was discarded.
- **Diagnosis:** the debug commands (`/bmaps passages debug`, `/bmaps caves debug`,
  `/bmaps switch debug`, `/bmaps poi debug`, `/bmaps way debug`, `/bmaps terrain debug`,
  `/bmaps dungeon debug`, `/bmaps hub debug`, `/bmaps mapdebug`, `/bmaps zoom`,
  `/bmaps debug`) also write their chat output to the error log as an entry of
  kind "diagnosis" (without colour codes, at most 1500 characters). At most
  15 such entries are kept, the oldest drop out first; they do not count
  against the 50 entries of other addons.
- **Error handler:** on load the addon chains itself in front of the game's
  error handler once. The previous handler – the game's error window or
  BugGrabber/BugSack – still gets every error unchanged; the addon only takes
  a copy. If another addon replaces the handler later, the addon does not
  interfere again.
- **Chat:** if one of our own actions is blocked, the chat says so once per
  session: "BetterMaps: an action was blocked by the game – /bmaps errors".
- **Window:** `/bmaps errors show` or "Show errors" on the "Start" or "Settings" page.
  The list shows the latest 30 entries (mouse wheel scrolls). Click an entry
  to see the full text below; it is selected right away, Ctrl+C copies it.
  "Copy all" puts all entries (at most 60 KB) into the text field, "Clear"
  empties the error log.
- **Switch:** "Record errors" on the "Settings" page (default on). Off:
  nothing is recorded; the error handler stays chained but only passes errors
  on.
- **The file:** the game writes
  `WTF\Account\<account>\SavedVariables\BetterMaps.lua` only on
  `/reload` or logout – so after an error type `/reload` before sending the
  file. For the cause of a blocked action also turn on `/console taintLog 1`
  (writes `Logs\taint.log`; `/console taintLog 0` turns it off again).
- **Reading it:** `werkzeuge\fehler-lesen.py` (in the development folder)
  prints the error log of the newest file in a readable way;
  `--addon BetterMaps` reads `BetterMaps.lua`.

## Commands

```
/bmaps                          open/close the main window
/bmaps hub <page>               main window on a page; /bmaps hub debug checks the labels
/bmaps search [text]            search for a setting in the main window (German: suche)
/bmaps options                  settings in the game menu
/bmaps lang auto|<code>         language of the addon (en, de, fr, es, ru, pt, it, ko, zhCN, zhTW)
/bmaps minimap [reset|debug]    minimap button on/off, back to its place, or its state
/bmaps symbols [on|off|default]  Map symbols page; all map symbols on, off or back to defaults
/bmaps flight                   flight points on the world map on/off
/bmaps flights                  list the flight points of the open map
/bmaps flightreset              forget the discovered flight points of this character
/bmaps flighttime on|off|lock|reset|preview|list|clear  flight timer bar; debug
/bmaps mapdebug                 diagnostics of the icons on the open world map
/bmaps perf [seconds]           measures the map's computing time per frame (1–30 s, default 5)
/bmaps zoom off|2|3|4           deeper world map zoom
/bmaps zoom keep on|off|clear   remember the map view per map; clear forgets all
/bmaps zoom zone on|off         jump to me after a zone change (map on your position)
/bmaps zoom debug               diagnostics of the remembered map view
/bmaps switch on|off|debug      map follows you
/bmaps maptile <fileDataID>     show a texture for 10 seconds
/bmaps terrain off|zoom|always|only|toggle  terrain map (toggle = next view); /bmaps terrain debug
/bmaps preload off|near|all|now  preload terrain tiles in the background; debug
/bmaps unexplored show|dim|hide|toggle|strength <10-80>  reveal, darken or blank unexplored areas; debug
/bmaps labels zones|subs|levels|outlines on|off  labels; /bmaps labels debug
/bmaps labels size zones|subs <50-200>  label size in percent
/bmaps labels zoom <0-80>         shrink names when zooming in (percent)
/bmaps scale <50-200>|reset|on|off  map window size; /bmaps scale debug
/bmaps blackout on|off|toggle   transparent bars next to the maximized map; debug
/bmaps locate                   center the map on your position; on|off|toggle (button), debug
/bmaps locate follow on|off|toggle  the map keeps up with your position ("Follow me" button)
/bmaps caves off|inside|always  cave maps; zoom on|off, flip, floors all|top, debug
/bmaps way <x> <y>              waypoint; /bmaps way clear|share|debug
/bmaps poi [kind] on|off        map points; /bmaps poi debug
/bmaps dungeon [name]           instance maps; /bmaps dungeon debug (room, zone text, position state)
/bmaps dungeon map on|off|toggle  instance map in the world map
/bmaps dungeon world|instance|map  inside an instance: world map, instance map, toggle
/bmaps dungeon journal on|off      map images from the Dungeon Journal
/bmaps dungeon map size 10-40    size of the boss icons in the world map
/bmaps bossexport               learned boss positions and loot as Lua text
/bmaps bossdebug                boss positions, loot, sightings, rooms, BetterSync state
/bmaps quests [debug|clear]     learned instance quests: count, details, delete
/bmaps quests find <text>       search a quest/NPC; show <no.> picks a result; clear-x removes the X
/bmaps passages on|off|reset    zone passages; /bmaps passages debug
/bmaps errors [show|clear|test] error log
/bmaps version                  own version and the highest version seen
/bmaps debug                    version, language, modules, GuildAtlas status
/bmaps help                     list the commands
/bettersync on|off|status       data for the author: on, off, state
```

German words work as well: `folgen`, `gelaende`, `hoehlen`, `wegpunkt`,
`kartenpunkte`, `instanz`, `uebergaenge`, `fehler`, `symbole`. `/bm` belongs to
BetterMessenger and is not used by BetterMaps.

## Together with GuildAtlas

- **Takeover:** on the first start, BetterMaps copies the map settings of
  GuildAtlas once (zoom, terrain, caves, waypoint options, map points,
  passages, language, version notices, error log switch) together with the
  current waypoint, the arrow position, the instance notes, the boss
  positions and the instance window. This only happens while BetterMaps still
  has its default settings; GuildAtlas keeps its own data. Each character
  also takes over its discovered flight points once. A chat line names what
  was taken over.
- **Notice:** GuildAtlas up to 4.10.x still shows the map features itself.
  If such a version is loaded, BetterMaps says once per account that
  GuildAtlas should be updated to 4.11.0. From 4.11.0 on, GuildAtlas no longer
  has the map features and there is no notice.
- **Playing together:** sharing waypoints (`GQHWAY`) and instance notes and
  boss positions (`GQHNOTE`) uses the same addon messages as GuildAtlas, so
  BetterMaps users and guild members with GuildAtlas 4.10.x exchange them
  with each other.

## Version notice

BetterMaps exchanges its version number with other BetterMaps users in your
guild and group (addon message `BMAPVER`). If someone has a newer version,
one chat line per session says: "BetterMaps by Atommoehre: new version X
(you have Y). Update via CurseForge." The notice and the version line at
login can both be switched off on the "Settings" page.

## Saved data

`BetterMapsDB` (account: settings, waypoint, instance notes, boss positions,
error log) and `BetterMapsCharDB` (character: discovered flight points).
Also learned boss positions and loot (`bossLearned`, `lootLearned`,
`itemNames`), sightings without a position (`bossSeen`), the room log
(`roomsSeen`), learned graveyards (`graveyardsLearned`), learned flight times
(`flightTimes`, `flightTimeNodes`) and cached Blizzard
boss data. BetterMaps only sends something to
other players when you share a waypoint, send instance notes to the guild,
share learned data with the guild (can be switched off), or for the version
comparison.

## Data for the author

GuildAtlas, BetterMaps and BetterMessenger share a small library,
BetterSync (in GuildAtlas it is called AtlasSync by Atommoehre). It collects boss positions learned by BetterMaps (with room name and the "room-accurate" marker), sightings of bosses without a position (with the zone text), the names of the instance rooms you pass (zone and minimap text), places of quest givers and turn-ins of instance quests (quest ID, NPC ID and name, outside the zone and coordinates, inside the instance and room), boss loot (item number, count, name), learned graveyards (continent, world coordinates, number of measurements, source, map) and short error summaries and sends them to the addon author.

On the first start after installing, a small window in the middle of the
screen asks once (for all three addons together) whether this may happen:
"Switch on" or "Switch off". Until you decide, nothing is sent; the data only
waits locally. The window does not appear in combat (it follows after the
fight). Since BetterMaps 1.7.0 (BetterSync revision 4) the text also names
instance rooms and quest giver places; that is why the window appears once
more, even if you had already agreed.

- Sent only to the addon author, by addon whisper, while he is online in your
  guild. Messages from players outside your guild are ignored. Because addon
  messages only reach guild members, the author only receives from players in
  his guild, and only while he is online; until then the data waits locally.
- Nothing else is collected – no chats, no personal data. Error counters are
  data about the addon itself. Only the author sees the sender's name.
- Switch it off or on at any time: `/bettersync off` / `/bettersync on`, the
  switch "Send data to the addon author" in the settings, or
  `/bettersync window` to show the decision window again. The switch applies
  to all three addons at once.
- `/bettersync status` shows queue, collector and statistics,
  `/bettersync versions` your versions and the highest versions seen in the
  guild.
- Version notice: every client sends the list of its versions of these addons to
  the guild (after login and every 30 minutes). If someone has a newer
  version, you only get one chat line – at most once per addon, version and
  session, and again once after the next login. There is no window in the
  middle of the screen for it (any more).

At the addon author (collector mode) received positions are averaged and loot is counted like
the guild sharing, so `/bmaps bossexport` contains everything collected. The author's
store holds up to 20,000 entries. Collected positions, room texts, quest places and graveyards can
flow into later versions as shipped data.

## Acknowledgements and sources

- **ForeverDungeonJournal by Exehn:** the map images of the instance maps (drawn maps for Hall of Thanes, Ruins of Lordaeron, Dalaran and Excavation Site: Wetlands as well as the patches on Blizzard's dungeon maps) come from ForeverDungeonJournal 1.6.2 by Exehn. Only these images are used – no bosses, positions, entrances, floor transitions, quests, loot or texts. BetterMaps worked out where the drawn maps lie in the world itself, from the floor plan in the game data.
- All other map and instance data comes from the game files.

## Libraries

LibStub, CallbackHandler-1.0, LibDataBroker-1.1 and LibDBIcon-1.0 are
included for the minimap button.

BetterSync-1.0 (own library, shared by GuildAtlas, BetterMaps and
BetterMessenger; the newest version wins; shown in GuildAtlas as AtlasSync by Atommoehre) carries the data for the author.

## Languages

BetterMaps speaks ten languages:

| Language | Short code | Client code |
|---|---|---|
| English | `en` | enUS, enGB |
| German | `de` | deDE |
| French | `fr` | frFR |
| Spanish | `es` | esES, esMX |
| Russian | `ru` | ruRU |
| Portuguese (Brazil) | `pt` | ptBR |
| Italian | `it` | itIT |
| Korean | `ko` | koKR |
| Chinese (simplified) | `zhCN` | zhCN |
| Chinese (traditional) | `zhTW` | zhTW |

**Choosing the language.** The setting "Automatic (client)" (`auto`, the
default) follows the language of the game client. A fixed language can be
chosen in three places:

- game menu → Options → AddOns → BetterMaps: dropdown with the language
  names in their own language;
- main window, page "Settings": language buttons;
- `/bmaps lang <code>` with a short code (`fr`) or a client code (`frFR`);
  `/bmaps lang auto` goes back to automatic. An unknown code prints the list
  of valid codes.

After switching, BetterMaps reminds you that the change takes full effect
after `/reload`.

**Fallback.** If a text is missing in the chosen language, the English text
appears; if that is missing too, the internal key name is shown. All ten
languages cover the same texts: main window, buttons, tooltips, settings,
help, error and debug output, quest panel and the BetterSync consent window
and messages (BetterSync-1.0 revision 5 takes its texts from the addon).

**Names from the game data.** Names of transports, entrances, instances,
caves, zone passages, places and bosses come from the game data, and the
addon's tables carry them only in German and English. When the client and
addon language match, the game client's name wins (including hotfixes). In
the other languages BetterMaps uses the name the game itself provides
(that is, the client language), otherwise the English name.

### Limits

- Names from the game data (instances, bosses, places, zone passages, caves)
  exist in the addon only in German and English; see above.
- Spirit healers are recognised by their NPC name only in German and
  English; recognition by NPC ID works in every language.
- Arrow glyphs and very long translations in narrow columns of the main
  window still need checking in game.
- The translations have not yet been reviewed by native speakers. If you
  find a wrong or clumsy text, please leave a comment on CurseForge.

### Translating

- `Locales.lua` holds the mechanics: `ns.registerLocale(code)`, the text
  table `ns.L` with the English fallback, `ns.applyLanguage`,
  `ns.languageCode`, `ns.hasText` and `ns.dataName` (names from the data
  tables).
- The folder `Locales/` has one file per language: `enUS.lua` (the base with
  929 texts), `deDE.lua`, `frFR.lua`, `esES.lua`, `ruRU.lua`, `ptBR.lua`,
  `itIT.lua`, `koKR.lua`, `zhCN.lua`, `zhTW.lua`. Each file starts with
  `local L = ns.registerLocale("<code>")`, followed by lines
  `L.KEY = "…"`.
- To improve a translation, change the text after `=` in the file of your
  language. Keep placeholders such as `%s` and `%d` in the same order and keep
  colour codes (`|cff…|r`) intact. New texts go into `enUS.lua` first and then
  into the translations – never as plain text in the code.
- Corrections are welcome as a comment on CurseForge.
