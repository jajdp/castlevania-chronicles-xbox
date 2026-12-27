# Cómo funciona

*(English: [HOW-IT-WORKS.md](HOW-IT-WORKS.md))*

## El camino, guion a guion

| Guion | Qué hace |
|---|---|
| `preparar.ps1` | Baja el proyecto del juego y el motor, cada uno en un commit. Le aplica al motor los parches del propio proyecto, y después `patches/01-recompone-uwp.patch`. Trae .NET, el código de cimgui, y SDL2 y Mesa ya compiladas para la consola |
| `compilar.ps1` | Comprueba tu disco y lo parte (`disco.py`). Compila el traductor de RecompOne, lo pasa por tu disco y compila lo que sale. Y compila cimgui |
| `empaquetar.ps1` | Pone en el manifiesto el nombre de tu certificado y la versión, dibuja las imágenes que falten (`mosaicos.py`), y empaqueta y firma |

Lo que comparten está en `comun.ps1`: dónde va cada cosa, cómo se encuentra Visual Studio y cómo deja cada paso su registro.

## Un juego de PlayStation que es C#

RecompOne no emula el procesador de la PlayStation. Lee de tu disco el código del juego y lo vuelve a escribir en C#: 486.000 líneas,
en 12 piezas, que es como lo tiene el juego. El disco lleva una parte que está siempre y once que se turnan en el mismo sitio: el
principio, cada una de las ocho etapas, lo que va después de la primera, y el final.

**Una pieza que no se ha traducido no puede funcionar**, y por eso la primera versión de este port se cerraba al terminar la primera
etapa: entonces el proyecto solo tenía el principio y esa etapa. La versión que se usa aquí tiene las once.

Antes de compilarlo, el proyecto retoca ese código con cuatro programas pequeños suyos: por los bordes de su pantalla ancha, por uno
de sus trucos, por una pausa demasiado larga al cambiar los sonidos, y por los extras: la galería, la entrevista y las películas. En el
PC los ejecuta su propia compilación; aquí lo hace `compilar.ps1`.

## Compilarlo antes

Un programa de .NET se suele compilar mientras se ejecuta, en la máquina que lo ejecuta. Eso no sirve para una app de la consola, así
que **NativeAOT** lo compila todo en el PC, y lo que sale es un solo programa nativo, de 58 MB. Tiene dos consecuencias:

- **Los mods se quedan fuera.** RecompOne los compila y los engancha al juego sobre la marcha, que es justo lo que aquí no hay. El
  parche deja esa parte vacía.
- **Los ajustes.** La parte de .NET que lee y escribe JSON mira el propio programa para saber qué hacer, y algo de eso no tiene código
  nativo. Para los ajustes, esa información se genera al compilar (`RecompOneJson.cs`).

Lo enlaza Visual Studio, y por eso tiene que estar aunque casi todo esto sea C#.

## Lo que cambia en RecompOne

Un parche, sobre nueve de sus archivos, y dos nuevos. Lo que solo tiene sentido en la consola va detrás de `RECOMPONE_UWP`, así que el
motor se sigue pudiendo compilar para el PC.

### Los primeros fotogramas no se enseñan

La consola no tiene OpenGL: lo pone Mesa, encima de Direct3D 12. **Enseñar los primeros fotogramas deja a ese OpenGL sin poder crear
nada más**: desde ahí todo responde `GL_OUT_OF_MEMORY`, con memoria de sobra. Los 32 primeros se dibujan y no se enseñan, medio
segundo, y no pasa. *Por qué*, dentro de Mesa, no se sabe.

### El sonido

La PlayStation da 44.100 muestras por segundo y la consola toca 48.000. Si a SDL se le piden 44.100, le deja la conversión a Windows,
que la hace de la forma barata, y el juego suena apagado y con chasquidos. Ahora abre el sonido de la consola a su propia velocidad, y
convierte con lo que trae la propia SDL. Guarda listos unos 50 ms, y cada 10 segundos escribe en `run.log` cuánto llegaron a bajar.

### Lo demás

- **La ventana** es la de SDL, porque la biblioteca que usa el motor en el PC no existe en la consola. SDL se niega a arrancar si se le
  pide vibración, que allí no tiene, y eso es lo que le pide la biblioteca del motor: ahora le pide solo lo que hay.
- **El mando**: SDL avisa de los mandos que llegan y se van, y la ventana se queda con todos los avisos. En vez de esperarlos, se
  cuentan. Y cada vez que SDL abre uno deja puesto un error, aunque no haya fallado nada. La ventana lo tomaba por suyo, y **encender
  un mando con el juego en marcha cerraba el juego**. Ahora se borra.
