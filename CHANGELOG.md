# Changelog

All notable changes to this repository. Dates are `YYYY-MM-DD`.

The versions here are **the repository's**, not the package's. The package's is whatever you pass to
`tools\empaquetar.ps1 -Version`, and it has to go up with every package you install.

## 1.1.1 — 2027-01-02

Only the documentation changes. Coming from 1.1.0, there is nothing to do.

### Added

- **Where to tell us that something fails.** The README has a section for it, **Something fails?**, with the link to the form, which file
  the log is and where to get it. The form asks for what it takes to find a fault: the version, where it happens, how to repeat it and one
  proof.

## 1.1.0 — 2026-12-27

### Fixed

- **The instructions could not be followed, and now they can.** The build script asked for things that the guide did not name, and
  took others from folders that only existed on the PC where it was written. [docs/INSTALL.md](docs/INSTALL.md) is new: from an
  empty folder to the game on the console. Everything that happens on the PC — downloading, building, packaging and signing — was
  done that way, with the commands on that page, before publishing it. The package that came out has not been installed on a console.
- **Turning on a controller with the game running closed the game**: a second one, or the first one if it had gone off by itself. SDL
  leaves an error behind every time it opens a controller, although nothing is wrong, and the window took it for its own. It was
  found on the PC, with the same code. On the console it was never seen: there the controller was on from the start.
- **The game's code was compiled without three of the four touch-ups that its project makes to it.** They are for the illustrations,
  the interview and the films of the extras, for a pause when the sounds change, and for one of the project's cheats.
- **`NOTICE.md` said that the patch did not quote a single line of the game's project, which has no license, and it quoted ten.**
  They were context, in `Audio.cs`. The patch is written again so that all it quotes is RecompOne's, and that has been measured line
  by line.
- **It asked for a BIOS.** None is needed: RecompOne does that part itself.
- It asked for “.NET 8 or newer”. It is .NET 10, and now it is downloaded, in the exact version.
- It did not say what the disc has to be called, nor where it goes. The script that splits it now gives it the right name, and checks
  first that it is the American version.
- It did not say where the saves are, that uninstalling the game takes them away, or that the right stick shows the frames per
  second.
- The images page said that the artwork belongs to Nintendo. It is Konami's.
- RecompOne's license was left as “see the project”. It is MIT, by flaffy. And the credits left out most of what goes in the package:
  .NET, Silk.NET, ImGui.NET, cimgui, Dear ImGui, NVorbis, StbImageSharp, the fonts and zlib.

### Added

- `tools/preparar.ps1`, `tools/compilar.ps1` and `tools/empaquetar.ps1`. No path to edit: everything goes in the folder that contains
  the repository. They say which part of Visual Studio is missing, and leave a log of each step. Nothing is left outside that folder,
  not even .NET's libraries.
- Everything that is downloaded is fixed: the five repositories by their commit, and .NET by its SHA-512.
- `tools/mosaicos.py` draws plain images for the package. Before, it could not be made without supplying your own.

### Changed

- The patch has its comments in English, and no longer carries the code for recording the sound to a file, which was there to find a
  fault.
- The package's name is the game's, and there is nothing to edit in the manifest. If you had one made with this recipe, the new one
  is a different app: download your saves from the old one and upload them to the new one.

### Removed

- `tools/construir-uwp.ps1`, `tools/empaquetar-uwp.ps1`, `tools/partir_disco.py` and `package/Assets/`, replaced by the above.

## 1.0.3 — 2026-11-03

### Changed

- **This repository no longer explains itself by pointing at other repositories of this
  catalogue.** Comments and documentation introduced a decision, a trap or a default as "the same
  as in such-and-such other port of ours" — which asked anyone who came here for this game to go
  and read about a different one first. Each of those comparisons carried a fact that reads better
  stated outright, so that is what is written now.

  What is still cited is everything that is **not** ours: the upstream project, the third-party
  forks the recipe is built on, and the files taken from them under their own license.

- **The two build tools work again.** An earlier automatic substitution had left the placeholder
  `<tree>` as the *value* of nine parameters and variables, `$dotnet` and `$env:DOTNET_ROOT` among
  them. `construir-uwp.ps1` now takes `-Raiz` and an optional `-Dotnet` (defaulting to
  `<Raiz>\dotnet`), and `empaquetar-uwp.ps1` requires `-Exe`, `-UwpDep` and `-Cimgui`, derives
  `-Layouts` from the repository, and says which one is missing.
- `partir_disco.py` had a comment half in English and half in Spanish, from the same substitution.

## 1.0.2 — 2026-10-20

### Changed

- **The README now says which console this was tested on, and which one it was not.** Everything here
  was built and measured on an **Xbox Series X** in Developer Mode; a **Series S has never been tried**,
  so nothing here says anything about one. The wording used to say "Xbox Series", which reads as if it
  covered both, and it does not.

## 1.0.1 — 2026-10-16

### Fixed

- **`LICENSE`: the explanatory block named the wrong project.** Everything after the MIT text had
  been copied from another repository in this catalogue and never adapted: it said this was a
  derivative of a different project altogether, denied granting rights in a game that is not this
  one, quoted "the 57 lines of the upstream project", and listed folders this repository does not
  have. The MIT grant itself was correct all along, and `NOTICE.md` always had the right figures.
  The block now names BlackLabelHQ/RecompOne (MIT) and the game project, which has no license and
  Castlevania Chronicles, and points at `NOTICE.md` for the measurements instead of repeating a
  number.

## 1.0.0 — 2026-10-14

First release. The package built this way has been on two Xbox Series X consoles since 2026-10-02.

### Included

- `patches/01-recompone-uwp.patch`: 468 added lines over RecompOne.Runtime — the UWP host window,
  the SDL2 audio and input paths, and a JSON reader that survives NativeAOT.
- `src/`: the Xbox host (`XboxProgram.cs`), the NativeAOT project file and its build properties.
- `tools/`: `construir-uwp.ps1`, `empaquetar-uwp.ps1` and `partir_disco.py`, which splits the disc
  image so the Device Portal will accept it.
- `package/Package.appxmanifest` with `CHANGE-ME` identity, and documentation in English and
  Spanish.

### Verified before release

On a clone of the tree the game project prepares: the patch **applies clean** and the result is
**22 of 22 files identical, byte for byte**, to the tree the shipped package was built from.

⚠ The patch does **not** apply to a clean clone of RecompOne — it goes on top of the C# files the
game project adds. `docs/INSTALL.md` has the order, and getting it wrong is what makes git report a
broken patch.
