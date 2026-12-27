# How it works

*(Español: [HOW-IT-WORKS.es.md](HOW-IT-WORKS.es.md))*

## The path, script by script

| Script | What it does |
|---|---|
| `preparar.ps1` | Fetches the game's project and the engine, each at one commit. Applies to the engine the project's own patches, and then `patches/01-recompone-uwp.patch`. Brings .NET, cimgui's source, and SDL2 and Mesa already built for the console |
| `compilar.ps1` | Checks your disc and splits it (`disco.py`). Builds RecompOne's translator, runs it on your disc and compiles what comes out. And builds cimgui |
| `empaquetar.ps1` | Puts your certificate's name and the version in the manifest, draws the images that are missing (`mosaicos.py`), and packs and signs |

What they share is in `comun.ps1`: where each thing goes, how Visual Studio is found, and how each step leaves its log.

## A PlayStation game that is C#

RecompOne does not emulate the processor of the PlayStation. It reads the game's code off your disc and writes it again in C#: 486,000
lines, in 12 pieces, which is how the game has it. The disc carries one part that is always there and eleven that take turns in the
same place: the start, each of the eight stages, what goes after the first one, and the ending.

**A piece that has not been translated cannot run**, and that is why the first version of this port closed at the end of the first
stage: back then the project only had the start and that stage. The version used here has the eleven.

Before compiling it, the project touches that code up with four small programs of its own: for the edges of its widescreen, for one of
its cheats, for a pause that was too long when the sounds change, and for the extras — the gallery, the interview and the films. On
the PC its own build runs them; here `compilar.ps1` does.

## Compiling it beforehand

A .NET program is usually compiled while it runs, on the machine that runs it. That does not do for an app of the console, so
**NativeAOT** compiles everything on the PC and what comes out is one native program, of 58 MB. It has two consequences:

- **The mods stay out.** RecompOne compiles them and hooks them into the game as it runs, which is just what there is not here. The
  patch leaves that part empty.
- **The settings.** The part of .NET that reads and writes JSON looks at the program itself to know what to do, and some of that
  has no native code. For the settings, that information is generated while compiling (`RecompOneJson.cs`).

It is linked by Visual Studio, and that is why it has to be there although nearly all of this is C#.

## What changes in RecompOne

One patch, over nine of its files, and two new ones. What only makes sense on the console is behind `RECOMPONE_UWP`, so the engine
still builds for the PC.

### The first frames are not shown

The console has no OpenGL: Mesa gives it, on top of Direct3D 12. **Showing the first frames leaves that OpenGL unable to create
anything more**: from then on, everything answers `GL_OUT_OF_MEMORY`, with memory to spare. The first 32 are drawn and not shown,
half a second, and it does not happen. *Why*, inside Mesa, is not known.

### The sound

The PlayStation gives 44,100 samples per second and the console plays 48,000. If SDL is asked for 44,100, it leaves the conversion to
Windows, which does it the cheap way, and the game sounds dull and crunchy. Now it opens the console's sound at its own speed, and
converts with SDL's own resampler. It keeps some 50 ms ready, and every 10 seconds it writes in `run.log` how low that got.

### The rest

- **The window** is SDL's, because the library the engine uses on the PC does not exist on the console. SDL refuses to start if it is
  asked for vibration, which there it does not have, and that is what the engine's library asks for: now it asks only for what
  there is.
- **The controller**: SDL gives the news of controllers coming and going, and the window keeps them all. They are counted instead.
  And every time SDL opens one it leaves an error behind, although nothing is wrong. The window took it for its own, and **turning on
  a controller with the game running closed the game**. Now it is cleared.
- **The menu bar** needs a mouse, so it is hidden. The frame counter lived in it: now it is drawn on its own, and the right stick
  turns it on and off.
- **The dialogs for choosing files** are taken out, because the console has none.

## What this repository adds

- **`src/XboxProgram.cs`**, the way in. On the console a program does not start as on the PC: the system creates the window and hands
  it over. SDL does that dance, and then the game runs inside it. It also tells SDL not to let the **B** button through, because on
  the console that is “back”, and it closed the game. It moves the game to the app's own folder, the only place where it may write;
  it joins the disc, if it is in parts; it starts with vertical sync on; and it leaves in `run.log` everything the game says.
- **The project that compiles it**, `src/CastlevaniaChronicles.Xbox.csproj`. With `-p:XboxUwp=false` it gives the same program for the
  PC, to look for a fault without the console.
- **`tools/`** and **`package/`**: the scripts and the manifest.

## Two things in the package that matter

**cimgui, built here.** It draws the notices and the frame counter. The one that comes ready, inside ImGui.NET, uses parts of Windows
that the console does not have, and there it does not load. It is built from the same source, without those parts.

**Microsoft's C++ libraries, outside.** They go as a dependency, `Microsoft.VCLibs.x64.14.00.appx`. With their DLLs inside, the
package installs and then does not open: `0x8027025B`.

## The disc in parts

The `.bin` takes 528 MB. The console's portal sometimes takes a file that big and sometimes answers with an error 500, without saying
why. In parts of 150 MB it takes them. `disco.py` makes them, and gives them the names the game looks for; the game joins them the
first time it finds them, and deletes them only if the sizes add up.

## What it does not do

- **It does not survive going out to Home.** In Developer Mode the console closes the app, and coming back starts it over.
- **There is no way to reach the project's menus**, where its cheats and the settings are: they hang from the menu bar.
- **The widescreen is turned off, on purpose.** It is the project's, experimental, and only for the first stage. It adds 43 pixels on
  each side, and there one sees what the game never meant to show. [INSTALL.md](INSTALL.md#8-play) says how to try it.
- **How fast it runs on the console has not been written down.** The right stick shows it.

## How this was verified

On 2026-12-27, steps 2, 3 and 5 of [INSTALL.md](INSTALL.md) were followed from an empty folder, with the commands on that page and in
a window that only knew Windows, Git, Python and Visual Studio:

- **Downloading, building, packaging and signing.** It took a little over 4 minutes, on a 24-thread PC. Running `preparar.ps1` again changes nothing,
  and translating the disc again gives the same C#.
- **What goes in the package.** SDL2 and the four Mesa libraries are, byte for byte, the ones in the last package that was tried on
  the console. The game's C# is the same too, except for six lines: the touch-ups of the project that were missing there.
- **The game, running on the PC.** The same code, built with `-p:XboxUwp=false` and played by a program that pressed the buttons of a
  virtual controller. It joined the four parts of the disc, went through the memory card notice, the opening film, the title and the
  menus, and got to the first screen of the first stage, with the character on it. The sound was never left without anything to play.
- **Controllers coming and going.** On the PC, with the game running: a second one is turned on, the first is turned off and on again,
  and the second is turned off. Without the fix, the first of those things closed the game.

**The package made that day has not been installed on a console.** What has been there are two earlier ones: the one the first stage
was played with, on 2026-10-09, which only carried that stage; and, on 2026-10-10, one with the version of the game used here, which
started, found the disc and reached the memory card notice.
