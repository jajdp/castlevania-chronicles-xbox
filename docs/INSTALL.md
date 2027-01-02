# Building and installing it

*(Español: [INSTALL.es.md](INSTALL.es.md))*

From an empty folder to the game on the console. Steps 2, 3 and 5 were followed that way, with the commands on this page, before
publishing it. On a 24-thread PC with a fast connection they take about 5 minutes. The package made that day has not been installed
on a console: [what was checked, and what was not](HOW-IT-WORKS.md#how-this-was-verified).

## 1. What the PC needs

| | |
|---|---|
| **Windows** | 10 or 11, 64-bit, with 16 GB of memory, and some 4 GB free on the drive you build on |
| **[Git](https://git-scm.com/downloads/win)** | Any recent version |
| **[Python](https://www.python.org/downloads/windows/)** | 3.8 or newer |
| **[Visual Studio 2022](https://visualstudio.microsoft.com/vs/older-downloads/)** | Community is enough, and free. In its installer: the **Desktop development with C++** workload, and under **Individual components**, **Universal Windows Platform tools** (`Microsoft.VisualStudio.ComponentGroup.UWP.Support`), which its search box finds by name |
| **Your own disc** | *Castlevania Chronicles* for PlayStation, the American version (`SLUS-01384`), as a `.cue` file with its `.bin` next to it. No BIOS is needed |

If something is missing, the scripts stop at once and say what. .NET does not have to be installed: step 2 brings it, and keeps it in
its own folder.

**Every command on this page goes in the same place:**

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. From the folder made for this, `C:\castlevania`.

## 2. Download everything

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. These lines make the folder, `C:\castlevania`, and go into it.

```powershell
mkdir C:\castlevania
cd C:\castlevania
git clone https://github.com/jajdp/castlevania-chronicles-xbox
powershell -ExecutionPolicy Bypass -File castlevania-chronicles-xbox\tools\preparar.ps1
```

The folder can be another one, as long as its path is short and **has no spaces**.

`preparar.ps1` brings the game's project, the engine it runs on, .NET and the libraries for the console, and applies the patches.
Nothing of the game itself: that part is yours. It downloads some 520 MB, and with a fast connection it takes two minutes.

**It worked if** it ends with a green line, `todo listo en C:\castlevania`. If it is cut halfway, run it again: what is already there
is left alone.

## 3. Build the game, from your disc

The game's own code is not in any of those projects: it is read from your disc and translated here, on your PC. Put the path of
**your** disc in the line:

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. From `C:\castlevania` (type `cd C:\castlevania` first).

```powershell
powershell -ExecutionPolicy Bypass -File castlevania-chronicles-xbox\tools\compilar.ps1 -Disco 'D:\discs\Castlevania Chronicles (USA).cue'
```

Some three minutes, almost all of them in `compilar-4-juego`. It runs at low priority, so the PC stays usable. Your disc is only
read.

**It worked if** it ends with `listo: C:\castlevania\game\salida\CastlevaniaChronicles.exe`, some 58 MB, and says where it has left
your disc in parts, which is how step 7 needs it.

## 4. The certificate

A console only installs signed packages, and the signature is yours. **Once and never again**, create a certificate:

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. From any folder.

```powershell
New-SelfSignedCertificate -Type Custom -Subject 'CN=My Xbox packages' -FriendlyName 'My Xbox packages' `
    -KeyUsage DigitalSignature -CertStoreLocation 'Cert:\CurrentUser\My' -NotAfter (Get-Date).AddYears(5) `
    -TextExtension @('2.5.29.37={text}1.3.6.1.5.5.7.3.3', '2.5.29.19={text}')
```

It stays in your Windows user, and the console does not need a copy.

## 5. The package

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. From `C:\castlevania` (type `cd C:\castlevania` first).

```powershell
powershell -ExecutionPolicy Bypass -File castlevania-chronicles-xbox\tools\empaquetar.ps1 -Version 1.0.0.0
```

**It worked if** it ends with `listo: C:\castlevania\paquetes\CastlevaniaChronicles_1.0.0.0_x64.msix`, some 33 MB. Next to it, it
leaves `Microsoft.VCLibs.x64.14.00.appx`, Microsoft's C++ libraries, which the console asks for. If you already had certificates of
your own it stops and lists them: pick one with `-Certificado 'CN=My Xbox packages'`.

The package comes out with plain images: a C on a dark background. To use your own, see [ASSETS.md](ASSETS.md).

## 6. Install it

The console has to be in **Developer Mode** ([how to turn it on](https://learn.microsoft.com/windows/uwp/xbox-apps/devkit-activation)),
**with a profile signed in**, and with its portal enabled: in **Dev Home**, on the **Home** tab, **Remote Access Settings**,
tick **Enable Xbox Device Portal** and set a user name and a password. Dev Home shows the address there.

1. On the PC, open that address in a browser: `https://`, the console's numbers and `:11443` at the end. The browser warns that
   the site is not trusted, because the certificate is the console's own: go on anyway, and type that user name and password.
2. On **Home**, under **My games & apps**, press **Add**.
3. Choose `C:\castlevania\paquetes\CastlevaniaChronicles_1.0.0.0_x64.msix` and press **Next**.
4. As a dependency, choose `C:\castlevania\paquetes\Microsoft.VCLibs.x64.14.00.appx`, and press **Start**.

**It worked if** **Castlevania Chronicles** shows up in that list.

## 7. Give it the disc

1. On the console, open **Castlevania Chronicles** once. It has no disc yet and asks for one, in a box the controller cannot use:
   never mind, that first run is what creates its folder. Leave it with the **Xbox** button, which closes it.
2. In the portal, **File explorer** → **LocalAppData** → the folder that starts with `CastlevaniaChronicles` → `LocalState` →
   `disc`. Upload there the **five files** in `C:\castlevania\paquetes\disco`, one at a time: choose it, press **Upload** and wait
   for it to finish. ⚠ As they are, not inside a `.zip`: what the console unpacks by itself, the game cannot read.
3. Open it again. The first time takes a little longer, because it joins the parts.

They are parts because the disc takes 528 MB, and the portal sometimes rejects files that big.

**It worked if** the game says that there is no saved data. That is the game itself, which looks for its memory card as it starts.
The disc stays there: updating the game does not ask for it again.

## 8. Play

| PlayStation | Xbox controller |
|---|---|
| ✕, ○, □ and △ | **A**, **B**, **X** and **Y** |
| L1 and R1; L2 and R2 | **LB** and **RB**; **LT** and **RT** |
| Start and Select | **Menu** and **View** |
| D-pad | D-pad, and also the left stick |

Pressing the right stick in shows how many frames per second it is running at, and pressing it again takes that away.

⚠ **Going out with the Xbox button closes the game**: that is what Developer Mode does. Save first, in the game, as you would on the
PlayStation: what you had not saved is lost.

The picture is 4:3, like the original. The game's project has an experimental widescreen, for the first stage only, and it does not
look right: the edges show, and things come in late. To try it, make a text file named `entorno.txt` with this line,
`CHRONICLES_WIDESCREEN=1`, upload it to `LocalState` and open the game again. Without that file, it goes back to 4:3.

## 9. Update it, or remove it

**A new package**, with new images or because this recipe has changed: `git -C castlevania-chronicles-xbox pull`, then steps 2 (only
its last line), 3 and 5 again, with the version one higher each time — the console refuses a different package with the same number,
and a lower one. Install it on top: the saves, the settings and the disc stay.

**Remove it from the console**: in Dev Home, on the game, the **View** button and **Uninstall**. ⚠ It takes **your saves** with it:
they are `LocalState\carda.sav` and `LocalState\cardb.sav`, the two memory cards, and the portal's **File explorer** lets you
download them first.

**From the PC**: delete `C:\castlevania`, and the certificate if you do not use it for anything else: in `certmgr.msc`, under
**Personal**, and the copy Windows leaves under **Intermediate Certification Authorities**.

## When it goes wrong

| What you see | What it is |
|---|---|
| `A Visual Studio 2022 le falta: …` | That component is not installed: add it with the Visual Studio Installer |
| `Falta Python 3.8 o más nuevo` | There is no Python, or it is an old one. A new Windows has a `python` that only opens the Store: that is not it |
| A step that starts with `preparar-` fails | There is no connection, or it was cut. Run it again |
| `preparar-3-parches` is the one that fails | It was cut right there the time before. Delete `C:\castlevania\game` and run it again |
| `eso no es un .cue` | What goes in `-Disco` is the `.cue`, and not the `.bin` |
| `ese disco es …` | It is another game, or another version: only the American one works, `SLUS-01384` |
| `compilar-4-juego` fails, and its log speaks of memory | The PC has run out of it. Close what you are not using and run it again |
| The console rejects the package, or installs it and it is still the old one | The version did not go up: step 5 with a higher `-Version` |
| The game is installed, and opening it does nothing | Nobody is signed in on the console: it happens after every restart |
| Uploading fails | The game has not been opened yet: its folder does not exist until then (step 7) |
| It keeps asking for the disc | One of the five files is missing from `disc`, or they were uploaded inside a `.zip` (step 7) |

If what happens to you is not in the table, [tell us](../README.md#something-fails).

What the game says about itself is in `LocalState\run.log`, which starts over every time it is opened. The first time it finds the
disc, it says `[Xbox] chronicles.bin: joined 4 parts, 528313296 bytes`.
