# Castlevania Chronicles on Xbox — the UWP port

How to take the static recompilation of *Castlevania Chronicles* (PlayStation, 2001),
[Spicywonda/castlevania-chronicles-recomp](https://github.com/Spicywonda/castlevania-chronicles-recomp), and run it **on an Xbox
Series X in Developer Mode**, from your own disc.

*(Español: [README.es.md](README.es.md))* · **[Something fails?](#something-fails)**

It is not an emulator. [RecompOne](https://github.com/BlackLabelHQ/RecompOne) translates the PlayStation's code to C#, and here that
C# is compiled into a native program for the console, with .NET's NativeAOT.

**To build it and install it: [docs/INSTALL.md](docs/INSTALL.md)**, from an empty folder to the game on the console.

## How far it has been played

- **The first stage**, with a controller, on 2026-10-09. The version of that day only carried the code of that stage, and the game
  closed at the end of it.
- **The version used here carries all of them**, the eight stages and the ending. On the console it has been seen to start, find the
  disc and reach the memory card notice; the same code, built for the PC, goes on into the first stage. Nobody has confirmed what
  comes after that stage.

If you get further, [say so here](https://github.com/jajdp/castlevania-chronicles-xbox/issues/1).

## Which console this was tested on

**An Xbox Series X**, in Developer Mode. That is the only hardware anything claimed here covers.

**A Series S has never been tried — not once.** It is a different machine: less memory available to a game and a weaker GPU. This
may work on one, it may run slower, or it may not start at all; nothing here has been measured on it. If you run it on a Series S,
what you get is not what this README reports, and none of the numbers here are a promise about that console.

## What is here

| | |
|---|---|
| `tools/` | Three scripts that go from an empty folder to a signed package, with everything in the exact version this was tested with. And the ones they lean on: the one that gets your disc ready and the one that draws the plain images |
| `patches/` | What changes in RecompOne, in a single patch |
| `src/` | The way in for the console, and the project that compiles it |
| `package/` | The manifest. There is nothing to edit in it |
| `docs/` | [The step-by-step](docs/INSTALL.md), [how it works](docs/HOW-IT-WORKS.md), [the exact versions](docs/DEPENDENCIES.md) and [the package's images](docs/ASSETS.md), in English and Spanish |

## What is **not** here

No disc, no game code, no built program, no package, no artwork, no signing certificate, and none of the libraries that go in the
package: the scripts bring them from where their authors publish them. And **not a line of the game's project**, which has no
license: the scripts download it on your PC, from its own repository. See [`NOTICE.md`](NOTICE.md).

## What you need first

| | |
|---|---|
| A PC | With Windows 10 or 11, Git, Python 3 and Visual Studio 2022. [INSTALL.md](docs/INSTALL.md) says which parts of it |
| Your own disc | *Castlevania Chronicles* for PlayStation, the American version. No BIOS is needed |
| An Xbox | In Developer Mode |

## What it had to solve

These are the things that cost time. The scripts already deal with all of them:

| | Symptom | Fix |
|---|---|---|
| 1 | .NET compiles a program while it runs, and that does not do for an app of the console | NativeAOT compiles it beforehand. What compiles code on the fly, which is the mods, stays out |
| 2 | OpenGL stops being able to create anything, with memory to spare | Showing the first frames does it. The first 32 are drawn, and not shown |
| 3 | SDL refuses to start | The SDL for the console has no vibration, and the engine's library asks for it. It asks only for what there is |
| 4 | The sound is dull and crunchy | The conversion from 44.1 to 48 kHz was being left to Windows. Now SDL's own resampler does it |
| 5 | The picture tears | Vertical sync was off, because there was no settings file yet. It starts turned on |
| 6 | The notices are drawn by a library that cannot be loaded there | The one that comes ready is for the desktop. `cimgui` is built from its source |
| 7 | The game closes at the end of the first stage | The project's first version only had the code of that one. The version used here has all of them |
| 8 | Turning on a controller with the game running closes the game | SDL leaves an error behind when it opens one, although nothing is wrong, and the window took it for its own. Now it is cleared |
| 9 | The console's portal sometimes rejects the disc, 528 MB, with an error 500 | It goes in parts of 150 MB, and the game joins them the first time |

[HOW-IT-WORKS.md](docs/HOW-IT-WORKS.md) has the detail, and [how it was checked](docs/HOW-IT-WORKS.md#how-this-was-verified).

## Something fails?

**[Tell us here](https://github.com/jajdp/castlevania-chronicles-xbox/issues/new/choose)**, whether it is the game or a step of the guide.
The form asks for your version, where you play, how to repeat it and **one proof: the log, a picture or a video**. Without it we can only
guess.

- **The log**: `run.log`. Get it **before opening the game again**, because it starts over. In the console's portal, with the game closed,
  it is in **File explorer** → **LocalAppData** → the folder that starts with `CastlevaniaChronicles` → `LocalState`, and the icon under
  **Save** downloads it.
- **A picture or a video**: one from your phone is fine. The portal takes pictures too, in **Media capture** → **Capture Screenshot**.
- **Your save**, if you can, inside a `.zip`: `LocalState\carda.sav`. It spares us playing up to that point.

If it works well for you, there is a form to say so too: it is what we know least about.

## Credits and license

**Almost none of what makes this work is ours.** This repository is a recipe that glues together other people's work; without any
one of these pieces there would be no port at all.

| What it does | Who made it | License |
|---|---|---|
| **[RecompOne](https://github.com/BlackLabelHQ/RecompOne)** — translates the PlayStation's code, and does the work of the console underneath | **flaffy** | MIT |
| **[castlevania-chronicles-recomp](https://github.com/Spicywonda/castlevania-chronicles-recomp)** — the recompilation of *Castlevania Chronicles* | **Spicywonda** | none declared |
| **[.NET](https://github.com/dotnet/runtime)** — the language, and NativeAOT | **Microsoft** and the **.NET Foundation** | MIT |
| **[Silk.NET](https://github.com/dotnet/Silk.NET)** — how the engine talks to the window, the controller and OpenGL | the **Silk.NET** contributors | MIT |
| **[ImGui.NET](https://github.com/ImGuiNET/ImGui.NET)**, **[cimgui](https://github.com/cimgui/cimgui)** and **[Dear ImGui](https://github.com/ocornut/imgui)** — the notices and the frame counter | **Eric Mellino**; **Stephan Dilly**; **Omar Cornut** | MIT, all three |
| **[NVorbis](https://github.com/NVorbis/NVorbis)** and **[StbImageSharp](https://github.com/StbSharp/StbImageSharp)** — read sounds and images | **Andrew Ward**; the **StbSharp** contributors, from **Sean Barrett**'s stb | MIT; public domain or MIT |
| The fonts of the notices: **[Noto Sans and Noto Sans CJK](https://github.com/notofonts)**, and **[Font Awesome Free](https://fontawesome.com)** | **Google** and **Adobe**; **Fonticons** | SIL Open Font License 1.1 |
| The font that stands for the PlayStation's own, from **[Shinonome](http://openlab.ring.gr.jp/efont/)** | **Yasuyuki Furukawa** and **/efont/** | public domain |
| **[SDL](https://github.com/libsdl-org/SDL)** — window, controller and sound on the console | **Sam Lantinga** and the SDL contributors; built for the console by **Daniel Worley**, in [uwp-dep](https://github.com/worleydl/uwp-dep) | zlib |
| **[Mesa](https://mesa3d.org)** — the OpenGL of the console, in the same uwp-dep. It carries **[zlib](https://zlib.net)**, and Microsoft's `dxil.dll` | the **Mesa** contributors; for UWP, **[aerisarn](https://github.com/aerisarn/mesa-uwp)**. zlib, **Jean-loup Gailly** and **Mark Adler** | MIT; zlib; and Microsoft's own terms |

**The entry for the console, the scripts and this documentation** are by **Recompilaciones**, under the [MIT License](LICENSE).

Neither RecompOne nor the game's project has anything to do with this port, and they do not support it. If something fails here, tell
it [here](#something-fails), and not to them.

*Castlevania Chronicles* is © Konami. This project is not affiliated with Konami, with Microsoft or with the authors of the projects
above, and it distributes nothing that belongs to them — see [`NOTICE.md`](NOTICE.md). Rights holders can write to
**jajdpmail@gmail.com**.
