# Dependencies

*(Español: [DEPENDENCIES.es.md](DEPENDENCIES.es.md))*

## What the scripts bring, and in which version

`preparar.ps1` fetches each repository at that exact commit, and checks .NET by the SHA-512 that Microsoft publishes for it.

| | Version |
|---|---|
| [Spicywonda/castlevania-chronicles-recomp](https://github.com/Spicywonda/castlevania-chronicles-recomp), the game's project | commit `fb330c7`, which was its version 0.3.9, of 2026-10-10. **No license** |
| [BlackLabelHQ/RecompOne](https://github.com/BlackLabelHQ/RecompOne), the engine | commit `d81dec8`, the one that version of the project asks for. MIT |
| [.NET](https://dotnet.microsoft.com/download/dotnet/10.0) | SDK 10.0.401, the one the project asks for. MIT |
| The .NET libraries, from [NuGet](https://www.nuget.org) | Silk.NET 2.22 and 2.23, ImGui.NET 1.90.8.1, NVorbis 0.10.5 and StbImageSharp 2.30.15, which are the engine's own choices |
| [cimgui](https://github.com/cimgui/cimgui), and [Dear ImGui](https://github.com/ocornut/imgui) inside it | commits `7c16d31` and `6d948ab`, the ones ImGui.NET 1.90.8.1 was made from. MIT |
| SDL2 2.28.5 and Mesa 25.1.1, already built for the console | From [worleydl/uwp-dep](https://github.com/worleydl/uwp-dep), commit `0ec87d2`. zlib and MIT; Mesa comes with zlib, and with Microsoft's `dxil.dll`, under Microsoft's terms |

⚠ **The game's project has moved on**, and it now has a version 2. This recipe stays at 0.3.9 because the patch is made for that one,
and because that is the one that was on a console.

The log of the .NET steps warns that this version has a known vulnerability, `GHSA-p3jp-9v83-76w9`. It is in the code that unpacks
Brotli, and it matters to a program that unpacks what a stranger sends it. The game does not use it.

## What you put

| | |
|---|---|
| Visual Studio 2022 | With **Desktop development with C++** and **Universal Windows Platform tools**. From it come the compiler, the linker that .NET uses, the console's libraries, and `makeappx` and `signtool` |
| Git | Any recent version |
| Python | 3.8 or newer. Nothing is installed in it |
| PowerShell | The **5.1** that Windows ships. The commands carry `-ExecutionPolicy Bypass` because a Windows as it comes does not run scripts |
| Your own disc | *Castlevania Chronicles* for PlayStation, American, `SLUS-01384`. The `.bin` it was tested with takes 528,313,296 bytes, and has this SHA-1: `fd648f98ffc11c6a4778360813ecceb475789c14` |
| An Xbox | In **Developer Mode**, with a user signed in |
