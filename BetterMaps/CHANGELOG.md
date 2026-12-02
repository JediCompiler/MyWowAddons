# Changelog

## 1.36.3

- **Fixed: Blackfathom Deeps floor plan was scattered.** The interior view of Blackfathom Deeps (instance window and instance map, "Interior" button) showed pieces of the dungeon in the wrong places since a recent Forever client update. Forever rebuilt parts of the dungeon (the Pool of Ask'ar is now one large area) and redrew the interior tiles. BetterMaps now reads the instance data from the current client (build 1.60.1.70938): the Pool of Ask'ar, the Drowned Sacellum, the Moonshrine Ruins and Aku'mai's Lair fit together again. The drawn dungeon map with its three floors and the boss markers are unchanged.
- **Stratholme unchanged:** the game files for Stratholme were renumbered in the same update, but the interior tiles were not redrawn. BetterMaps keeps the arrangement that matches the tiles, so the Stratholme floor plan looks exactly as before.
- **Room names from the current client:** a few rooms are now named like the game names them. In German, for example Blackrock Depths "Das Domizil", the Karazhan Crypts "Der Sumpf der Verzweiflung" and "Der Foliant der Reuelosen", and the Burning of Andorhal "Das Große Vestibül". In Dalaran the room list follows the game: new are the Dalaran Visitor Center, the Runeweaver Lounge and The Wonder Works, the Dalaran Exchange and Wands and Wonder are gone, and The Linguist's Lounge now only covers its own small room. If you had chosen a floor for one of the renamed rooms, choose it again once.
- **Quest sharing with older versions:** a quest giver shared by a guild member is placed in the room whose position matches the sent room centre. A guild member with an older BetterMaps version, whose room list is in a different order, therefore no longer puts the quest giver in the wrong room. If no room matches, the entry is ignored.
- **Policy check:** a pure map data update. No protected functions, no automation of gameplay decisions, no hooks on Blizzard frames.

## 1.36.2

- **Fixed: Wailing Caverns now show the Forever floor plan instead of the old map.** A user report: the Wailing Caverns map was the retail map, not the Forever one. Forever rebuilt the dungeon (new interior with the round arena and the Winding Chasm), and the old drawn dungeon map from the game files no longer matched it.
- **Now:** the instance window and the instance map in the world map show the floor plan from the Forever client's own interior tiles as the only map, with the room names Screaming Gully, Pit of Fangs, Crag of the Everliving, Dreamer's Rock and Winding Chasm. The view buttons are gone for this instance, like for the other floor-plan-only instances. The patch from the Dungeon Journal that belonged to the old map is no longer shipped.
- **Boss markers:** shipped positions that referred to the old map (Verdan the Everliving, Mutanus the Devourer) are removed, so no marker appears at a wrong spot. These bosses stay in the list without a marker until their position is learned at the first kill. Lady Anacondra keeps her position measured in the floor plan. Boss positions you learned or placed yourself on the old map are no longer shown; the next kill learns a new position right away.
- **Policy check:** a pure map data fix. No protected functions, no automation of gameplay decisions, no hooks on Blizzard frames.

## 1.36.1

- **Fixed: stutter with an active, far-away waypoint, especially in cities like Undercity.** A user report: heavy lag in Undercity while a waypoint was set in Duskwood.
- **Cause:** the route (red dots) was fully recalculated right away every time you stood more than 15 yards off the path. Walking around a city instead of following the route therefore triggered new calculations almost nonstop. A calculation across half the continent takes about 2 seconds of computing time spread over many frames, and single frames took considerably longer than the intended 3 milliseconds.
- **Now:** when you leave the path, the new calculation comes with a growing pause: at the earliest 5 seconds after the last calculation, then 10, 20, 40 and at most once per minute. Until then the dots show the way from you to the rest of the previous route as usual. The pause starts again at 5 seconds as soon as you have been on the path for 15 seconds in a row, set a new target or recalculate yourself with `/bmaps route replan`. A new target and `/bmaps route replan` still calculate immediately.
- **Quieter in the background:** automatic recalculations use at most 1 millisecond per frame (new targets still 3). The calculation now keeps this limit much more precisely, including the first decoding of an area's walk data. Each calculation leaves only a fraction of the previous memory garbage (about 0.4 instead of 11 MB in the test bench), because work tables are reused and more map tiles are cached. The work tables are released as soon as no route is active. The calculated route itself is unchanged.
- **Diagnostics:** `/bmaps route debug` now also shows the automatic recalculation step, the current pause and when the next one can come at the earliest.
- **Policy check:** a pure performance improvement. No protected functions, no automation of gameplay decisions, no new hooks or scripts on Blizzard frames, no change to the map view or zoom.

## 1.36.0

- **Fixed: stutter and high graphics load caused by BetterMaps.** Several users reported CPU and GPU lag, mostly after logging in, after loading screens and zone changes, but also while simply playing with the map closed.
- **Cause 1 – terrain map preloading:** the "instant map" loaded up to 2600 terrain tiles (both continents) 2 seconds after every login, loading screen and zone change, with up to 40 files per frame, and kept them in graphics memory as textures for good. That caused stutter while loading and, on weaker or integrated graphics cards, permanently used a lot of graphics memory.
- **Cause 2 – work with the map closed:** even without an open world map, several BetterMaps handlers ran every frame (map watcher, waypoints, preloading, route) with mouse and game queries although there was nothing to do.
- **New: choice "Map preloading" with three levels** instead of the switch "Preload terrain map" (main window, "Map" page, "Terrain" section, also in the Blizzard settings):
  - **Surroundings** (new default): only the tiles around you on your continent, nearest first, at most 300. Only 5 seconds after a loading screen, rebuilt only when you really enter a new zone (not for every subzone), at most 4 tiles per frame and only when the last frame was smooth, never in combat and not during a flight. While the map is closed BetterMaps keeps at most 300 extra tiles and empties the other textures so the game can free the graphics memory.
  - **Everything:** the previous behaviour (both continents, up to 2600 tiles) – needs a lot of graphics memory, only for powerful computers. Throttled as well: at most 8 tiles per frame, same conditions.
  - **Off:** nothing is preloaded, tiles load when you open the map (with the familiar progress line). One minute after you close the map, extra textures are emptied.
- **Migration:** all existing settings are switched to "Surroundings" once – even if preloading was on before. A chat line explains this at the first login after the update. **To get the old behaviour back:** `/bmaps preload all` (German `/bmaps vorladen alles`) or pick "Map preloading: Everything" in the main window.
- **Commands:** `/bmaps preload off|near|all|now|debug` (alias `vorladen`, German `aus|umgebung|alles|jetzt`). The old words still work: `on` = Surroundings, `off` = Off, `toggle` switches between Off and Surroundings. `debug` now also shows the level, the budget and held and emptied textures.
- **Idle:** with the world map closed and no waypoint, route or flight, BetterMaps runs a single frame handler that returns after a counter check in almost every frame and takes a short look twice a second. The waypoint, preload and route drivers sleep and are woken when needed (opening the map, setting a waypoint, entering a zone, end of combat). Opening the map is still noticed in the same frame. Polling for middle-click and Ctrl+left-click only runs while the map is open. The waypoint arrow, minimap dot, route dots, flight timer bar and broker text work as before.
- **Open map:** flight points, map points, zone passages and the waypoint on the map are only re-arranged when the view, zoom or window size changed, instead of every frame. The map switch watcher checks gamepad safe mode only after its one-second interval.
- **Measuring:** `/bmaps perf 5` now measures every BetterMaps driver, separately for "map closed" and "map open" (ms per frame and calls per part), and reports the addon memory, the terrain textures held and the preload level. The lines also go to the error log (`/bmaps errors show`) so you can pass them on.
- **Policy check:** a pure performance improvement. No protected functions, no automation of gameplay decisions, no hooks on Blizzard frames (detecting the opened map uses an own invisible frame inside the world map with its own handler), no change to the map view or zoom.

## 1.35.1

- **New: entrance of "The Sunken City" on the map.** A user report: the dungeon entrance was missing. It now sits in Stranglethorn Vale at 45.3 / 67.8 with the game's entrance symbol, including tooltip and waypoint via click, middle-click or Ctrl+left-click. The instance is not yet part of the client's game data, so the entrance is added by hand; no level range is stored yet, and there is neither an instance map nor an entry in the instance list.

## 1.35.0

- **Fixed: waypoints can be set anywhere on the world map again.** A user report: "the waypoints no longer work, only on dungeon markers and spirit healers, but they should work everywhere." Middle-click and Ctrl+left-click now set a waypoint everywhere, including the game's map marker and super-tracking in the world: on open map area at the cursor (title = the area under the cursor), on all BetterMaps icons (flight points, ships/zeppelins/tram, instance entrances, spirit healers, zone passages, quest points, quest finder) and on Blizzard icons (title = the icon's name).
- **Cause:** the middle button only did something on an icon; on open map area nothing happened. Ctrl+left-click (and middle-click on flight points) only arrived when the click reached the game's map canvas. When the map opens in a state in which Blizzard's own map icons may not pass clicks through (visible in the error log as a blocked `SetPassThroughButtons`/`SetPropagateMouseClicks` while opening the map), those icons swallow the click. Only BetterMaps' map points (instance entrances, spirit healers) took their clicks themselves – which is why only they worked.
- **Now:** while the world map is open, BetterMaps polls the middle button and Ctrl+left-click regardless of which frame receives the click, and picks the target from what lies under the cursor. As before only a short click counts (within 0.6 seconds, at most 6 pixels of movement); dragging and panning set nothing. Controls on and next to the map, icons of other addons, the game's own map pin and the instance view trigger nothing. The map view never changes.
- **Ctrl+left-click on own icons:** map points set the waypoint (even if the point already is the target), zone passages set it instead of switching the map, quest points set it instead of opening the quest details. Middle-click on quest points now sets the marker as well.
- **Maps without waypoint permission:** if the shown map allows no game marker (a continent, for example), BetterMaps converts the spot to the zone below, the best map for that world position or the parent maps. If that fails everywhere, a clear chat line says so, and the BetterMaps arrow and minimap dot stay set.
- **No more silent failure:** if a setting prevents the game's marker ("Also set the game's waypoint" off, Naowh Forever chosen as waypoint system, gamepad safe mode), BetterMaps names it – and where to change it – on the first explicit set of the session. The settings themselves work as before; a waypoint placed by Naowh Forever is still only replaced by an explicit click.
- `/bmaps way debug` also shows the last click: time, kind (middle-click or Ctrl+left-click), map, target, result and the game waypoint (set on map … or not set with the reason).
- **Policy check:** the waypoint is set via `C_Map.SetUserWaypoint` as before, only after an explicit click. No protected functions, no automation of gameplay decisions, no new hooks on Blizzard frames (the polling only reads mouse buttons and the frame under the cursor), no pre-filling of the chat box, no change to the map view or zoom.

