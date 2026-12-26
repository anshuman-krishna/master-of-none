# Systems

What the parts behind the scenes do, and which of their numbers are settled. **Locked** means it has been decided. **Open** means it works and is tested, but nobody has balanced it by playing.

Chapter zero uses very little of this on purpose: one trade gets better by one, and two days pass. The rest is small and waits for the chapters that need it.

## Upkeep

Food and water go down by the day. Running low makes somebody slow. It is never a health bar: at zero they collapse, wake up in a clinic, and the bill comes in the post.

| `src/systems/upkeep/upkeep_system.gd` | value | |
|---|---|---|
| food, water lost in a day | 18, 24 | open |
| running low starts at | 30 | open |
| slowest somebody gets, at zero | half speed | open |
| food and water after a collapse | 45 | open |
| days until the bill comes | 11 | locked |

## Trades

Ten of them, in `data/trades/trades.json`: carpentry, joinery, wiring, plumbing, cooking, bookkeeping, negotiation, cycling, fishing, repair. That list is locked. So is the rule that every one of them stops somewhere between 70 and 85 and says "mastery: requires certification" from the first day. Which one stops where inside that band is open.

## Letters

Eight envelopes, in `data/letters/letters.json`, each for one kind of sender. Exactly one is good news. A letter can arrive now or on a later day, and stays sealed until somebody opens it. Nobody gets one in chapter zero.

## Days

`CalendarSystem.advance_day()` is the only thing that moves a day on. Upkeep and the post both go by days, and going through one place keeps them in step.

## The map

A sheet of paper that is drawn on. In chapter zero the player draws the road, `GameState.road` keeps the line, and from then on it can be looked at from the pause menu or with its own key.

Locked: one corner of it stays folded until chapter five.

## Saves

Three slots of readable JSON in `user://saves`, written before every scene. They are meant to be opened: a name, a number or the scene to go on from can be changed in any text editor.

A save is written beside the old one, read back, and only then swapped in, so a crash or a power cut at any step leaves one whole file, and the one before it stays as a second chance. What is in a file has to describe a run that could have happened: known fields, known trades and letters, numbers in range, names that could have been typed. A file that fails is set aside, never overwritten, and the title screen says that the slot is damaged. One from a newer version is left alone.

## Settings

`user://settings.json`, apart from the saves, so starting over never loses a player's keys or comfort options. A value that is missing, of the wrong type or out of range falls back to its default by itself.

Text speed starts at the written pace of about 30 characters a second and can only go up from there. That floor is locked.

## Drawn ahead

Four drawings for the chapters that come next. **Locked** in them: shapes, heights, colours and posture. The pixels are not.

| | |
|---|---|
| ![A carpentry shop with a stove and a wall of tools](reference/fen-shop.png) | The carpentry shop. The tool wall is half empty on purpose: the missing tools are the ones in somebody's hands. |
| ![A small room under a staircase with a crate and a mat](reference/under-stair-0.png) | The room under the stairs, before anything is in it. It gets furnished one small piece at a time and never gets any bigger. |
| ![A wooden toolbox, open and closed](reference/toolbox-open.png) | The toolbox. Old and well kept, not broken. It carries the crafting system for the rest of the game. |
| ![A soft purple edge around a dark picture](reference/memory-frame.png) | The frame around a memory. A soft, cloudy edge rather than a hard cut. |
