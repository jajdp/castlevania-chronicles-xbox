# tools/

*(English: [README.md](README.md))*

Se ejecutan en este orden, como dice [`../docs/INSTALL.es.md`](../docs/INSTALL.es.md):

| | |
|---|---|
| `preparar.ps1` | Baja el proyecto del juego, el motor y aquello con lo que se compilan, y aplica los parches |
| `compilar.ps1 -Disco <tu disco>` | Saca de tu disco el código del juego y lo compila, y deja el disco en partes. Lo compila siempre todo, en unos tres minutos |
| `empaquetar.ps1 -Version 1.0.0.0` | Lo empaqueta y lo firma con tu certificado |

Estos son los que usan ellos, y no se ejecutan solos:

| | |
|---|---|
| `comun.ps1` | Lo que comparten los otros tres |
| `disco.py` | Comprueba que tu disco es el que hace falta, y lo parte |
| `mosaicos.py` | Dibuja las imágenes que falten en el paquete |

No hay ninguna ruta que editar: todo va en la carpeta que contiene a este repositorio. Cada paso deja todo lo que dice en
`registros\`, al lado. Lo que significan los mensajes que te piden algo está en
[INSTALL.es.md](../docs/INSTALL.es.md#cuando-algo-sale-mal).

`-Version` tiene que subir en cada paquete. La consola no cambia un paquete instalado por otro que lleve la misma versión, y el
fallo parece que la compilación nueva está rota.
