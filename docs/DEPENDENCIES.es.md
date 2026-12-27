# Dependencias

*(English: [DEPENDENCIES.md](DEPENDENCIES.md))*

## Lo que traen los guiones, y en qué versión

`preparar.ps1` baja cada repositorio en ese commit exacto, y comprueba .NET por el SHA-512 que publica Microsoft.

| | Versión |
|---|---|
| [Spicywonda/castlevania-chronicles-recomp](https://github.com/Spicywonda/castlevania-chronicles-recomp), el proyecto del juego | commit `fb330c7`, que fue su versión 0.3.9, del 2026-10-10. **Sin licencia** |
| [BlackLabelHQ/RecompOne](https://github.com/BlackLabelHQ/RecompOne), el motor | commit `d81dec8`, el que pide esa versión del proyecto. MIT |
| [.NET](https://dotnet.microsoft.com/download/dotnet/10.0) | SDK 10.0.401, el que pide el proyecto. MIT |
| Las bibliotecas de .NET, de [NuGet](https://www.nuget.org) | Silk.NET 2.22 y 2.23, ImGui.NET 1.90.8.1, NVorbis 0.10.5 y StbImageSharp 2.30.15, que son las que elige el propio motor |
| [cimgui](https://github.com/cimgui/cimgui), y dentro [Dear ImGui](https://github.com/ocornut/imgui) | commits `7c16d31` y `6d948ab`, los mismos de los que salió ImGui.NET 1.90.8.1. MIT |
| SDL2 2.28.5 y Mesa 25.1.1, ya compiladas para la consola | De [worleydl/uwp-dep](https://github.com/worleydl/uwp-dep), commit `0ec87d2`. zlib y MIT; Mesa viene con zlib, y con `dxil.dll`, de Microsoft, con las condiciones de Microsoft |

⚠ **El proyecto del juego ha seguido adelante**, y ya tiene una versión 2. Esta receta se queda en la 0.3.9 porque el parche está hecho
para esa, y porque esa es la que estuvo en una consola.

El registro de los pasos de .NET avisa de que esta versión tiene una vulnerabilidad conocida, `GHSA-p3jp-9v83-76w9`. Está en el código
que descomprime Brotli, y le importa a un programa que descomprime lo que le manda un desconocido. El juego no lo usa.

## Lo que pones tú

| | |
|---|---|
| Visual Studio 2022 | Con **Desktop development with C++** y **Universal Windows Platform tools**. De ahí salen el compilador, el enlazador que usa .NET, las bibliotecas de la consola, y `makeappx` y `signtool` |
| Git | Cualquier versión reciente |
| Python | 3.8 o más nuevo. No se instala nada en él |
| PowerShell | La **5.1** que trae Windows. Las órdenes llevan `-ExecutionPolicy Bypass` porque un Windows recién puesto no ejecuta guiones |
| Tu propio disco | *Castlevania Chronicles* de PlayStation, el americano, `SLUS-01384`. El `.bin` con el que se probó mide 528.313.296 bytes y tiene este SHA-1: `fd648f98ffc11c6a4778360813ecceb475789c14` |
| Una Xbox | En **modo desarrollador**, con un perfil iniciado |
