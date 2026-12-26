# Master of None

A 3/4 top-down pixel art narrative game, built in Godot 4, about a child who does not speak, the house by a lake he grows up in, and the years he spends learning trades he will never be allowed to master.

![The shore at night, with one window lit, and the title of the game](docs/media/title.png)

Chapter zero, *Still Water*, plays from the title screen to its end, as a boy or a girl. Chapters one and two come next and are not built yet.

## Content warning

This game deals with sustained emotional abuse of a child by his parents, the death of animals, and, in a later chapter, a subplot involving drug delivery that puts a minor in danger. All of it is handled off screen or at a distance: there is no on-screen violence, no depicted animal death, and no depiction of drug use. Scenes that touch these subjects use silhouette, sound at a distance, and hard cuts rather than showing the event itself. If any of this would be difficult for you, please take care. If it sounds like the kind of thing you'd want handled with care rather than avoided, that's the intent.

Chapter zero holds the first two. It says so before it starts and asks again before its two hardest scenes. Either can be skipped, there or from the pause menu, and whoever skips one reads in a line or two what happened.

---

## For players

### What it is

Master of None follows a teenager, called Jack regardless of whether the player picks the boy or the girl, who grows up in a small, quiet, unhappy household by a lake. He does not speak for the first nine years of his life, not because he cannot, but because his house never gave him a reason that felt safe (selective mutism). At sixteen he leaves, and walks into a town he has never seen.

What follows is not a rescue story. Jack finds someone willing to teach him a trade, and the game becomes about the specific, unglamorous work of learning to be useful: carpentry, a paper route, keeping a cat fed, reading a ledger. There is no combat, no game over, and no boss fight standing between Jack and anything he wants. The obstacles are structural: money, time, and the fact that a sixteen-year-old with no paperwork is, in the eyes of every institution he meets, functionally invisible. Debt and hardship close doors in this game. They never end it.

The tone sits somewhere between Stardew Valley's readability and Night in the Woods' willingness to sit with something sad without resolving it.

### Chapter zero

Twenty-five short scenes, from nine to sixteen. Most of them ask for one small thing and say so on the screen: water the tins on the sill, mend a toy, keep still until somebody comes closer, draw the road on a map. Very little is said out loud, because Jack does not. Nobody can lose, run out of time, or get stuck.

It is short. The player from the tests, who reads nothing and never stops to look around, takes twelve to thirteen minutes from the title to the end. A person takes longer, how much longer nobody has measured yet.

| | |
|---|---|
| ![A house drawn in cross-section at night, lit by one lamp](docs/media/house.png) | ![Sunlight falling through the boards of an old warehouse](docs/media/warehouse.png) |
| ![A workbench with a toy in pieces](docs/media/bench.png) | ![A page with four small pictures of one year](docs/media/thirteen.png) |

### Controls

| | keyboard | controller | mouse or finger |
|---|---|---|---|
| walk | arrows, or W A S D | left stick or d-pad | on the floor, where to go |
| do, say, go on | space, E or enter | the lower one of the four | on the thing itself, and stay on it where the screen says hold |
| look at the map, once there is one | M | back, share or minus | in the pause menu |
| pause | escape | start, options or plus | the two bars at the top right |

Any one of the three is enough for the whole chapter, the names that have to be typed included. The tests play it with each of them, but nobody has held a real controller or a real phone to it yet. The keys and buttons can be changed in the settings. The rest of what is in there:

- larger text, faster text, and a plain font in place of the pixel one
- captions for the sounds that matter, on from the start
- less movement on the screen, and one press in place of holding a key
- volume for everything, for music and for sounds
- whether to ask before the hard scenes

Nothing on the screen flashes more than three times a second, measured over one whole playthrough.

There are three saves. The game writes one before every scene, so leaving costs a scene at most. They are plain JSON, and one that was changed by hand still loads as long as it makes sense. They lie in `%APPDATA%\Godot\app_userdata\Master of None` on Windows, in `~/.local/share/godot/app_userdata/Master of None` on Linux, and with the data of the page in a browser.

### Getting it

There is no release yet. Every push to this repository that passes its tests leaves a build for Windows, one for Linux and one for the browser at the bottom of its page under [Actions](../../actions/workflows/tests.yml). GitHub gives them to anybody who is signed in, for ninety days.