## 1.34.0

- **The seamless world map from 1.31.0 to 1.33.0 has been removed completely.** A user decision: in the game it did not convince – zones still had to be selected, zooming stuttered and cave maps did not appear. Map, zoom, terrain, cave maps and remembering the map view behave exactly as in 1.30.0 again; the command `/bmaps seamless` and the switch in the main window are gone. A saved "seamless" setting no longer has any effect and is cleaned up on load.
- **New: setting search with suggestions.** A user request: "a search where you can look for settings, with suggestions of the settings". The main window has a search field "Search setting…" at the top right of its title bar, on every page.
- **Suggestions from the first letter:** up to eight rows with the name of the setting, the page and section it lives in ("Map · Terrain") and the beginning of its tooltip. The pages themselves are suggestions too ("Open page"). No match: "No setting found".
- **What it finds:** names, tooltips, page and section titles and the choices of selection fields, ignoring upper and lower case and umlauts; with several words all of them have to match. Names that start with the search come first, then names that contain it, then page and section matches, then tooltip matches.
- **Keyboard and mouse:** arrow up/down moves the selection, Enter picks, Esc empties the field; hover highlights, a click picks. The × empties the field.
- **Picking a setting** opens its page, scrolls to it and outlines it in gold for a moment (1.5 seconds).
- **Command:** `/bmaps search <text>` (German `/bmaps suche <Text>`) opens the window with the text in the field and shows the suggestions; listed in `/bmaps help`.
- **Policy check:** display only. The search reads BetterMaps' own settings list and opens its own window; no protected functions, no automation of gameplay decisions, no changes to Blizzard frames, no hooks, no chat messages.

## 1.30.0

- **New: unexplored areas with three levels – fully revealed by default.** A user request: in OpenMap the world map looks complete, without dark patches, and BetterMaps should look the same. The switch "Darken unexplored areas" is replaced by the choice "Unexplored areas" with three levels:
  - **Reveal** (new default): on the regular world map, areas you have not explored yet are drawn completely with their map images, without darkening – the map looks as if you had been everywhere. On the terrain map BetterMaps draws nothing, the terrain shows everything anyway.
  - **Reveal and darken:** exactly the previous behaviour – revealed but darker, so you can see where you have not been yet; slightly darker on the terrain map. The slider "Darkening strength" only applies to this level.
  - **Like Blizzard (blank):** BetterMaps draws nothing; the regular world map stays blank until you have been there. The terrain map still shows everything.
- **Your setting is carried over:** if you had switched darkening off, you get "Like Blizzard (blank)". Everyone else gets the new default "Reveal" – **if you want to keep the darkening, choose "Reveal and darken" again** (main window, page "Map", section "Terrain", or `/bmaps unexplored dim`). The saved strength is kept.
- **Commands:** `/bmaps unexplored show|dim|hide` (German `/bmaps unerforscht anzeigen|abdunkeln|ausblenden`) picks the level directly, `toggle` cycles Reveal → Reveal and darken → Like Blizzard. The old words still work: `on` = dim, `off` = like Blizzard. `/bmaps unexplored` on its own prints the level, `strength <10-80>` and `debug` as before; `debug` now names the level and the map type.
- **OpenMap recognised:** as with Leatrix Maps and MapUtils, BetterMaps draws nothing extra on the Blizzard map while OpenMap is loaded.
- On the "Map symbols" page the choice stays under "On the world map"; "All on", "All off" and "Defaults" leave it unchanged.
- **Policy check:** display only, no protected functions, no changes to Blizzard frames, the map view is never changed.

## 1.29.1

- **Removed: unexplored areas without terrain.** The feature introduced in 1.29.0 is gone again. On the terrain map, unexplored areas showed the regular map, and in play the result looked poor: the map images did not blend with the terrain. Unexplored areas now look exactly as they did before 1.29.0: the terrain stays, and "Darken unexplored areas" darkens them as usual. The switch "Hide terrain in unexplored areas" and the command `/bmaps unexplored hide` have been removed; a value saved for it has no effect.

## 1.29.0

- **New: unexplored areas without terrain.** A user request: areas you have not uncovered yet should not show up as terrain either. On zone maps with the terrain map visible, every area you have not explored yet now shows the regular map, exactly as it looks on Blizzard's own map before you have been there. Explored areas keep the terrain, and the transition follows the soft edges of the game's own exploration areas.
- **On by default, can be switched off:** main window, page "Map", switch "Hide terrain in unexplored areas" (directly below the darkening strength), or `/bmaps unexplored hide on|off|toggle` (German: `/bmaps unerforscht verbergen an|aus|umschalten`).
- **Works together with darkening:** "Darken unexplored areas" stays a separate switch. With both on, unexplored areas show the regular map, slightly darkened; with only the new switch on they show the regular map without darkening; with only darkening on everything stays as before.
- Only on the terrain map: the regular world map does not change. Like the darkening, the feature only works on zone maps and pauses in the instance map and in gamepad safe mode. When the terrain appears or disappears (button, zoom levels), the display follows right away. Addons that reveal the regular map (Leatrix Maps, MapUtils) do not affect it.
- If the game provides no map images for a zone, unexplored areas are covered in solid dark instead.
- `/bmaps unexplored debug` additionally shows whether the feature is on, how many base map tiles were found and whether the dark fallback is in use.
- **Policy check:** display only. No protected functions, no automation of gameplay decisions, no changes to Blizzard frames or functions, the map view (zoom and position) is never changed.

## 1.28.0

- **New: short command `/bm` for waypoints with a direction arrow**, the way TomTom users know it. A user request: "Waypoint via /bm coordinates, with a pointer." `/bm 52.3 41.8` sets the waypoint on the map you are on – with the game's marker, minimap dot, walking route and the green direction arrow.
- **Formats:** `/bm 45 67`, `/bm 45.3 67.8`, `/bm 45,3 67,8` (decimal comma), `/bm 45,67`, `/bm 45.3, 67.8`, `/bm 45/67`, `/bm (45, 67)` and `/bm [45.3, 67.8]` – so coordinates from guides and websites can be pasted directly. Values from 0 to 100.
- **Own title:** everything after the numbers becomes the title, e.g. `/bm 45 67 Gold mine entrance`. Without a title the waypoint is named "Zone x, y" as before.
- **Another zone:** if a zone name comes before the numbers, the coordinates apply there: `/bm Westfall 45 67`, `/bm Dun Morogh 30.5 60`. Case, spaces, underscores and accents do not matter, a unique beginning is enough (`/bm West 45 67`). The search covers the game's zones and continents in your client's language. Unknown zones report "Zone '…' not found" and no waypoint is set.
- **The arrow comes along:** if you set a waypoint by command while the additional direction arrow is off, BetterMaps turns it on and says once per session in the chat where to turn it off again (main window, page "Waypoints", switch "Additional direction arrow"; `/bmaps hub waypoints`). The switch in the main window shows the new state.
- **Time to arrival like TomTom:** while you move towards the waypoint, the arrow shows the estimated remaining time next to the distance, e.g. "230 yd (0:33)", above one hour as hours:minutes. The estimate comes from your approach over the last three seconds; standing still or moving away shows the distance only. The text is updated at most twice per second.
- **Working with BetterMessenger:** BetterMessenger uses `/bm` too. BetterMaps registers `/bm` only after login and passes everything that does not start with a number unchanged to BetterMessenger (`/bm`, `/bm chat`, `/bm help` …). Coordinates, coordinates preceded by a known zone name and `/bm way …` or `/bm ziel …` (e.g. `/bm way clear`) are handled by BetterMaps. BetterMessenger also stays available as `/bettermessenger`.
- **Also `/way` and `/wegpunkt`** – but only if no other addon (such as TomTom) already uses them. These two never pass anything on.
- `/bmaps way debug` (or `/bm way debug`) additionally names the registered short commands, where `/bm` without coordinates goes and whether the game has already assigned `/bm` to BetterMaps.
- **Policy check:** the feature only concerns display and setting the waypoint via `C_Map.SetUserWaypoint` (as before). No protected functions, no automation of gameplay decisions, no pre-filling of the chat box, no changes to Blizzard tables beyond the usual registration of own slash commands, no interference with other addons – BetterMessenger and other `/bm` owners are only called, never changed.

## 1.27.0

- **Fixed: inside an instance you can get to the world map again.** A user report: "When you are in a dungeon, you can't get to the world map anymore." Cause: the Forever client has no maps of its own for dungeons and raids (its map data only contains the cosmic map, four continents, the zones and a few special maps). Inside an instance the game therefore does not know which map you are on, and BetterMaps could not tell that you were looking at another map – the instance map covered every map, continents and zones included.
- **New: "World map" button** in the header of the instance map, to the right of the instance name. A click shows the zone that holds this instance's entrance and centers the entrance (with the remembered zoom level of that zone). If the entrance lies in no known zone, the continent appears. From there you browse as usual; terrain, labels, map points and all other BetterMaps layers work normally on the world map.
- **Back:** a small panel at the top left then shows the instance name and an "Instance map" button. A click shows the instance map again with the floor shown last.
- **It sticks:** the choice holds while you are in this instance. When you open the map again, the zone with the entrance appears again (after that your browsing is left alone). After leaving the instance or in another instance BetterMaps shows the instance map first again.
- **Key binding:** new under *Key Bindings → AddOns → BetterMaps*: "Switch between instance map and world map in instances" (unbound by default). With the map closed the key opens it right on the world map. Outside an instance a short chat note appears.
- **Commands:** `/bmaps dungeon world` (or `weltkarte`) shows the world map, `/bmaps dungeon instance` (or `instanzkarte`) the instance map, `/bmaps dungeon map` (or `karte`) toggles. `/bmaps dungeon map on|off|toggle|size` still works on the setting. `/bmaps dungeon debug` additionally shows the world map mode and the target map with the entrance.
- In combat the map switches without moving the view; in gamepad safe mode the instance map is off anyway.
- **New: map change log** for the report "in Dun Morogh zooming with the mouse wheel opens the Ironforge map". `/bmaps switch debug` now lists the last 10 map changes with time, from which map to which, and the detected cause: map follows you, reverted, jump after zone change, view at closing, location, world map in the instance, on opening, "mouse click?" (with the map that was under the mouse pointer) or foreign (game or another addon). If the mouse wheel was used shortly before, "wheel x.x s before" is added. If the jump to Ironforge happens again, please type `/bmaps switch debug` right afterwards and send the lines.
- **Policy check:** both only affect the map display. The switch uses `WorldMapFrame:SetMapID`, an unprotected display function; no protected functions, no automation of game decisions, no changes to Blizzard functions.

## 1.26.0

