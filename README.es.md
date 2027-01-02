# Castlevania Chronicles en Xbox — el port UWP

Cómo coger la recompilación estática de *Castlevania Chronicles* (PlayStation, 2001),
[Spicywonda/castlevania-chronicles-recomp](https://github.com/Spicywonda/castlevania-chronicles-recomp), y hacerla correr **en una
Xbox Series X en modo desarrollador**, con tu propio disco.

*(English: [README.md](README.md))* · **[¿Algo falla?](#algo-falla)**

No es un emulador. [RecompOne](https://github.com/BlackLabelHQ/RecompOne) traduce el código de la PlayStation a C#, y aquí ese C# se
compila como un programa nativo para la consola, con NativeAOT, de .NET.

**Para compilarlo e instalarlo: [docs/INSTALL.es.md](docs/INSTALL.es.md)**, de una carpeta vacía al juego en la consola.

## Hasta dónde se ha jugado

- **La primera etapa**, con mando, el 2026-10-09. La versión de ese día solo traía el código de esa etapa, y el juego se cerró al
  terminarla.
- **La versión que se usa aquí las trae todas**, las ocho etapas y el final. En la consola se ha visto que arranca, encuentra el disco
  y llega al aviso de la tarjeta de memoria; el mismo código, compilado para el PC, sigue hasta entrar en la primera etapa. Nadie ha
  confirmado lo que hay después de esa etapa.

Si llegas más lejos, [cuéntalo aquí](https://github.com/jajdp/castlevania-chronicles-xbox/issues/1).

## En qué consola se ha probado

**Una Xbox Series X**, en modo desarrollador. Es el único equipo del que habla lo que se afirma aquí.

**En una Series S no se ha probado nunca, ni una vez.** Es otra máquina: menos memoria para un juego y una GPU más floja. Puede que
funcione, que vaya más lento o que no arranque; aquí no se ha medido nada en ella. Si lo ejecutas en una Series S, lo que veas no es
lo que cuenta este README, y ninguna de sus cifras promete nada sobre esa consola.

## Lo que hay aquí

| | |
|---|---|
| `tools/` | Tres guiones que van de una carpeta vacía a un paquete firmado, con cada cosa en la versión exacta con la que se probó. Y los que usan por dentro: el que prepara tu disco y el que dibuja las imágenes sencillas |
| `patches/` | Lo que cambia en RecompOne, en un solo parche |
| `src/` | La entrada para la consola, y el proyecto que la compila |
| `package/` | El manifiesto. No hay nada que editar en él |
| `docs/` | [El paso a paso](docs/INSTALL.es.md), [cómo funciona](docs/HOW-IT-WORKS.es.md), [las versiones exactas](docs/DEPENDENCIES.es.md) y [las imágenes del paquete](docs/ASSETS.es.md), en inglés y en español |

## Lo que **no** hay aquí

Ni disco, ni código del juego, ni programa compilado, ni paquete, ni imágenes, ni certificado de firma, ni ninguna de las bibliotecas
que van en el paquete: los guiones las traen de donde las publican sus autores. Y **ni una línea del proyecto del juego**, que no
tiene licencia: los guiones lo bajan en tu PC, de su propio repositorio. Mira [`NOTICE.es.md`](NOTICE.es.md).

## Lo que necesitas antes

| | |
|---|---|
| Un PC | Con Windows 10 u 11, Git, Python 3 y Visual Studio 2022. [INSTALL.es.md](docs/INSTALL.es.md) dice qué partes |
| Tu propio disco | *Castlevania Chronicles* de PlayStation, la versión americana. No hace falta ninguna BIOS |
| Una Xbox | En modo desarrollador |

## Lo que hubo que resolver

Es lo que costó tiempo. Los guiones ya se ocupan de todo:

| | Síntoma | Arreglo |
|---|---|---|
| 1 | .NET compila el programa mientras se ejecuta, y eso no sirve para una app de la consola | NativeAOT lo compila antes. Lo que compila código sobre la marcha, que son los mods, se queda fuera |
| 2 | OpenGL deja de poder crear nada, con memoria de sobra | Lo provoca enseñar los primeros fotogramas. Los 32 primeros se dibujan, y no se enseñan |
| 3 | SDL se niega a arrancar | La SDL de la consola no tiene vibración, y la biblioteca del motor se la pide. Se le pide solo lo que hay |
| 4 | El sonido es apagado y chasquea | La conversión de 44,1 a 48 kHz se le dejaba a Windows. Ahora la hace la propia SDL |
| 5 | La imagen se parte | La sincronía vertical iba apagada, porque aún no había archivo de ajustes. Empieza encendida |
| 6 | Los avisos los dibuja una biblioteca que allí no se puede cargar | La que viene hecha es de escritorio. `cimgui` se compila de su código |
| 7 | El juego se cierra al terminar la primera etapa | La primera versión del proyecto solo tenía el código de esa. La que se usa aquí las tiene todas |
| 8 | Encender un mando con el juego en marcha cierra el juego | SDL deja puesto un error al abrirlo, aunque no haya fallado nada, y la ventana lo tomaba por suyo. Ahora se borra |
| 9 | El portal de la consola rechaza a veces el disco, de 528 MB, con un error 500 | Va en partes de 150 MB, y el juego las junta la primera vez |

El detalle está en [HOW-IT-WORKS.es.md](docs/HOW-IT-WORKS.es.md), y [cómo se
comprobó](docs/HOW-IT-WORKS.es.md#cómo-se-ha-comprobado).

## ¿Algo falla?

**[Avísanos aquí](https://github.com/jajdp/castlevania-chronicles-xbox/issues/new/choose)**, tanto si es el juego como si es un paso de la
guía. El formulario pide tu versión, dónde juegas, cómo se repite y **una prueba: el registro, una foto o un vídeo**. Sin ella solo podemos
adivinar.

- **El registro**: `run.log`. Bájalo **antes de volver a abrir el juego**, porque empieza de nuevo. En el portal de la consola, con el juego
  cerrado, está en **File explorer** → **LocalAppData** → la carpeta que empieza por `CastlevaniaChronicles` → `LocalState`, y se baja con
  el icono de la columna **Save**.
- **Una foto o un vídeo**: con el móvil vale. El portal también hace fotos, en **Media capture** → **Capture Screenshot**.
- **Tu partida**, si puedes, dentro de un `.zip`: `LocalState\carda.sav`. Nos ahorra jugar hasta ahí.

Si te va bien, también hay un formulario para decirlo: es lo que menos sabemos.

## Créditos y licencia

**Casi nada de lo que hace que esto funcione es nuestro.** Este repositorio es una receta que junta el trabajo de otros; sin
cualquiera de estas piezas no habría port.

| Qué hace | Quién lo hizo | Licencia |
|---|---|---|
| **[RecompOne](https://github.com/BlackLabelHQ/RecompOne)** — traduce el código de la PlayStation, y hace por debajo el trabajo de la consola | **flaffy** | MIT |
| **[castlevania-chronicles-recomp](https://github.com/Spicywonda/castlevania-chronicles-recomp)** — la recompilación de *Castlevania Chronicles* | **Spicywonda** | ninguna declarada |
| **[.NET](https://github.com/dotnet/runtime)** — el lenguaje, y NativeAOT | **Microsoft** y la **.NET Foundation** | MIT |
| **[Silk.NET](https://github.com/dotnet/Silk.NET)** — con lo que el motor habla con la ventana, el mando y OpenGL | los colaboradores de **Silk.NET** | MIT |
| **[ImGui.NET](https://github.com/ImGuiNET/ImGui.NET)**, **[cimgui](https://github.com/cimgui/cimgui)** y **[Dear ImGui](https://github.com/ocornut/imgui)** — los avisos y el contador de fotogramas | **Eric Mellino**; **Stephan Dilly**; **Omar Cornut** | MIT, las tres |
| **[NVorbis](https://github.com/NVorbis/NVorbis)** y **[StbImageSharp](https://github.com/StbSharp/StbImageSharp)** — leen sonidos e imágenes | **Andrew Ward**; los colaboradores de **StbSharp**, a partir de la stb de **Sean Barrett** | MIT; dominio público o MIT |
| Las letras de los avisos: **[Noto Sans y Noto Sans CJK](https://github.com/notofonts)**, y **[Font Awesome Free](https://fontawesome.com)** | **Google** y **Adobe**; **Fonticons** | SIL Open Font License 1.1 |
| Las letras que hacen de las propias de la PlayStation, sacadas de **[Shinonome](http://openlab.ring.gr.jp/efont/)** | **Yasuyuki Furukawa** y **/efont/** | dominio público |
| **[SDL](https://github.com/libsdl-org/SDL)** — ventana, mando y sonido en la consola | **Sam Lantinga** y los colaboradores de SDL; compilada para la consola por **Daniel Worley**, en [uwp-dep](https://github.com/worleydl/uwp-dep) | zlib |
| **[Mesa](https://mesa3d.org)** — el OpenGL de la consola, en el mismo uwp-dep. Lleva **[zlib](https://zlib.net)**, y `dxil.dll`, de Microsoft | los colaboradores de **Mesa**; para UWP, **[aerisarn](https://github.com/aerisarn/mesa-uwp)**. zlib, **Jean-loup Gailly** y **Mark Adler** | MIT; zlib; y las condiciones de Microsoft |

**La entrada para la consola, los guiones y esta documentación** son de **Recompilaciones**, con [licencia MIT](LICENSE).

Ni RecompOne ni el proyecto del juego tienen nada que ver con este port, y no le dan soporte. Si algo falla aquí, cuéntalo
[aquí](#algo-falla), y no a ellos.

*Castlevania Chronicles* es © Konami. Este proyecto no tiene relación con Konami, con Microsoft ni con los autores de los proyectos de
arriba, y no distribuye nada que les pertenezca: mira [`NOTICE.es.md`](NOTICE.es.md). Los titulares de derechos pueden escribir a
**jajdpmail@gmail.com**.