- **Windows**: unpack it and start `master-of-none.exe`. The builds are not signed, so Windows says first that it does not know this program. *More info* shows the button that starts it anyway.
- **Linux**: unpack it, `chmod +x master-of-none.x86_64`, and start that.
- **Browser**: it has to come from a web server, see [below](#putting-it-on-a-page).

The game opens in a window that fits the desktop, small ones too, and the settings make it fill the screen. It needs OpenGL 3.3, which nearly every computer of the last ten years has.

Or it runs from source, with the [steps](#setup) at the end of this page.

### Scope

Chapters 0, 1 and 2 are being built as a complete, standalone game with a real beginning and end. Chapters 3 through 5 are outlined and are not being built, stubbed, or scaffolded until the first three chapters ship.

---

## For developers

### Tech

| | |
|---|---|
| Engine | Godot 4.7.2, stable channel, pinned |
| Language | GDScript, statically typed throughout |
| Dialogue and save data | Plain JSON, parsed with Godot's built-in `JSON` class |
| Version control | Git, with Git LFS for binary art and audio |

The game ships with no third-party runtime dependencies: no plugins, no C#, no external dialogue engine. This is a deliberate choice. A public repository is something a reader has to evaluate, and a project with zero third-party runtime code is one fewer thing to trust blindly.

### How the chapter is put together

`src/stage/chapter.gd` lists the scenes in order. Each is one short script in `src/beats/` that reads from top to bottom: enter a room, ask for something, wait until it is done, say a line. The game is saved before each of them, and each sets its room up from the save alone, so any of them can be the first thing somebody sees after a break.

Rooms are ordinary Godot scenes in `src/rooms/`, with marked spots where something can be done. Lines are JSON in `data/dialogue/`, in the format described in [docs/DIALOGUE_FORMAT.md](docs/DIALOGUE_FORMAT.md). Which numbers are settled and which are still open is in [docs/SYSTEMS.md](docs/SYSTEMS.md).

The world is drawn at 480x270 into a viewport of its own, and a last shader turns every pixel into one of 44 colours. Lamps, weather and dusk can mix whatever they like and still come out in the palette.

```
src/
  stage/      what tells the chapter: beats, rooms, walking, prompts, animals
  beats/      the scenes, one script each
  rooms/      the house, the shore, the warehouse, the road
  closeups/   what fills the screen: a workbench, a plate, a page for a year
  ui/         title, menus, lettering, dialogue
  systems/    trades, days, upkeep, letters
  world/      water, rain, wires, and the palette shader
  autoload/   the run, the saves, the settings, the sound
data/         dialogue, the cast, trades, letters, the list of sounds
tools/        the scripts that make the pictures and the sounds
tests/        everything below
```

### Pictures and sounds

All pictures and sounds of chapter zero come out of scripts in `tools/`, so a change to a room is a change in code. Nothing is recorded or licensed from elsewhere.

```
godot --headless --path . -s res://tools/art/draw.gd -- house warehouse
godot --headless --path . -s res://tools/audio/make.gd -- rain
```

Without a name at the end they make everything.

### Tests

```
GODOT=/path/to/godot tests/run.sh
```

The same script runs on every push: a linter for every line a player can read, checks for saves, settings, sounds and text, and seven playthroughs of the whole chapter, from the title screen to the end.

Whoever plays in those knows nothing about any scene. It reads the prompts on the screen, walks to where they are and presses what they ask for, so a scene that forgets to say what it wants fails. One run plays as the boy. One plays as the girl, and in every scene goes back to the title and continues from the save. One presses everything at random for a while before each scene. One skips whatever can be skipped. One has a finger and no keys, and puts it down anywhere at random first. One has only a controller, with a stick that never keeps quite still. One is curious, looks into the far end of every room, and also does whatever nobody has to do.

### Building it

With the export templates of 4.7.2 installed:

```
GODOT=/path/to/godot tools/build.sh
```

This makes the versions for Windows, Linux and the browser in `builds/`. The same happens on GitHub once all tests have passed. The version for Linux is started there as well, and the run fails when its title does not come up.

### Putting it on a page

The browser version is a folder of plain files which any web server can hand out as they are, without special headers. Opening `index.html` from the disk does not work, `python -m http.server` in that folder does. For GitHub Pages, put the files on a branch of their own, for example `gh-pages`, and pick that branch in the settings of the repository, under Pages, as the one to deploy from.

### Setup

Two things are needed: Godot 4.7.2, stable channel (the exact version this project is pinned to), and Git LFS. The art and audio in this repository are stored through Git LFS, so a plain clone without it leaves you with small placeholder text files instead of the real pictures and sounds.

**macOS**

```
brew install --cask godot
brew install git-lfs
git lfs install
```

Or download the app from [godotengine.org/download](https://godotengine.org/download) and drop it into Applications.

**Windows**

Download the standalone `.exe` from [godotengine.org/download](https://godotengine.org/download). There is no installer, it is one portable file. Put it somewhere permanent, for example `C:\Godot\Godot.exe`, and add that folder to your PATH so the `godot` command works from any terminal. If you use winget instead, `winget install GodotEngine.GodotEngine` does the same thing.

Install [Git for Windows](https://git-scm.com/download/win) if it isn't already on your machine, then Git LFS from [git-lfs.com](https://git-lfs.com), and turn it on with `git lfs install`.

**Then, on either**

```
git clone <repository-url>
cd master-of-none
godot --headless --path . --import
godot --path .
```

The third line is needed once, so that the engine reads all pictures and sounds. The last one plays the game. `godot --editor --path .` opens it in the editor instead.

### Licence

None has been chosen yet.
