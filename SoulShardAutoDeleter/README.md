# Soul Shard Auto Deleter

Warlocks: tell the addon how many Soul Shards you want to keep, and the extras are deleted automatically as you play.

## How to use
1. Nothing to set up: it keeps 20 Soul Shards out of the box.
2. To change the number: Game Menu > Options > AddOns > Soul Shard Auto Deleter (or type `/ssad`), then use the -10, -1, +1, +10 buttons (or type `/ssad cap 5`).

## How it works
Blizzard only lets an addon delete an item in response to a real key press or mouse click, one item at a time. So
every key press or click on the game world deletes one extra Soul Shard until you are down to your number. Your
keys and clicks still work normally.

## Soul Bags
Your number counts every Soul Shard you carry: your backpack, all your bags, the 5th (reagent) bag slot, and a Soul
Bag / Soul Pouch. "Keep my Soul Bag full" (on by default) takes the extras out of your normal bags only, so the Soul
Bag is never touched. Untick it to let the Soul Bag shrink to your number too.

## Options (in the settings page)
- **Keep my Soul Bag full** (on): extras come out of your normal bags only.
- **Keep as many as my Soul Bag holds** (off): your Soul Bag's size is the number (a 14-slot pouch keeps 14, a 32-slot bag 32); with no Soul Bag your own number is used.
- **Only delete while looting** (off): instead of on every key press, only while a loot window is open or right after your bags were full.
- **Only delete when my bags are full** (off): shards may fill your empty slots; one is deleted only when your normal bags have no free slot.
- **Silence the gem pick-up glint** (on) and **hide the chat message** (off).
- **Delete Cheapest Item: leave my Soul Shards out of its list** (off, shown when that addon is installed).

## Safety
- Only Soul Shards are ever deleted, and only while you carry more than your number.
- Never during combat, never while you are holding something on your cursor, and never while the mailbox, bank, vendor, trade or auction window is open.
- Items that are locked (attached to a mail or trade, mid-move) are not counted and are never deleted.
- From a stack, exactly one shard is split off and deleted per input.
- Untick the box or type `/ssad off` to pause it.

## Other classes
Not a Warlock? The addon does nothing: no frames, no events, no settings page, no memory or CPU use.

## Commands
- `/ssad` - open the settings
- `/ssad cap 5` - keep at most 5 Soul Shards
- `/ssad off` - stop deleting
- `/ssad status` - your number, how many shards you carry, which one goes next, your options, and how many were deleted (this session and in all)
- `/ssad debug` - print why a key press did not delete anything

## Changelog
- 1.1.1 - Works with Delete Cheapest Item Reloaded 1.12 again: "leave my Soul Shards out of its list" follows that add-on's new settings (it had moved its ignore list, so the checkbox did nothing), and the checkbox no longer stays gray on a fresh install. No Soul Shard is deleted while Delete Cheapest Item is asking "Delete this item?". If that add-on moves its list again it is searched for, and when it can't be found the checkbox and a chat line say so. Fixed: auto-loot add-ons could trigger a blocked delete.
- 1.1.0 - Soul Bags: shards in every bag are counted, including a Soul Pouch in the 5th (reagent) bag slot; "Keep my Soul Bag full" (on) deletes from your normal bags only. Works right after installing (keeps 20). The gem glint is silenced by default. New options: keep as many as my Soul Bag holds, only while looting, only when bags are full, and leave Soul Shards out of Delete Cheapest Item's list. Fixed: a closed mailbox or bank could keep it paused. Clicks on loot window items count as inputs. `/ssad debug`. `/ssad status` counts deletes (this session and in all).
- 1.0.1 - Safer at the mailbox: no deleting while the mail, bank, vendor, trade or auction window is open, and locked (attached) shards are ignored. Fixed: the number you typed was not saved after a reload. Fixed: stacked Soul Shards were never deleted. The glint option now silences both the pick-up and put-down gem sounds. The number is now picked with buttons instead of a typed box, so it always displays. Added /ssad status.
- 1.0.0 - First release. Includes optional "silence the pick-up glint" and "hide chat message" settings.
