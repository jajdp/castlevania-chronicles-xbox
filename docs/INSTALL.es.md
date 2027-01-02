# Compilarlo e instalarlo

*(English: [INSTALL.md](INSTALL.md))*

De una carpeta vacía al juego en la consola. Los pasos 2, 3 y 5 se siguieron así, con las órdenes de esta página, antes de
publicarla. En un PC de 24 hilos con una conexión rápida tardan unos 5 minutos. El paquete hecho ese día no se ha instalado en una
consola: [lo que se comprobó, y lo que no](HOW-IT-WORKS.es.md#cómo-se-ha-comprobado).

## 1. Lo que necesita el PC

| | |
|---|---|
| **Windows** | 10 u 11, de 64 bits, con 16 GB de memoria, y unos 4 GB libres en la unidad donde se compila |
| **[Git](https://git-scm.com/downloads/win)** | Cualquier versión reciente |
| **[Python](https://www.python.org/downloads/windows/)** | 3.8 o más nuevo |
| **[Visual Studio 2022](https://visualstudio.microsoft.com/vs/older-downloads/)** | Basta el Community, que es gratis. En su instalador: la carga de trabajo **Desarrollo para el escritorio con C++** (*Desktop development with C++*) y, en **Componentes individuales**, **Universal Windows Platform tools** (`Microsoft.VisualStudio.ComponentGroup.UWP.Support`), que su buscador encuentra por el nombre |
| **Tu propio disco** | *Castlevania Chronicles* de PlayStation, la versión americana (`SLUS-01384`), como archivo `.cue` con su `.bin` al lado. No hace falta ninguna BIOS |

Si falta algo, los guiones se paran enseguida y dicen qué. .NET no hay que instalarlo: el paso 2 lo trae y lo deja en su propia
carpeta.

**Todas las órdenes de esta página van en el mismo sitio:**

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una
> ventana **normal**, no «como administrador». Desde la carpeta que se crea para esto, `C:\castlevania`.

## 2. Bajarlo todo

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una
> ventana **normal**, no «como administrador». Estas líneas crean la carpeta, `C:\castlevania`, y entran en ella.

```powershell
mkdir C:\castlevania
cd C:\castlevania
git clone https://github.com/jajdp/castlevania-chronicles-xbox
powershell -ExecutionPolicy Bypass -File castlevania-chronicles-xbox\tools\preparar.ps1
```

La carpeta puede ser otra, siempre que su ruta sea corta y **no lleve espacios**.

`preparar.ps1` trae el proyecto del juego, el motor sobre el que corre, .NET y las bibliotecas de la consola, y aplica los parches.
Nada del juego en sí: esa parte es tuya. Baja unos 520 MB, y con una conexión rápida tarda dos minutos.

**Ha ido bien si** termina con una línea verde, `todo listo en C:\castlevania`. Si se corta a medias, vuelve a ejecutarlo: lo que ya
está se queda como está.

## 3. Compilar el juego, con tu disco

El código del juego no está en ninguno de esos proyectos: se lee de tu disco y se traduce aquí, en tu PC. Pon en la línea la ruta de
**tu** disco:

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una
> ventana **normal**, no «como administrador». Desde `C:\castlevania` (escribe antes `cd C:\castlevania`).

```powershell
powershell -ExecutionPolicy Bypass -File castlevania-chronicles-xbox\tools\compilar.ps1 -Disco 'D:\discs\Castlevania Chronicles (USA).cue'
```

Unos tres minutos, casi todos en `compilar-4-juego`. Va con prioridad baja, así que el PC se puede seguir usando. Tu disco solo se
lee.

**Ha ido bien si** termina con `listo: C:\castlevania\game\salida\CastlevaniaChronicles.exe`, de unos 58 MB, y dice dónde ha dejado tu
disco en partes, que es como lo necesita el paso 7.

## 4. El certificado

Una consola solo instala paquetes firmados, y la firma es tuya. **Una vez y nunca más**, crea un certificado:

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una
> ventana **normal**, no «como administrador». Desde cualquier carpeta.

```powershell
New-SelfSignedCertificate -Type Custom -Subject 'CN=My Xbox packages' -FriendlyName 'My Xbox packages' `
    -KeyUsage DigitalSignature -CertStoreLocation 'Cert:\CurrentUser\My' -NotAfter (Get-Date).AddYears(5) `
    -TextExtension @('2.5.29.37={text}1.3.6.1.5.5.7.3.3', '2.5.29.19={text}')
```

Se queda en tu usuario de Windows, y la consola no necesita una copia.

## 5. El paquete

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una
> ventana **normal**, no «como administrador». Desde `C:\castlevania` (escribe antes `cd C:\castlevania`).

```powershell
powershell -ExecutionPolicy Bypass -File castlevania-chronicles-xbox\tools\empaquetar.ps1 -Version 1.0.0.0
```

**Ha ido bien si** termina con `listo: C:\castlevania\paquetes\CastlevaniaChronicles_1.0.0.0_x64.msix`, de unos 33 MB. Al lado deja
`Microsoft.VCLibs.x64.14.00.appx`, las bibliotecas de C++ de Microsoft, que la consola pide. Si ya tenías otros certificados tuyos,
se para y los enumera: elige uno con `-Certificado 'CN=My Xbox packages'`.

El paquete sale con unas imágenes sencillas: una C sobre un fondo oscuro. Para poner las tuyas, mira [ASSETS.es.md](ASSETS.es.md).

## 6. Instalarlo

La consola tiene que estar en **modo desarrollador** ([cómo se activa](https://learn.microsoft.com/es-es/windows/uwp/xbox-apps/devkit-activation)),
**con un perfil iniciado** y con su portal encendido: en **Dev Home**, pestaña **Home**, **Remote Access Settings**, marca
**Enable Xbox Device Portal** y pon un usuario y una contraseña. La dirección la enseña ahí el propio Dev Home.

1. En el PC, abre esa dirección en un navegador: `https://`, los números de la consola y `:11443` al final. El navegador avisa de
   que el sitio no es de confianza, porque el certificado es de la propia consola: sigue adelante y escribe ese usuario y esa
   contraseña.
2. En **Home**, dentro de **My games & apps**, pulsa **Add**.
3. Elige `C:\castlevania\paquetes\CastlevaniaChronicles_1.0.0.0_x64.msix` y pulsa **Next**.
4. Como dependencia, elige `C:\castlevania\paquetes\Microsoft.VCLibs.x64.14.00.appx`, y pulsa **Start**.

**Ha ido bien si** **Castlevania Chronicles** aparece en esa lista.

## 7. Darle el disco

1. En la consola, abre **Castlevania Chronicles** una vez. Todavía no tiene disco y lo pide, en una caja que con el mando no se puede
   usar: da igual, esa primera vez es la que crea su carpeta. Sal con el botón **Xbox**, que lo cierra.
2. En el portal, **File explorer** → **LocalAppData** → la carpeta que empieza por `CastlevaniaChronicles` → `LocalState` → `disc`.
   Sube ahí los **cinco archivos** de `C:\castlevania\paquetes\disco`, de uno en uno: elígelo, pulsa **Upload** y espera a que
   termine. ⚠ Tal cual, no dentro de un `.zip`: lo que descomprime la propia consola, el juego no lo puede leer.
3. Ábrelo otra vez. La primera tarda un poco más, porque junta las partes.

Va en partes porque el disco ocupa 528 MB, y el portal rechaza a veces archivos tan grandes.

**Ha ido bien si** el juego dice que no hay datos guardados. Es el propio juego, que al empezar busca su tarjeta de memoria. El disco
se queda allí: al actualizar el juego no hay que volver a subirlo.

## 8. Jugar

| PlayStation | Mando de Xbox |
|---|---|
| ✕, ○, □ y △ | **A**, **B**, **X** e **Y** |
| L1 y R1; L2 y R2 | **LB** y **RB**; **LT** y **RT** |
| Start y Select | **Menú** y **Ver** |
| Cruceta | Cruceta, y también la palanca izquierda |

Pulsar hacia dentro la palanca derecha enseña a cuántos fotogramas por segundo va, y pulsarla otra vez lo quita.

⚠ **Salir con el botón Xbox cierra el juego**: es lo que hace el modo desarrollador. Guarda antes, en el juego, como lo harías en la
PlayStation: lo que no hubieras guardado se pierde.

La imagen es 4:3, como la original. El proyecto del juego tiene una pantalla ancha experimental, solo para la primera etapa, y no se
ve bien: se notan los bordes, y hay cosas que entran tarde. Para probarla, haz un archivo de texto llamado `entorno.txt` con esta
línea, `CHRONICLES_WIDESCREEN=1`, súbelo a `LocalState` y abre otra vez el juego. Sin ese archivo, vuelve a 4:3.

## 9. Actualizarlo o quitarlo

**Un paquete nuevo**, con otras imágenes o porque esta receta ha cambiado: `git -C castlevania-chronicles-xbox pull`, y después otra
vez los pasos 2 (solo su última línea), 3 y 5, subiendo la versión cada vez: la consola no admite un paquete distinto con el mismo
número, ni uno más bajo. Se instala encima: las partidas, los ajustes y el disco se quedan.

**Quitarlo de la consola**: en Dev Home, sobre el juego, el botón **Ver** y **Uninstall**. ⚠ Se lleva **tus partidas**: son
`LocalState\carda.sav` y `LocalState\cardb.sav`, las dos tarjetas de memoria, y el **File explorer** del portal deja bajarlas antes.

**Del PC**: borra `C:\castlevania`, y el certificado si no lo usas para nada más: en `certmgr.msc`, dentro de **Personal**, y la copia
que Windows deja en **Entidades de certificación intermedias**.

## Cuando algo sale mal

| Lo que ves | Lo que es |
|---|---|
| `A Visual Studio 2022 le falta: …` | Ese componente no está instalado: añádelo con el instalador de Visual Studio |
| `Falta Python 3.8 o más nuevo` | No hay Python, o es viejo. Un Windows nuevo trae un `python` que solo abre la Tienda: ese no vale |
| Falla un paso que empieza por `preparar-` | No hay conexión, o se ha cortado. Vuelve a ejecutarlo |
| El que falla es `preparar-3-parches` | La vez anterior se cortó justo ahí. Borra `C:\castlevania\game` y vuelve a ejecutarlo |
| `eso no es un .cue` | En `-Disco` va el `.cue`, y no el `.bin` |
| `ese disco es …` | Es otro juego, u otra versión: solo sirve la americana, `SLUS-01384` |
| Falla `compilar-4-juego`, y su registro habla de memoria | El PC se ha quedado sin ella. Cierra lo que no uses y vuelve a ejecutarlo |
| La consola rechaza el paquete, o lo instala y sigue siendo el de antes | La versión no ha subido: el paso 5 con un `-Version` más alto |
| El juego está instalado, y al abrirlo no hace nada | No hay ningún perfil iniciado en la consola: pasa después de cada reinicio |
| Falla la subida | El juego no se ha abierto todavía: hasta entonces no existe su carpeta (paso 7) |
| Sigue pidiendo el disco | Falta en `disc` alguno de los cinco archivos, o se subieron dentro de un `.zip` (paso 7) |

Si lo que te pasa no está en la tabla, [avísanos](../README.es.md#algo-falla).

Lo que el juego cuenta de sí mismo está en `LocalState\run.log`, que empieza de nuevo cada vez que se abre. La primera vez que
encuentra el disco, dice `[Xbox] chronicles.bin: joined 4 parts, 528313296 bytes`.
