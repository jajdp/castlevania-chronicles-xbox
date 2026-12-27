# tools/

*(Español: [README.es.md](README.es.md))*

Run them in this order, as [`../docs/INSTALL.md`](../docs/INSTALL.md) says:

| | |
|---|---|
| `preparar.ps1` | Downloads the game's project, the engine and what they are built with, and applies the patches |
| `compilar.ps1 -Disco <your disc>` | Takes the game's code from your disc and builds it, and leaves the disc in parts. It always builds everything, in some three minutes |
| `empaquetar.ps1 -Version 1.0.0.0` | Packages it and signs it with your certificate |

These are the ones they use, and they are not run on their own:

| | |
|---|---|
| `comun.ps1` | What the other three share |
| `disco.py` | Checks that your disc is the one the game needs, and splits it |
| `mosaicos.py` | Draws the images that are missing from the package |

There is no path to edit: everything goes in the folder that contains this repository. Each step leaves everything it says in
`registros\`, next to it. Their messages are in Spanish, and [INSTALL.md](../docs/INSTALL.md#when-it-goes-wrong) explains the ones
that ask you for something.

`-Version` has to go up with every package. The console will not replace an installed package with another one carrying the same
version, and the failure looks like the new build is broken.