- **New: Jump to me after a zone change.** A user request: if you changed zones since you last closed the map, BetterMaps now opens the map on your current zone and centers it on your character instead of restoring the old view in the old zone. Until now "Remember map view" always restored exactly the view from the last closing, even if you were standing somewhere else by then.
- **Same zone:** if you are still in the zone you were in when you closed the map, nothing changes – the map opens with exactly the view from closing. For this BetterMaps now also remembers which zone you were in when closing.
- **Zoom level:** the jump uses the remembered zoom level of that zone, otherwise the zoom density you used last. If neither is known yet, the game's default view stays; if your position is unknown, the previous behavior applies (remembered view of the map).
- **While the map is open:** when "Map follows you" switches the map because of a zone change, it now also centers on you. Until now the old world spot stayed in the middle, and if it lay outside the new map the map did not switch at all. With "Map follows you" off, the open map stays as it is; the jump then happens the next time you open it.
- **No jump** in combat (caught up on the next opening or right after the fight), in instances (the instance maps apply there), in gamepad safe mode and while a cave zoom is pending.
- **Switch:** "Jump to me after a zone change" on the "Map" page right below "Remember map view", on by default; `/bmaps zoom zone on|off`. It works together with "Remember map view"; with that off the game opens your zone in its default view anyway. Switched off, everything behaves as in 1.25.0.
- `/bmaps zoom debug` additionally shows the switch, the player map now and at closing, the last zone change and the last jump (on opening or via "Map follows you", centered or not).

## 1.25.0

- **Swipe scrolling:** every list and page can now be moved without a mouse wheel – the pages of the main window, the quest search, the boss list, loot list, quest list with quest details and the instance picker in the instance window, and the error log. Hold the left mouse button (or a finger) and drag vertically; the content follows. A click after a swipe (more than 6 pixels of movement) does not trigger the row, a short tap still does.
- **Boss list in the instance window:** dragging vertically scrolls the list, dragging horizontally still takes the boss onto the map. While a boss is being dragged, the list stays put.
- **Grab the scrollbar:** an invisible 14 pixel wide grip area lies over the narrow scrollbar of the main window pages. Dragging the thumb scrolls proportionally, a tap on the track jumps there; the thumb gets wider while hovered or dragged.
- **Key bindings:** new under *Key Bindings → AddOns → BetterMaps*: "Scroll up", "Scroll down", "Page up", "Page down". They move the list under the mouse pointer, otherwise the one used last, otherwise the most important visible one.
- **Page Up/Page Down:** while the main window or the instance window is open, Page Up and Page Down page through the list even without a binding. Every other key still goes to the game, Esc closes the windows as before.
- **Why:** BetterMaps can now be used with a touchscreen, a Stream Deck or the keyboard; until now the lists only reacted to the mouse wheel. The mouse wheel works as before, map zoom is not affected.
- **Technical:** the shared library BetterScroll-1.0 (in `Libs\BetterScroll`, the same one GuildAtlas uses) handles mouse wheel, swiping, the grip area and keys. Without it everything still scrolls with the mouse wheel.

## 1.24.0