- **La barra de menús** necesita un ratón, así que va escondida. En ella vivía el contador de fotogramas: ahora se dibuja solo, y la
  palanca derecha lo enciende y lo apaga.
- **Las ventanas para elegir archivos** se quitan, porque la consola no las tiene.

## Lo que añade este repositorio

- **`src/XboxProgram.cs`**, la entrada. En la consola un programa no empieza como en el PC: el sistema crea la ventana y se la entrega.
  Ese baile lo hace SDL, y el juego corre dentro. También le dice a SDL que no deje pasar el botón **B**, porque en la consola es
  «atrás» y cerraba el juego. Lleva el juego a la carpeta de datos de la app, el único sitio donde puede escribir; junta el disco, si
  está en partes; empieza con la sincronía vertical encendida; y deja en `run.log` todo lo que dice el juego.
- **El proyecto que lo compila**, `src/CastlevaniaChronicles.Xbox.csproj`. Con `-p:XboxUwp=false` da el mismo programa para el PC, para
  buscar un fallo sin la consola.
- **`tools/`** y **`package/`**: los guiones y el manifiesto.

## Dos cosas del paquete que importan

**cimgui, compilada aquí.** Dibuja los avisos y el contador de fotogramas. La que viene hecha, dentro de ImGui.NET, usa partes de
Windows que la consola no tiene, y allí no se carga. Se compila del mismo código, sin esas partes.

**Las bibliotecas de C++ de Microsoft, fuera.** Van como dependencia, `Microsoft.VCLibs.x64.14.00.appx`. Con sus DLL dentro, el paquete
se instala y después no se abre: `0x8027025B`.

## El disco en partes

El `.bin` ocupa 528 MB. El portal de la consola unas veces acepta un archivo tan grande y otras responde con un error 500, sin decir
por qué. En partes de 150 MB los acepta. `disco.py` las hace, y les pone los nombres que busca el juego; el juego las junta la primera
vez que las encuentra, y solo las borra si los tamaños cuadran.

## Lo que no hace

- **No sobrevive a salir a Home.** En el modo desarrollador la consola cierra la app, y al volver empieza de nuevo.
- **No hay forma de llegar a los menús del proyecto**, donde están sus trucos y los ajustes: cuelgan de la barra de menús.
- **La pantalla ancha está apagada, a propósito.** Es la del proyecto, experimental, y solo para la primera etapa. Añade 43 píxeles a
  cada lado, y ahí se ve lo que el juego nunca pensó enseñar. [INSTALL.es.md](INSTALL.es.md#8-jugar) dice cómo probarla.
- **A qué velocidad va en la consola no se ha anotado.** La enseña la palanca derecha.

## Cómo se ha comprobado

El 2026-12-27 se siguieron los pasos 2, 3 y 5 de [INSTALL.es.md](INSTALL.es.md) desde una carpeta vacía, con las órdenes de esa página
y en una ventana que solo conocía Windows, Git, Python y Visual Studio:

- **Bajar, compilar, empaquetar y firmar.** Tardó algo más de 4 minutos, en un PC de 24 hilos. Volver a ejecutar `preparar.ps1` no cambia nada, y
  traducir otra vez el disco da el mismo C#.
- **Lo que va en el paquete.** SDL2 y las cuatro bibliotecas de Mesa son, byte a byte, las del último paquete que se probó en la
  consola. El C# del juego también es el mismo, salvo seis líneas: los retoques del proyecto que allí faltaban.
- **El juego, en marcha en el PC.** El mismo código, compilado con `-p:XboxUwp=false` y jugado por un programa que pulsaba los botones
  de un mando virtual. Juntó las cuatro partes del disco, pasó el aviso de la tarjeta de memoria, el vídeo de inicio, el título y los
  menús, y llegó a la primera pantalla de la primera etapa, con el personaje en ella. El sonido no se quedó nunca sin nada que tocar.
- **Mandos que llegan y se van.** En el PC, con el juego en marcha: se enciende un segundo, se apaga y se vuelve a encender el primero,
  y se apaga el segundo. Sin el arreglo, lo primero de todo eso cerraba el juego.

**El paquete hecho ese día no se ha instalado en una consola.** Allí han estado dos anteriores: el que se usó para jugar la primera
etapa, el 2026-10-09, que solo traía esa etapa; y, el 2026-10-10, uno con la versión del juego que se usa aquí, que arrancó, encontró
el disco y llegó al aviso de la tarjeta de memoria.