- **Map view right at the button:** the round terrain button at the bottom left of the world map now cycles through three views with each click: normal map (Blizzard's map with all BetterMaps symbols) · terrain when zoomed in · terrain only.
- A small legend above the button shows which view is active (white with a gold dot). Click a line in the legend to jump straight to that view. The legend appears while the mouse is over the button or the legend and for a few seconds after each click; it is hidden in the dungeon view.
- The button's tooltip names the active view and the one the next click switches to, and the icon changes with the view.
- The key binding and `/bmaps terrain toggle` cycle through the same three views.
- "Terrain always" can still be chosen in the settings; from there the next click goes to the normal map.
- Until now the button only switched between "Terrain only" and the view chosen before.

## 1.23.1

- The second-screen map (pixel strip and companion program) has been removed again.
- The second screen mode of an interim version has been removed as well.

## 1.20.0

- **Fixed: preloading the terrain map now really works.** Since 1.14.0 BetterMaps was supposed to load the terrain tiles in the background after login, so that the map would appear in one go. That never happened: the preloaded tiles sat invisible in the background, and the game only fetches a file when it is actually drawn on screen. So the map still loaded row by row the first time you opened it.
- Now BetterMaps really loads all tiles after login – your current continent first (the tiles around you first of all), then both continents and the world map – and asks the game for every single tile whether it has arrived. Preloading only counts as finished once every tile is loaded.
- The first login after the update takes a little longer: the game downloads the tile files once from the server, a few minutes in the background, while you can keep playing normally. After that the files are stored locally, and every later preload is done within seconds. Once the map is preloaded, it opens completely in a single step, with no tiles popping in.
- While the tiles of the map you are looking at are still loading, a line at the bottom centre of the world map shows the progress: "Loading map tiles: x/y – only the first time". It disappears by itself once everything is loaded, and it is never shown in the dungeon view.
- `/bmaps preload debug` now also shows how many tiles are currently being loaded, how many are finished, how many had to be requested again, and for each preloaded continent how many of its tiles the game reports as loaded. `/bmaps preload off` stops preloading right away; `on` resumes it and skips tiles that are already loaded. There are no new settings – the two existing switches "Preload terrain map" and "Keep terrain tiles in memory" stay as they are.

## 1.19.0

- **New "Follow me" button on the world map:** a request from the community – "My position" had to be clicked again every time the map was opened. Right of "My position" there is now a third round button with a crosshair. While it is switched on, the map centers on your position by itself when it opens, just like after a click on "My position", and then keeps up with you as you move. The zoom always stays as it is.
- If you drag the map with the mouse, following pauses so you can look around in peace; the icon turns half transparent then. A click on the button or on "My position" resumes following right away, and it runs again anyway the next time you open the map. A click while following is running switches it off. When switched on, the button has a green ring in the colour of the waypoint dot.
- If you browse to another map, following does not switch back; only the next time you open the map does it return to you. In combat, in gamepad safe mode and where your position is unknown it waits quietly.
- While following is active, the mouse wheel zooms onto your character instead of the cursor, so you stay in the middle.
- Off by default: if you use the remembered map view, you still find the map the way you left it. The setting is saved.
- New switch "Follow my position on the world map" in the main window (Map page, Map window section, right below the switch for the "My position" button).
- New commands: `/bmaps locate follow on|off|toggle` (German `/bmaps standort verfolgen an|aus|umschalten`); `/bmaps locate debug` now also shows whether following is on, whether it is paused, how often it has centered and when it last did.
- New key binding "Follow my position on the map (on/off)" (Key Bindings → AddOns → BetterMaps, unbound by default).

## 1.18.0

- **New "Map symbols" page:** everything BetterMaps draws on the world map, the minimap and in the dungeon view can now be switched on and off individually in one place. The page sits in the main window right below "Map" and has three sections: on the world map (flight points, flight points of the other faction, dungeon entrances, ships/zeppelins/tram, spirit healers, quest givers, zone transition arrows, waypoint, route, zone names, level ranges, subzones, zone outlines, cave labels, shading of unexplored areas), on the minimap (waypoint, route) and in the dungeon view (boss markers, room highlight). These are the same switches as on their usual pages – whatever you change here also applies there.
- The "All on", "All off" and "Defaults" buttons switch all symbols on, off or back to their defaults at once. Sizes and fine-tuning stay on their own pages. The game's map pin, the quest search marker and the instance window are not affected.
- **New switch "Waypoint on the world map (green dot)"** (Waypoints page, on by default): a request from the community – the green waypoint dot overlapped with the markers of quest helpers and other waypoint addons. When the switch is off, BetterMaps no longer draws the dot on the world map. The arrow, the minimap dot, the route, sharing and the game's map pin keep working.
- **Two new switches for the dungeon view in the world map** (Instances page, on by default): "Boss markers in the dungeon view" and "Highlight the current room". The header, the boss list and the floor buttons always stay visible.
- New command: `/bmaps symbols` opens the page, `/bmaps symbols on|off|default` switches all map symbols at once and confirms it in chat (German `/bmaps symbole an|aus|standard`, also `/bmaps icons`).
- **Fixed: the sidebar of the main window shows its icons again.** Until now every page only had a question mark next to it, because the path to the icons was misspelled. The intended icons now appear.

## 1.17.2

- **Compatible with Naowh Forever (map window):** with Naowh Forever, the map window jumped to a different spot and changed its size every time you opened it with M. The cause: both addons set the size of the map window, each from its own values, and Naowh Forever remembered the shifted position as its new home position. Now: while Naowh Forever's QoL module is on, its "Map Window" manages the size and position of the map window and BetterMaps stands back. BetterMaps' size grip is hidden then, you get a chat notice once when you first open the map, and `/bmaps scale` as well as the main window (Map page) show who is managing the size. The size saved in BetterMaps is kept: as soon as Naowh Forever's QoL module is off, BetterMaps applies it again.

## 1.17.1

- **Compatible with Naowh Forever:** When Naowh Forever (Waypoint Pin, Journeys, routes) sets a waypoint, BetterMaps no longer takes it over as its own and never clears it – neither on arrival nor at login. This ends the loop in which the other addon's waypoint kept reappearing on the map. If you explicitly set a BetterMaps waypoint yourself, it replaces Naowh Forever's; you get a chat notice once.
- **New switch "Also set the game's waypoint"** (Waypoints page, on by default): when it is off, BetterMaps no longer sets the game's map marker. Your pin, the arrow, the minimap dot, sharing and the route keep working. Switching it off removes a game waypoint set by BetterMaps once; switching it on puts your waypoint back into the game.
- **New "Waypoint system" dialog:** when Naowh Forever with its waypoint features is loaded, BetterMaps asks 10 seconds after login (never in combat) whether you want to use BetterMaps or Naowh Forever for waypoints. "BetterMaps" lets BetterMaps set the game's waypoint and tells you how to switch off Naowh's Waypoint Pin and the Journeys map route (BetterMaps does not change other addons' settings). "Naowh Forever" switches off "Also set the game's waypoint" and "Adopt map pins from your group"; your BetterMaps waypoints stay as pin, arrow and route. "Ask later" saves nothing. The choice applies to all characters.
- New commands: `/bmaps waypoint game on|off` (German `/bmaps wegpunkt spiel an|aus`) and `/bmaps waypoint choose` (German `/bmaps wegpunkt wahl`) opens the dialog again; the main window has a "Choose waypoint system" button for it. `/bmaps way debug` also shows the switch, whether the game waypoint was set by BetterMaps, the other owner, whether Naowh's Waypoint Pin is active, the saved choice and the last refused takeover.
- Walking routes now also lead through buildings, gates and tunnels: Winterspring, Felwood and Moonglade are connected to the rest of Kalimdor again via Timbermaw Hold, and Stormwind connects to Elwynn Forest through its city gate. Routes still prefer roads and open terrain.

## 1.17.0

- **New: route to the destination.** A red dot trail leads from your position to your waypoint – or, if none is set, to the game's map pin, the quest search target or the tracked quest. The route follows roads and terrain from your own client's game data and goes around water, steep slopes and impassable spots instead of just pointing straight ahead. It appears on the world map and on the minimap, gets shorter as you walk and is recalculated when you leave it. While a long route is still being calculated (this can take a few seconds) or where there is no data for an area, a thinner, darker straight line shows the direction. It is only drawn when the destination is on the same continent. No external data is used.
- New settings on the Waypoints page in the Route section: "Route to the destination" (on), "Route on the minimap" (on) and "Size of the route dots" (50–200 %).
- New commands: `/bmaps route on|off|toggle`, `/bmaps route minimap on|off`, `/bmaps route size 50-200`, `/bmaps route replan` (calculate the route again) and `/bmaps route debug` (destination, calculation, route length, dots drawn); German `route an|aus|umschalten|minimap|groesse|neu|debug`.
- **New map zoom: stepless, smooth and without snapping back.** BetterMaps now handles the mouse wheel over the world map itself. Every wheel step zooms a bit further – no longer in fixed steps – right onto the spot under the cursor: the point you are pointing at stays under the cursor while zooming. The map glides smoothly to the new size; quick wheel steps in a row add up.
- **Fixed: the map no longer bounces back.** The zoom used to jump back one step at the outermost level and jump up again when zooming into the terrain view. The cause was that BetterMaps took your wheel zoom for a reset by the game and wrote the old view back. That guesswork is gone: BetterMaps now always knows which view it set itself and only writes a view back when the game resets the map to the smallest zoom level in the centre without a map change (for example when the map window is enlarged) – at most once.
- **New settings** on the Map page in the map zoom section: "Mouse wheel zoom by BetterMaps" (on; off = the game zooms in fixed steps as before), "Zoom speed" (fine, normal, fast) and "Zoom animation" (on; off = every wheel step jumps instantly).
- New commands: `/bmaps zoom wheel on|off`, `/bmaps zoom speed 1|2|3` and `/bmaps zoom animation on|off`. `/bmaps zoom debug` now shows whether the wheel zoom is active, how many wheel steps arrived, the last wheel step (direction, cursor spot, target), the current and target zoom, the known view, undone game resets and adopted outside changes (e.g. dragging).
- Dragging the map, "Remember map view", the view at closing, "My position", the cave zoom and automatic map switching work as before. A view is only remembered once the zoom has settled – if you close the map in the middle of a zoom, the target view is remembered.
- In gamepad safe mode the mouse wheel stays with the game.

## 1.16.4

- **Fixed: mouse-wheel zoom no longer bounces back.** "Remember map view" could undo your own wheel zoom: when the zoom finished within a single frame (e.g. a short hitch while the terrain tiles load, right when you zoom into the terrain view) or right after a restored view, BetterMaps took the jump for a reset by the game and wrote the old zoom back – the map bounced off the outermost or innermost zoom level. Wheel and click zooms are now recognised by the game's own zoom target and always win for 1.5 seconds; nothing is written back.
- No view is recorded while a zoom animation is still running, so remembered views always sit exactly on a zoom level.
- The finer zoom levels are re-attached before a view is restored, so a restore right after a map change can no longer be capped at the game's default maximum.
- `/bmaps zoom debug` now lists your last wheel/click zoom and the last interventions of BetterMaps (kind, map, zoom, position, age) – helpful if the map still jumps.

## 1.16.3

- **Fixed: turning off "Show minimap button" now reliably hides the button**, even if other addons (minimap button collectors, button bars, data broker displays) show buttons again.
- With the switch turned off, BetterMaps no longer creates the minimap button at login at all. Your data broker display (Titan Panel, Bazooka, ChocolateBar and similar) keeps working as before.
- New command `/bmaps minimap debug` shows the state of the minimap button in one line (switch, hidden, shown, visible, parent frame, parked, LibDBIcon version, data object) – helpful if another addon still shows the button.

## 1.16.2

- **Flight timer bar – see how long your flight still takes:** when you fly from one flight point to another, a bar below the minimap shows the destination on the left and the remaining time on the right; it fills up as you fly. If the flight takes longer than expected, the bar turns orange and shows the overtime (e.g. "+0:20"). On landing it briefly shows "Arrived".
- **Flight times for every route of both factions** are calculated from the flight path data of the game client (path length ÷ flight speed, stops included) and calibrated automatically with your own flights; measured times take precedence. The bar therefore counts down from the very first flight on almost every route; where no path data exists, it counts the elapsed time ("learning") and learns the route.
- **Your own flights are measured as well:** repeated flights refine the time of a route (average of up to five flights); if a flight differs by more than 15 %, the new time replaces the old one. A flight only counts if it was flown completely, from a flight master to a flight point (not after a loading screen or a login during the flight). No times are taken from other addons.
- The destination is taken from your click on the flight map and confirmed by the flight point you land at; if they differ (e.g. after an early landing), the landing point wins.
- **Frequent flyer perk:** if your character has the perk (flights 20 % faster), BetterMaps takes this into account – times are stored at normal speed and shown shortened accordingly.
- **Movable:** drag the bar to any place; it remembers the position. Lock it with the switch or `/bmaps flighttime lock`. By default it sits below the minimap; "Move bar below minimap" in the main window or `/bmaps flighttime reset` brings it back.
- Hover over the bar to see start and destination, expected duration, elapsed time, stops, the source of the time (learned n× or calculated from flight paths), and whether the frequent flyer perk is active.
- Switches "Flight timer bar" (on), "Lock flight timer bar" (off) and "Message when a flight time is learned" (on) on the Map page in the section Flight points, plus the buttons "Show flight timer bar" (20-second preview for positioning) and "Move bar below minimap". `/bmaps flighttime on|off|toggle`, `lock [on|off]`, `reset`, `preview`, `list` (learned routes from the last flight master), `clear` (asks first, `clear yes` deletes the learned times), `calibration` (calibration factor and the number of flights it is based on; `calibration reset` resets it) and `debug` (hops of the last flight with length, speed, calibration and waiting times; alias `flugzeit`). With the bar switched off, flight times are still measured.

## 1.15.0

- **Unexplored areas are darkened on zone maps** – you can see at a glance where you have not been yet. On the terrain map the unexplored areas appear slightly darker in their exact shape; on the regular world map they are revealed and drawn darkened instead of staying blank. As soon as you explore an area it is shown normally right away.
- The area shapes come from the game data of your client (build 1.60.1.70338, 84 map arts with 1073 areas). Zone maps only, not continent, world or instance maps; the feature rests in the dungeon view and in gamepad safe mode. Labels, cave maps and all map icons stay on top.
- If Leatrix Maps or MapUtils already reveal the map, BetterMaps draws nothing extra on the Blizzard map; the terrain map is still darkened.
- Switch "Darken unexplored areas" (on by default) and slider "Darkening strength" (10–80 %, default 35 %) on the Map page (section Terrain). `/bmaps unexplored on|off|toggle`, `/bmaps unexplored strength <10-80>` (alias `unerforscht`), `/bmaps unexplored debug` shows map, map art, layer, the number of explored and unexplored areas, textures and display mode. `/bmaps mapdebug` has a line for it, `/bmaps perf` measures it as "explore".

## 1.14.0

- **Instant map: the terrain map is ready the moment you open the map** – until now the terrain tiles were only requested when the map opened and then appeared tile by tile while the game streamed them from disk. BetterMaps now loads the terrain tiles in the background, a few per frame: 2 seconds after logging in or a loading screen it starts with the continent you are on (nearest tiles first), then the other continent; in a dungeon with terrain tiles it loads that instance first. When you open the map, all tiles that are already in memory are placed in one go and shown at full opacity right away, without the fade-in.
- **Tiles stay in memory:** tiles that were loaded once are no longer handed over to other maps when you switch zones or continents, so switching back is instant too (up to 2600 tiles; above that the oldest free tiles are reused as before). Coast masks stay attached to their tiles.
- Preloading never starts in combat (it waits and continues afterwards), takes only 10 tiles per frame while the map is open, and does nothing in gamepad safe mode.
- Switches "Preload terrain map" and "Keep terrain tiles in memory" on the Map page (section Terrain), both on by default; turning the second one off restores the old behaviour. `/bmaps preload on|off|toggle|now` (alias `vorladen`), `/bmaps preload debug` shows the queue, the number of textures, how many of them the game reports as loaded, and cache hits and misses since login. `/bmaps mapdebug` has a line for it, `/bmaps perf` measures it as "preload".

## 1.13.0

- **Fixed: "My position" now really centers the map on you** – the game's `InstantPanAndZoom` mixed the target with the current view centre unless it is told to ignore the scale ratio. At the same zoom level the button therefore changed nothing, and restoring the remembered view on opening only landed roughly. BetterMaps now passes Blizzard's `ignoreScaleRatio` flag, so your position, the restored view and the cave zoom are exact.
- **"My position" tells you why it cannot act:** in gamepad safe mode, when centering fails, or when the world map cannot be opened. `/bmaps locate` (alias `standort`) and the key binding "Center map on my position" now open the closed map on your zone and center it right away. `/bmaps locate debug` shows a pending center request.
- **The view at closing is remembered per character:** another character no longer opens the map where your other character left it. The old account-wide entry is dropped once; entries of other characters older than 7 days are removed. `/bmaps zoom debug` shows the character and how many characters are stored.
- **Fixed: the Dun Morogh map reported "Ironforge" almost everywhere** – the game data gives the Ironforge highlight in Dun Morogh an empty hit rectangle and a large texture, so big parts of the zone were treated as Ironforge and a click opened the city map. BetterMaps now checks the hovered child map against the real city area: outside it, the zone info shows Dun Morogh and a click that switches to Ironforge is undone right away, keeping your view. The same applies to Undercity in Tirisfal Glades. Not in combat or gamepad safe mode; the game's yellow highlight itself is unchanged. `/bmaps switch debug` counts the rejected map links.
- **Player arrow on the world map – size and color:** your own arrow on the world map can now be made larger (100–300 %) and recolored (white, yellow, orange, red, green, cyan, pink), so it is easy to spot on zoomed-in maps; "Default" keeps the game's arrow. Slider "Player arrow – size (%)" and color choice "Player arrow – color" on the Map page (section Map window); `/bmaps playerarrow` (alias `spielerpfeil`) with `size 100-300`, `color <name>`, `reset` and `debug`. Does nothing in gamepad safe mode.
- **Data broker display (Bazooka, Titan Panel, ChocolateBar …):** the BetterMaps broker can now show zone, subzone and coordinates (e.g. "Elwynn Forest · Goldshire · 54.3, 50.7"), updated twice per second; the tooltip of the minimap button shows the same line. Switches "Broker: zone", "Broker: subzone" and "Broker: coordinates" on the Settings page under Minimap button (all off by default); `/bmaps broker zone|subzone|coords on|off|toggle` and `/bmaps broker debug`. Where the game gives no position (dungeons, gamepad safe mode) the coordinates show "–".

## 1.12.1

- **Fixed: closing the map with the M key lost the remembered view** – when the map is closed via the key, the game resets it (fully zoomed out, centered) before BetterMaps saves the view; closing with Escape did not do this. BetterMaps now detects this reset and saves the last real view. `/bmaps zoom debug` counts the caught resets.

## 1.12.0

- **New "My position" button on the world map:** at the bottom left, right of the round terrain button, there is now a second round button with the player arrow. A click takes the map to your current position: if you stand on the map shown, it is centered on you; otherwise it switches to the map you are standing on and centers there. If you have zoomed in, the zoom is kept (on a map switch with the same zoom density); if you are fully zoomed out, BetterMaps uses the saved zoom density or a middle step. If the game resets the zoom after the map switch, BetterMaps restores the view right away; "Map follows you" does not switch back afterwards.
- In combat only a note appears, in gamepad safe mode nothing happens; if your position is not known, BetterMaps says so. In instances the button only switches the map. In the dungeon view it is hidden like the terrain button.
- Switch “"My position" button on the world map” on the Map page (on by default), `/bmaps locate` (alias `standort`) to center, `/bmaps locate on|off|toggle` and `/bmaps locate debug`; key binding "Center map on my position" (Key Bindings → AddOns → BetterMaps, unbound by default).

## 1.11.0

- **Instance maps with the map images from ForeverDungeonJournal:** taken over with thanks from the addon ForeverDungeonJournal by Exehn, the world map and the instance window now show its drawn maps for the Forever dungeons that have no Blizzard map – Hall of Thanes, Ruins of Lordaeron, Dalaran (floor 1 Underbelly, floor 2 city, with floor buttons) and Excavation Site: Wetlands – instead of the floor plan from the interior tiles. The images are fitted to the floor plan, so bosses, your room and your group stay where they were; where the fit is uncertain (Excavation Site) the map shows only the image without boss and room markers.
- **Patches on Blizzard's dungeon maps:** on the maps of Gnomeregan, Razorfen Kraul, Scarlet Monastery (Graveyard), Ragefire Chasm, Deadmines, Wailing Caverns, Shadowfang Keep, Stormwind Stockade and Blackfathom Deeps small patches cover the printed skulls and title banners that do not match the boss icons. They sit above the tiles and below all icons.
- Only the map images are used (44 files under `JournalMaps\`) – no bosses, positions, entrances, floor transitions, quests, loot or texts.
- Switch "Map images from the Dungeon Journal" on the Instances page (on by default) or `/bmaps dungeon journal on|off`; off = everything as before. `/bmaps dungeon debug` tells whether journal images are active (source, floor, number of patches, fit value). If an image cannot be loaded, the floor plan appears as before with the note "Map image could not be loaded – floor plan".

## 1.10.0

- **Remember map view – the map no longer jumps back to you:** when you open the world map, it shows exactly the map, zoom and section you had when closing it – even if you are standing in another area by now; "Map follows you" then does not switch to your zone when opening. If you change zones while the map is open, the map only switches if the center of your view also lies on the new map: the zoom and the same spot of the world are kept, and the map never centers on your position anymore; if the center lies outside, the map stays as it is. If the game resets the zoom after a zone or area change, BetterMaps detects this and restores the view right away. In combat, in gamepad mode, in instances and after more than 7 days the old behavior applies. `/bmaps zoom debug` shows the view at closing, the zoom density and resets, `/bmaps switch debug` the skipped switches; `/bmaps zoom keep clear` also clears the view at closing.
- **Ironforge in the terrain map:** the interior of the city is now rendered permanently into the terrain tiles – like Stormwind –, in Dun Morogh as well as on the city map. Ironforge is no longer a separate cave map (no ward name overlay, no automatic zoom when entering); Undercity stays as before. Four tiles with double resolution under `Tiles\`.
- **Data for patch 1.60.1.70338:** all game data read again; terrain, caves, passages, zones, flight points and instances are unchanged. Coast masks reworked (48 masks, three pure sea tiles at the eastern edge of Kalimdor are dropped); the bosses of the Wailing Caverns now have models.

## 1.9.9

- **Dungeon quests only on request – search with X and star:** the quest markers ("!"/"?") in the instance window and the instance quest givers on the zone map are now off by default (switched off once when updating; switches "Quest markers in the instance map" and "Instance quest givers on the zone map" on the Instances page). Instead you search: a search field at the top of the Quests panel of the instance window (with a "Show" button per quest), the field "Search quest" on the Instances page, or `/bmaps quests find <text>` (several results: `/bmaps quests show <no.>`). "Show" opens the world map and marks the NPC with a red **X** – outside at its coordinates, inside the same dungeon in the NPC's room on the instance map. Standing in the X, it pulses yellow; a click on it targets the NPC and marks it with a **star** (in a raid only as leader or assistant). In combat the map opens only afterwards and the X cannot be clicked. The X disappears when the quest is accepted or turned in, with "Remove X" or `/bmaps quests clear-x`.
- **Boss icons in the world map:** the icons now hang below the instance map itself and are moved back there on every rebuild, so their screen size matches the slider "Boss icons in the world map - size" at every zoom level. The window slider is now called "Boss icons in the instance window - size" so the two are not mixed up. `/bmaps dungeon debug` shows a new line "Markers" (parent, size, scale, screen size, setting and the number of visible Blizzard boss pins).

## 1.9.8

- **The instance map is never black anymore:** if the client does not load a tile of the dungeon map by its file number (seen in the Ruins of Lordaeron), BetterMaps now tries it by its file name (`Interface\WorldMap\…`) first and only then by the file number. If more than half of the tiles of a floor are still missing, the world map – and the instance window as well – automatically shows the floor plan from the interior tiles, with the note "Map image could not be loaded – floor plan" at the top. The map image is tried again the next time you enter. The background of the instance map is a bit lighter so an empty map does not look like a black screen. `/bmaps dungeon debug` names the loading path of tile 1 and the number of failed tiles per floor.
- **Remember map view works reliably again:** after restoring the saved view, BetterMaps checks again after 0.2 and 0.6 seconds whether the game has reset the zoom right away and then restores it again (at most three times). If you zoomed or dragged yourself in the meantime, your choice stays. This applies when opening the map and on every map change. The game's own reset is no longer saved as your choice. `/bmaps zoom debug` shows the saved maps and the result of the follow-up check.
- **Names on the terrain map get smaller when zooming in:** zone, city, place and level names now scale with the zoom – fully zoomed in they are half the size of fully zoomed out by default. New slider "Shrink names when zooming in (%)" in the Terrain section below the size sliders (0–80%, default 50; 0 = always the same size as before) or `/bmaps labels zoom 0-80`.

## 1.9.7

- **The map can be dragged over the instance map again:** the instance map in the world map no longer takes the mouse, so dragging and zooming (mouse wheel) work everywhere on it, also over the boss symbols.
- **Boss symbols only show the tooltip:** name, "Boss x of y" and the source of the position. A click no longer opens the instance window (it showed up black from the world map); the window with the loot is still available via `/bmaps dungeon`.
- **Boss symbols in the world map are smaller and adjustable:** own size, independent of the instance window – slider "Boss icons in the world map - size" on the Instances page directly below "Show the instance map in the world map" (10–40, default 18) or `/bmaps dungeon map size 10-40`. Rank number and name scale along; the change applies immediately without rebuilding the map.
- `/bmaps dungeon debug` shows three more lines (mouse, visibility of the instance map, first map tile) to help find a black instance map.

## 1.9.6

- **Instance map in the world map:** when you open the world map (M) in a dungeon or raid, it now shows the instance map instead of the zone map of the surroundings – with the bosses. The client itself has no world map for any instance, so BetterMaps lays the map onto the map canvas: Blizzard's drawn dungeon map (the current floor) for 28 instances, and for the others – including the new Forever dungeons – a floor plan from the interior tiles of the game data. No third-party databases, everything comes from the game files.
- **Floors:** maps with several floors get small round buttons with the floor number at the bottom left; the floor shown is highlighted in gold. The floor follows your room where the data or the bosses tell which floor it is on; a floor chosen by hand stays until you walk into a room on another floor and is remembered for that room.
- **Bosses:** boss symbols as in the instance window (portrait, number), tooltip with name, "Boss x of y" and the source of the position; a click opens the instance window with the boss's loot (since 1.9.7 tooltip only). Bosses without a known position are listed in a small list at the top right. The instance name and "Room: …" are shown at the top left; in the floor plan the current room is marked subtly. The visible part of the map is never changed.
- While the instance map is shown, terrain, labels, borders, cave maps, map points, passage arrows, the waypoint pin and the zone info are hidden; everything returns when you leave the instance. If you pick another map in the dungeon (e.g. the continent), it shows as usual; back on your own zone map the instance map is there again.
- Switch "Show the instance map in the world map" on the Instances page (on by default) or `/bmaps dungeon map on|off|toggle`; `/bmaps dungeon debug` and `/bmaps mapdebug` show the state. Not in gamepad mode.
- **"Open the instance map when entering" is now off by default** (and is switched off once by the update), because the world map now shows the dungeon itself. The window is still there: `/bmaps dungeon`, main window → Instances or right-click on a dungeon entrance; the switch can be turned back on.

## 1.9.5

- **Fullscreen without black bars:** in the maximized map (Blizzard's maximize button) the black bars to the left and right of the map are now transparent, so you see the game world next to the map. The map, its frame, title bar and buttons stay as they are; clicks next to the map still do not reach the world. Switch "Fullscreen: hide the black border" on the Map page (on by default) or `/bmaps blackout on|off|toggle`; `/bmaps blackout debug` and `/bmaps mapdebug` show the state.
- **Terrain/Blizzard map toggle button now small and round at the bottom left:** the button only shows an icon (terrain map or Blizzard map, depending on what a click switches to); its text and the current mode are in the tooltip.

## 1.9.4

- **Terrain map no longer stutters:** dragging and zooming the map no longer reloads tiles or keeps rebuilding the terrain – the tiles simply move with the map. While zooming only the labels are adjusted at short intervals.
- **Built in steps when opening:** when a map opens, the visible part appears first and the rest of the map is added over the next frames – no more long freeze, not even on the world map.
- **Switching without reloading:** switching between "Terrain only", the Blizzard map and the other modes, as well as zooming out and back in with "When zoomed in", shows the terrain again instantly without reloading the tiles. Zone and place names are already laid out a little beyond the edge of the view and are there right away while dragging.
- `/bmaps perf` additionally measures tile placement (`terrain:place`) and the view calculation (`terrain:view`).

## 1.9.3

- **Symbols reliably above terrain, caves and labels again:** since 1.9.2, instance entrances, transports, graveyards, zone transition arrows and the waypoint pin could disappear under the terrain map; only the flight points remained visible. All map symbols now take their layer from the highest of map surface, terrain map, cave map, labels and Blizzard's exploration layer, keep their order (transition arrows < map points < flight points < waypoint) even at the upper limit, and are re-layered once per second if Blizzard reorders the map layers.
- **More diagnostics in `/bmaps mapdebug`:** layers and strata of map surface, scroll frame, exploration layer, terrain (with mode), caves and labels, the base layer used for the symbols, and for every symbol type the number of pins, active and shown pins, the first pin's layer, scale, anchor point and size, plus the last error.
- **New command `/bmaps perf [seconds]`:** measures for 1–30 seconds (default 5) how much time BetterMaps needs per frame while you zoom and drag the map – per part (symbols, terrain, labels, caves, zoom, window size, waypoints), in total and compared with the average frame time – and counts the visible terrain textures, masks, labels, border lines and symbols. Outside a measurement this costs nothing.

## 1.9.2

- **Symbols no longer jitter:** flight points, instance entrances, graveyards, zone transition arrows and the waypoint pin are now attached directly to the map surface, like Blizzard's own pins. When zooming and dragging quickly they move exactly with the map, without lagging behind. Symbols at the edge of the map are now cut off by the window instead of being hidden completely. `/bmaps mapdebug` shows "ScrollContainer.Child" as the view frame.
- **Labels keep their size when resizing the window:** when you make the map window larger or smaller (grip at the bottom right, "Map window – size" slider, `/bmaps scale`), zone, city and place names and zone borders no longer grow or shrink with it; they keep their set screen size ("Zone and city names – size" / "Place names – size" sliders, `/bmaps labels size …`). A larger window offers more room, so fewer names are left out. While dragging the grip the labels follow in short steps. `/bmaps labels debug` shows the window scale.

## 1.9.1

- **Coast masks:** pixel-accurate coastlines instead of tile edges – coast tiles are cut with a mask from the game data, the sea shows the background, no more black blocks along the coast.
- **Smaller, adjustable labels:** zone, city and place names are smaller; two new size sliders in the Terrain section ("Zone and city names – size", "Place names – size", 50–200%) or `/bmaps labels size zones|subs <50–200>`.
- **World map thins out labels:** on the Azeroth world map zone names are drawn a little smaller; overlapping names are moved down one line or left out – starting zones take precedence.
- **Resize the map window:** drag the bottom right corner of the map window to make it larger or smaller, the map scales along; "Map window – size" slider and "Reset (100%)" in the hub, `/bmaps scale <50–200>|reset|on|off`. Windowed map only; in combat the size is applied afterwards.
- Fixed: in "Terrain only" mode the cave structure did not show when entering a cave. The cave map now always lies above terrain and background in every mode, even when Blizzard reorders the map layers.

## 1.9.0

- **World map with terrain:** the terrain map now also appears on the Azeroth world map with both continents side by side. Only real tiles are counted, the limit is 1200; "Always" therefore shows the terrain on continent and world maps too.
- **"Terrain only" mode:** completely covers Blizzard's painted map – satellite view on a dark blue background, on every zoom level up to the world map. Switch with the "Terrain only" / "Blizzard map" button at the top right of the world map, with `/bmaps terrain toggle` or with a key binding (Key Bindings → AddOns → BetterMaps, unbound by default).
- **Labels:** zone names in large gold capitals with the level range below in the faction colour (blue Alliance, red Horde, yellow contested), capitals in gold; when zoomed in, place names as well. Labels keep their size while zooming, overlapping place names are left out.
- **Zone borders** as white lines (off by default).
- Everything can be switched separately in the Terrain section of the Map page or with `/bmaps labels zones|subs|levels|outlines on|off`.
- Inns and vendors are missing on purpose: they are not part of the client data.

## 1.8.4

- Fixed: after uncovering a new area, Blizzard's painted map lay on top of the terrain map again. BetterMaps now checks the layer continuously and puts itself back above the exploration layer.

## 1.8.3

- Map data for Forever build 1.60.1.70291 (patch of 2026-10-08): two new caves (Twilight Hollow, Blackmaw Hold), Stonewrought Dam removed, Deepwater Tavern re-measured; instance maps and terrain tiles updated.
- Sea tiles that the client has delivered black since the patch are no longer drawn; the terrain map background shows there instead.

## 1.8.2

- Terrain map: background in the water colour of the tiles; empty, black sea tiles are no longer drawn but fade softly into the background.

## 1.8.1

- Terrain map: dark background and soft edges instead of black borders; opacity and background adjustable (Terrain section on the Map page). The terrain also fades out softly when you zoom out.

## 1.8.0

- **Ten languages:** BetterMaps now speaks English, German, French, Spanish (also for Mexican Spanish clients), Russian, Portuguese (Brazil), Italian, Korean and Chinese (simplified and traditional). All texts are translated – main window, buttons, tooltips, settings, help, error and debug output, quest panel and the BetterSync consent window.
- **Automatic or fixed:** the language follows the game client by default ("Automatic (client)"). A fixed choice is possible in the game menu (dropdown with the native language names), with the language buttons in the main window or with `/bmaps lang <code>` (e.g. `fr` or `frFR`); takes full effect after `/reload`. If a text is missing in the chosen language, the English one appears.
- **BetterSync texts translated:** the library BetterSync-1.0 (revision 5) now takes its texts from the addon, so the consent window and the `/bettersync` messages appear in all ten languages. The same library ships with GuildAtlas and BetterMessenger.

Limits: names from the game data (instances, bosses, places, zone passages, caves) exist only in German and English – in other languages BetterMaps shows the name the game itself provides, otherwise the English one. Spirit healers are recognised by name only in German and English (recognition by NPC ID works in every language). The translations have not yet been reviewed by native speakers – corrections are welcome as a comment on CurseForge.

## 1.7.7

- Spirit healer dot size adjustable: new slider on the Map points page (6–32, default 11).

## 1.7.6

- Spirit healers now appear as a small green dot instead of a gravestone (about half the size of the other map points).

## 1.7.5

- **Spirit healers/graveyards bundled:** spirit healers/graveyards of the old world are now shipped with the addon (103 positions on the zone maps), because the Forever client and Blizzard's current game data no longer contain a graveyard list; learned graveyards still add missing and new zones.

## 1.7.4

- Learned data updated: 32 boss positions, 437 loot entries, 1 instance quests, 0 room names, 1 graveyards (08.10.2026).

## 1.7.3

- Learned data updated: 32 boss positions, 437 loot entries, 1 instance quests, 0 room names, 1 graveyards (08.10.2026).

## 1.7.2

- Learned data updated: 32 boss positions, 435 loot entries, 1 instance quests, 0 room names, 1 graveyards (08.10.2026).

## 1.7.1

- Learned data updated: 32 boss positions, 412 loot entries, 1 instance quests, 0 room names, 1 graveyards (08.10.2026).

## 1.7.0

- **A boss kill is no longer lost when the room is unknown.** Until now a kill was silently dropped when the game's zone text did not match any room from the addon data (the loot was learned anyway). If BetterMaps finds neither a position nor a room at a kill, it now remembers the boss as "seen" – together with the zone text the game provides at that moment – and says exactly once in the chat "<boss>: seen – room unknown (<zone text>)". Merely targeting or hovering over a boss does this without a chat line. A sighting does not put a symbol on the map. Loot is learned as before.
- **Room log.** Inside instances BetterMaps notes every zone text the game provides, with the minimap text and whether it could be matched to a room (each combination once per session). New data file `MapRoomsSeen.lua` for such texts: when a text is assigned to a room there, the addon also recognises the room under that name. The file starts empty.
- **Instance window opens in the fitting view.** If an instance has Blizzard's tiled map and an interior view, the window now opens in the interior view when all known boss positions lie there and none on the tiled map. Until now it always opened on the tiled map, and bosses learned per room were not visible when opening. Switching still works.
- **Shipped boss positions with a room.** The positions shipped with the addon (`MapBossSpots.lua`) can now lie in the interior view and carry a room name; the bosses list then shows "Room: …".
- **More data for the author (BetterSync, only with consent).** BetterMaps sends to the addon author while he is online: boss positions now with room name and the "room-accurate" marker, sightings without a position (with zone text), the logged room texts and the places of quest givers and turn-ins of instance quests (quest ID, NPC ID and name, outside the zone and coordinates, inside the instance and room). Boss positions in the previous form are still read. Still no chats and no personal data; only the author sees the sender's name. Honest limit: addon messages only reach guild members – so the author only receives from players in his guild, and only while he is online.
- **The consent window appears once more.** The library BetterSync-1.0 (revision 4) now also names instance rooms and quest giver places in its consent text; that is why the window asks once again – even if you had already agreed. The window is a bit taller, and the author's store holds 20,000 instead of 5,000 entries. The same library ships with GuildAtlas and BetterMessenger; the newest one is loaded.
- **Shipped quest places.** New data file `MapQuestsLearned.lua` with collected places of quest givers and turn-ins of instance quests. The quest panel uses them as a third source after your own learned data and the guild's; such places carry a "shipped" badge in the details. Quests that are only listed there appear with the title stored there. The file starts empty.
- **Graveyards and spirit healers are learned.** The game data of this client contains no graveyard list (and the other current Classic clients no longer ship it either); the game only tells addons the graveyards of a map while you are dead. So BetterMaps now learns graveyards outside instances itself – from the list the game gives you as a ghost for the current (and the open) map, from your spawn point as a ghost and from spirit healers you target, hover over or talk to. Learned graveyards are saved permanently (nearby measurements are merged and averaged) and, with the map points switch "Graveyards", also appear while you are alive, on continent maps with at most 300 points. The tooltip says "learned in game" or "bundled with the addon". `/bmaps poi debug` shows "Graveyards learned: N total, M on this map" and the last source. With your BetterSync consent learned graveyards also go to the author. Honest limit: without a death or a spirit healer you have looked at, a map stays without graveyards – new Forever zones as well.
- **Diagnostics:** `/bmaps bossdebug` now also shows the sightings without a position, the logged rooms (and how many were matched to a room) and the BetterSync state (sending on/off, collector mode, queue, received). `/bmaps dungeon debug` shows the raw zone text, the minimap text and the number of logged rooms of the instance. The position state knows the new "room unknown (zone text not assigned to a room)"; "blocked" now reads "blocked (no zone text)".

## 1.6.3

- **Quest data from the in-game scan: 149 quests in 20 instances (17 of them via quest text)** instead of 24 quests in 7 instances. New among others: Gnomeregan (27), Blackfathom Deeps (15), Dalaran (14), Excavation Site: Wetlands (14), Ruins of Lordaeron (12), Wailing Caverns (10) and Razorfen Kraul (8).
- Quests that are assigned to an instance only through their quest text (instance or boss name in the objectives, title or description) carry a "likely" badge in the quest panel; the tooltip says "Assigned via quest text".
- The quest data comes from the German game client. With the addon language set to English the panel shows the title the game provides, otherwise the German title.

## 1.6.2

- **Instance entrance caves (13) are now cave maps.** The caves and buildings in front of the instance portals – Wailing Caverns, Deadmines, Razorfen Kraul and Razorfen Downs, Gnomeregan, Uldaman (with the two dig sites in Stonesplinter Valley), Maraudon, Blackfathom Deeps, Shadowfang Keep, Caer Darrow (Scholomance) and Onyxia's Lair – are drawn on the zone map from the game's minimap tiles like any other cave. Their name label shows "Entrance: <instance>" on a second line in the addon language. When you enter the instance the cave map disappears as before.
- Cave data rebuilt from build 70245 (`MapCaves.lua`: 299 entries instead of 286).

## 1.6.1

- **Map symbols hidden while the instance map is open.** When the instance map window opens (by itself or by hand), BetterMaps hides its flight points, map points (including instance quest givers), passage arrows, cave maps, the waypoint pin and the zone info on the world map; they come back when the window closes. Markers on the instance map itself stay. Switch on the Instances page: "Hide map symbols while the instance map is open" (on by default).
- **Boss icon size adjustable.** New slider "Boss icon size" on the Instances page (12–64, default 36). Takes effect immediately; the pulse, the drag preview and the quest markers ("!"/"?") scale along.
- **Cave diagnosis:** `/bmaps caves` now also prints the last result of the cave display (e.g. "not inside a cave", "not a zone map") and whether the map symbols are currently hidden. Nothing in the cave code changed in 1.6.0, and no link to the new instance features could be found in the code. Note: with the default setting "inside" BetterMaps shows a cave map only while you are standing in that cave yourself.

## 1.6.0

- **Instance map opens by itself.** Entering a dungeon or raid opens the instance map window once per visit (not in combat – then right after it – and not in gamepad mode); leaving the instance closes it. Both have a switch on the Instances page ("Open the instance map when entering", "Close the instance map when leaving"), on by default. After a /reload inside the same instance the window does not open again.
- **Room detection.** Inside instances the game tells addons the name of the area you are in (room of the building or named part of the terrain). BetterMaps matches it against the rooms from the game data, shows "Room: <name>" in the header and centres the interior view on that room. Honest note: the game gives addons **no player position** in dungeons and raids, so there is no exact dot – only the room.
- **Bosses are learned per room.** At a boss kill BetterMaps notes the room you are in and places the boss in the middle of that room (marked "(room-accurate)", the symbol slightly transparent); measurements are only averaged within the same room. The bosses list shows "Room: …" as a second line. Shared with the guild as before.
- **Kills are matched by encounter ID.** The boss data now carries the game's encounter IDs; kill and encounter events are matched by ID first and only then by name.
- **Quests in instances:** accepting or turning in a quest that belongs to an instance notes the quest, the quest giver and the place (outside: zone and coordinates; inside: instance and room); escort quests are recognised. Shared with the guild (only givers and places, titles come from the game). New "Quests" panel in the instance window next to bosses and loot: level, title, group/raid/dungeon badge, status (in the quest log, done, open), quest giver; a click shows objectives, rewards, money, experience, previous and follow-up quest, and buttons "Show on the map" and "Waypoint". Quest givers appear as "!" and turn-ins as "?" on the instance map. New switches on the Instances page: "Learn quests in instances", "Share quests with the guild", "Instance quest givers on the zone map". `/bmaps quests` counts what was learned (`debug`, `clear`).
- **Quest data from the game data:** title, level, objectives, rewards and follow-up quests of the instance quests are shipped with the addon (`MapQuests.lua`, read from the game's quest cache); quests the client marks as dungeon quests carry a "Dungeon" badge.
- **Zone map points for quest givers:** learned givers of instance quests outside the instance show up as points on the world map, titled "<quest> (<instance>)".
- **Copy window instead of the chat box:** Shift-clicking the map pin while no chat input is open no longer opens the chat input box; the link appears in a copy window (Ctrl+C) instead. Addon code never fills Blizzard's chat box. Shift-click with an open chat input still inserts the link as usual.
- **New data:** rooms of the instance buildings and named terrain areas of all instances (`MapInstances.lua`), encounter IDs (`MapBosses.lua`), game build 70245.
- Texts no longer promise point-exact learning of boss positions.

## 1.5.13

- **Gamepad mode: only the terrain map.** With the finer zoom from 1.5.12 the game froze in gamepad mode again (the zoom writes its steps into Blizzard's zoom table). In gamepad mode BetterMaps now shows only the terrain map on the world map; zoom, pins, zone info/caves, tooltips, "remember map view", "map follows you" and map switching stay off there for good. `/bmaps gamepad gelaende on|off` switches the terrain map in gamepad mode. In mouse mode everything works as usual.

## 1.5.12

- **Gamepad mode: terrain map and finer zoom are back.** Starting from the map quiet of 1.5.11, features return one by one. In gamepad mode the terrain map and the finer zoom are now on; pins, zone info/caves and tooltips stay off for now, "remember map view", "map follows you" and switching maps by click anyway.
- New: `/bmaps gamepad gelaende|zoom|punkte|info|tooltips on|off` switches the parts in gamepad mode one by one, `/bmaps gamepad anzeige on|off` all together; `/bmaps gamepad` shows the state.

## 1.5.11

- **Gamepad mode: map quiet.** Instead of patching single spots, BetterMaps now does nothing at all on the world map in gamepad mode: no own pins (flight points, map points, passages, waypoint pin), no cave, terrain or zone info display, no zoom/"remember map view"/"map follows you", no hover polling, no map switching. Switching into gamepad mode mid-session hides everything of its own at once. Arrow, minimap dot and sharing keep working. In mouse mode everything works as usual.
- **Own tooltip:** BetterMaps no longer writes into the game's shared tooltip (`GameTooltip`) but uses its own (`BetterMapsTooltip`). Blizzard's quest display on the map reads `GameTooltip` constantly and thereby last ran "on behalf of BetterMaps" (taint log: `QuestPOIFrame:Refresh()`).

## 1.5.10

- **Fix: freeze in gamepad mode when closing the map with the map key (M).** ESC worked since 1.5.9, M did not: toggling via the map key reads the map's display state, which BetterMaps had tainted – in gamepad mode BetterMaps switched the map via `C_Map.OpenWorldMap` when clicking passage arrows and map points, so Blizzard's opening routine ran "on behalf of BetterMaps".
- In gamepad safe mode BetterMaps no longer opens or switches the map itself; clicking a passage arrow or map point shows a chat hint instead. In gamepad mode zones are switched via the game's map.

## 1.5.9

- **Fix (cause per taint log): freeze in gamepad mode when closing the world map while the cursor was on a BetterMaps map pin.** When a frame under the cursor is hidden, the game calls its "mouse leave" script right in the middle of hiding – and the tooltip owned by the pin was hidden in the same pass. Both thereby ran inside Blizzard's protected closing of the map (`WorldMapFrame:Hide()`).
- Map pins (flight points, map points, passages, waypoint pin) no longer have `OnEnter`/`OnLeave` scripts: a hover watcher polls which pin is under the cursor and shows or hides the tooltip on the next frame. The tooltip is only placed next to the pin and is no longer owned by it.
- Test bench: permanent check extended – no BetterMaps frames with OnShow/OnHide/OnEnter/OnLeave inside the world map.

## 1.5.8

- **Fix (cause per taint log): freeze in gamepad mode when clicking through zones on the world map.** BetterMaps hooked Blizzard map functions via `hooksecurefunc` (map change, zoom/pan, zoom levels) as well as the floating marker and the click on the map pin. In the Forever client such a hook taints the rest of Blizzard's function – on a zone change the map's zoom values were written "on behalf of BetterMaps", and closing the map got `SetPreferredGamepadInteractTarget()` forbidden for the gamepad controls. Since the hooks were always active, safe mode did not help either.
- **BetterMaps no longer uses `hooksecurefunc`.** Map changes, zoom/scroll and newly created zoom levels are noticed by the independent map watcher on the next frame; the floating marker is checked in its own frame update; Shift+click on the map pin (link to chat) is detected by polling the mouse button.
- Test bench: permanent check that BetterMaps contains no `hooksecurefunc`.

## 1.5.7

- **Fix (cause per taint log): freeze in gamepad mode when closing the world map.** Two BetterMaps driver frames were children of the world map and had their own "on hide" script, and several modules hooked showing and hiding of the map. This addon code ran right inside Blizzard's protected closing of the map (`WorldMapFrame:Hide()`) – in gamepad mode `SetPreferredGamepadInteractTarget()` was then forbidden, and clicking "Ignore" froze the game.
- New: one independent map watcher (not part of the map) notices opening and closing on the next frame and notifies the modules. No BetterMaps code runs inside Blizzard's opening/closing of the map any more; gamepad detection also only polls the gamepad bar instead of hooking it.
- Test bench: new permanent check – no `HookScript` on OnShow/OnHide and no BetterMaps frames with OnShow/OnHide inside the world map.

## 1.5.6

- **Fix: the freeze in gamepad mode still happened with 1.5.5.** Gamepad mode was only detected while Blizzard's gamepad action bar was visible – but it is hidden while the world map is open, so safe mode did not apply exactly when marking. Now: once the gamepad bar has been visible in this session, safe mode stays on until the next /reload.
- **Mouse zoom back:** if the game has the gamepad bar and it was never visible in the session, you play with the mouse – safe mode no longer kicks in because of older controller signals (mouse wheel zoom, remembering the map view etc. stay active). After switching from gamepad back to mouse mode, a /reload brings the zoom back.
- `/bmaps gamepad` now shows the state of the gamepad action bar (not present / visible / seen this session / hidden).

## 1.5.5

- **Fix: freeze in gamepad mode after marking something on the map and closing the map.** The game's taint log showed the cause: BetterMaps set and super-tracked the game's map pin itself (`C_Map.SetUserWaypoint`, `C_SuperTrack.SetSuperTrackedUserWaypoint`). The game's gamepad action bar then ran under BetterMaps' identity; closing the map got `SetPreferredGamepadInteractTarget()` forbidden, the floating marker threw errors, and the "too many errors" dialog blocked itself in gamepad mode – the game froze.
- **Gamepad mode is now detected even without a connected controller** (by Blizzard's gamepad action bar). In safe mode BetterMaps no longer sets, clears or super-tracks the game's map pin itself and does not change the floating marker; arrow, minimap dot and sharing keep working, a map pin set in the game is still adopted.
- The floating marker no longer replaces any Blizzard method (the "wrap GetTargetAlpha" fallback is removed); it only hooks in via `hooksecurefunc`.

## 1.5.4

- **Gamepad safe mode now takes effect right at loading as soon as a controller is connected.** Previously it only switched on after the first gamepad signal in the session and was only remembered for the next session on a clean logout – after a crash every session started unprotected, and BetterMaps might already have changed the world map. For controller players this could lead to "blocked"/"forbidden" messages such as `SetPreferredGamepadInteractTarget()` and to freezes. A newly connected controller also switches safe mode on immediately.
- **New: `/bmaps gamepad always`** – safe mode without any detection (e.g. set it once with mouse and keyboard, then play with a controller). `/bmaps gamepad on` returns to automatic detection, `/bmaps gamepad off` turns it off. `/bmaps gamepad` now also names the number of connected controllers.
- Note: if you play with a mouse and keep a controller plugged in, you now get safe mode as well; turn it off with `/bmaps gamepad off`.

## 1.5.3

- **Fix: "insecure scripts exceeded execution limit" when many errors happen at once** – the error log runs along with every Lua error, including errors from other addons and the game. During an error flood this exceeded the game's time limit. Now at most 5 errors per second are recorded in full; anything above that is only counted and shows up in the error log as "dropped". The game's own error display still receives every error.

## 1.5.2

- **New: district names in Undercity and Ironforge** – the interior view of the two city maps now names the districts in the middle of each district, in the addon language and with a black outline: in Undercity the Trade Quarter, War Quarter, Magic Quarter, Rogues' Quarter, The Apothecarium and Royal Quarter; in Ironforge The Military Ward, The Mystic Ward, The Forlorn Cavern, Tinker Town, The Great Forge, Hall of Explorers and The High Seat. The text keeps a readable size when you zoom.
- New switch "District names in cities" on the "Map" page (on by default) and new command `/bmaps caves labels on|off`.
- Names and positions come from the game data (the building groups of each district).

## 1.5.1

- **Fixed: gamepad safe mode without a controller** – the gamepad safe mode took effect as soon as the game's gamepad support was switched on, even without a controller. Finer zoom, remembering the map view, cave zoom and "map follows you" were missing as a result. It now only takes effect when a controller is actually used; without a controller everything is back. If you had turned the switch off, you can turn it back on.
- **Zone info: larger text with a black outline** – all zone info lines are 20 % larger and outlined in black.

## 1.5.0

- **New: zone info when hovering the world map** – below the game's zone name the world map now shows the level range of the zone under the mouse (on a continent map) or of the open zone map (e.g. "Level 10–20"), below that the recommended level to enter the zone (e.g. "Recommended from level 35"; not shown in starting zones) and below that the fishing range (e.g. "Fishing: 1–75", or "Fishing: 150+" when only the minimum is known). The fishing range runs from the minimum skill needed to cast in the zone up to the skill from which no fish gets away any more. The level line is colored by your level: red below the range, yellow inside, green up to 4 levels above, gray beyond. Missing lines are simply left out.
- New switch "Zone info on the map" on the "Map" page (on by default) and new command `/bmaps zones on|off` (without value: state and number of zones with data).
- The values are a maintained table with the classic ranges, since the game itself does not provide them. Zephras Isle and the Riverglades are included, Shen'dralas shows "Level: unknown" with a recommendation from level 60; Hyjal is still missing.

## 1.4.2

- **New: level ranges at dungeon and raid entrances** – the tooltip of every dungeon and raid point on the world map now shows the level range below the type line (e.g. "Level 17–26", raids "Level 60"). The list of instances in the instance map window shows the range behind the name as well (e.g. "The Deadmines (17–26)"). The ranges are a maintained table, since the game itself does not provide them.
- **New entrance: Krol'dok Stronghold** in the Riverglades (level 40–45).
- **New entrance: Excavation Site: Wetlands** in the Wetlands (level 24–29); right-click opens its instance map.
- **New entrance: The Hall of Thanes** in Ironforge (level 13–18).

## 1.4.1

- **New: gamepad safe mode against "blocked from an action only available to the Blizzard UI" for controller players** – with an active gamepad the game switches the gamepad cursor whenever a window opens or closes; when that happens after BetterMaps has touched the world map, the game can block it and show the Disable/Ignore dialog. The new **gamepad safe mode** (switch "Gamepad safe mode" on the "Map" page, on by default, only in effect while a gamepad is active) leaves the world map to the game: the map is opened the game's own way, clicks on zone passage arrows and dungeon points open the target map through the game, and the options window is not opened by the addon while the gamepad cursor switch is pending (a chat line explains the way via Esc instead).
- In gamepad safe mode the finer zoom levels, remembering the map view, the automatic cave zoom and "map follows you" pause; `/bmaps zoom`, `/bmaps zoom debug`, `/bmaps switch` and `/bmaps caves` show that they are paused. Players without a gamepad notice no change.
- New command `/bmaps gamepad on|off` (without value: gamepad active, cursor switch pending, safe mode, availability of the game's map opener).
- **Better blocked message:** when the game blocks an action of BetterMaps, the chat line now names the blocked function and asks you to send the report from `/bmaps errors` (once per function, at most three lines per session); every error entry also records the gamepad state.

## 1.4.0

- **New: remember map view** – the game resets the world map to the default view every time it is opened and on every map change; inside caves the map zoomed in once and then jumped back to the full view after the next map change. The new switch "Remember map view" on the "Map" page (on by default, can be switched off) remembers the last zoom level and position for each map and restores them when you open the map or switch to that map again. Maps without a saved view keep the game's default view; nothing is restored during combat, and a cave zoom that is due at the same moment takes precedence. At most 150 maps are kept (the oldest are dropped).
- New commands `/bmaps zoom keep on|off`, `/bmaps zoom keep clear` (forget all saved views) and `/bmaps zoom debug` (last restore, last saved view, current view); `/bmaps zoom` also shows whether the switch is on and how many maps are saved.

## 1.3.0

- **Fix: German names with the addon set to English** – transport, dungeon entrance, instance, cave, zone passage and boss names now follow the addon language. The addon's data tables carry German and English names read from the game data; when the client and addon language match, the name from the game client wins (including hotfixes), otherwise the table name in the addon language is shown. Boss names are only available in German and English.

## 1.2.3

- **Version notice only in chat:** when a newer version of BetterMaps, GuildAtlas or BetterMessenger is seen in the guild, there is now only one chat line per addon and session; the window in the middle of the screen is gone (BetterSync library 1.0.3).

## 1.2.2

- **Fix: protected chat commands blocked** – the embedded BetterSync library re-assigned the game's `SlashCmdList` table at load, which tainted every typed chat command; protected commands such as `/pvp`, `/cast` or `/target` were then blocked with "action forbidden" until a reload. The table is no longer re-assigned; only the library's own entry is added.

## 1.2.1

- Fixed: forbidden combat log registration (client 12.x) that showed a Blizzard error in Undercity and instances; boss kills are now detected via BOSS_KILL, ENCOUNTER_END and targeting the boss corpse.
- Learning only runs in dungeons and raids, no longer in cities or caves.
- `/bmaps bossdebug` shows which kill sources fired in this session.

## 1.2.0

- New shared library BetterSync-1.0 (also in GuildAtlas and BetterMessenger; shown in GuildAtlas as AtlasSync by Atommoehre): learned boss positions, boss loot and short error summaries are sent by addon whisper to the addon author in the guild while he is online. Nothing else – no chats, no personal data.
- On the first start a window "BetterSync – Data collection" (with GuildAtlas installed: "BetterSync & AtlasSync by Atommoehre") asks once for all three addons: "Switch on" or "Switch off". Nothing is sent before the decision; not shown in combat.
- At the addon author (collector mode) positions are averaged and loot is counted like the guild sharing, so `/bmaps bossexport` contains everything collected.
- New command `/bettersync` (status, on/off, window, flush, versions, clear, collector on/off) and the switch "Send data to the addon author" on the settings page; one switch sets all three addons.
- Version notice across GuildAtlas, BetterMaps and BetterMessenger with a small window "Update available" (not in combat). The BMAPVER messages stay for older clients; the notice now appears once per version instead of once per session, whichever way it arrives.
- `/bmaps help` lists `/bettersync`.
- Hover the floating marker and click the middle mouse button to remove it. A small line "Middle button: remove" appears below the marker while the pointer is on it; left and right clicks still reach the world.

## 1.1.1

- Loot now shows inside the instance window in place of the bosses list, with
  a back button. The head shows portrait, boss name and the source of the loot
  ("loot according to the game", "seen in the guild", "shipped") and a button
  "Show on the map"; as many items as fit the column, the mouse wheel scrolls.
  Esc returns to the list first, then closes the window. The separate loot
  window is gone.
- Mouse legend below the bosses list and the loot: which click does what, full
  sentences in its tooltip; in a small window it shrinks to a "?" line.

## 1.1.0

- Instance maps: bosses now sit at fixed positions. Sources in this order:
  Blizzard's dungeon map pins (when the client provides them), positions
  learned in play, your own placements, and the positions shipped with the
  addon (rough ones are drawn half transparent and marked "~").
- Positions are learned automatically: at a boss kill (and the first time you
  target or hover over a boss) BetterMaps notes your spot on the instance map
  and averages up to 20 measurements. Learned positions are shared with the
  guild (new `GQHNOTE` message types; older versions ignore them).
- Bosses list: left-click shows the boss's loot, right-click switches to the
  boss's floor, moves the map there and lets the symbol pulse for 2 seconds.
  Without a position the chat says that it is learned at the first kill.
- Loot window next to the instance map (left-click a boss symbol or list
  entry): portrait, items with icon, quality colour and slot, item tooltip on
  hover, Shift-click puts the link into the chat, Esc closes it. Loot comes
  from Blizzard's data when available, from what was looted (green and
  better, 90 seconds after a kill, shared with the guild, marked "seen ×n")
  and from the shipped list (only entries whose name matches the game).
- New commands `/bmaps bossexport` (learned positions and loot as Lua text)
  and `/bmaps bossdebug`; Instances page: switches for learning and sharing
  and a button "Export learned data".
## 1.0.0

- First version, split off from GuildAtlas 4.10.8: all map features as a
  standalone addon – flight points with status, deeper map zoom, map follows
  you, terrain and cave maps, waypoints with arrow, floating marker, ping
  style and group sharing, map points, zone passages and instance maps with
  bosses and notes.
- Own main window with the pages Start, Map, Waypoints, Map points,
  Passages, Instances and Settings, its own minimap button, a page in the
  game menu (Options → AddOns → BetterMaps) and the commands `/bmaps` and
  `/bettermaps`.
- Takes over the map settings, the waypoint, the instance notes and boss
  positions of GuildAtlas once on the first start, and the discovered
  flight points once per character (copy; GuildAtlas keeps its own).
- Says once per account when a GuildAtlas version that still shows the map
  features itself (before 4.11.0) is loaded.
- Shared waypoints and instance notes stay compatible with GuildAtlas 4.10.x.
- Own error log (`/bmaps errors`), version line at login and a notice about
  newer versions (both can be switched off).
