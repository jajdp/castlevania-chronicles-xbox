"""Comprueba tu disco y lo deja en partes para subirlo a la consola. Solo hace falta Python.

    disco.py <disco.cue> <carpeta>

En la carpeta deja chronicles.cue y chronicles.bin.part01, part02... El juego junta las partes la primera vez que las encuentra. Van
partidas porque el portal de la consola rechaza a veces un archivo de 500 MB con un error 500. Tu disco solo se lee."""
import os
import re
import sys

SECTOR, DATOS, PARTE = 2352, 24, 150 * 1024 * 1024


def fuera(mensaje):
    sys.exit("error: " + mensaje)


def leer_cue(ruta):
    """El .bin de tu .cue, y las líneas que van detrás de FILE."""
    crudo = open(ruta, "rb").read()
    if len(crudo) > 65536:
        fuera("eso no es un .cue. En -Disco va el .cue, no el .bin.")
    try:
        texto = crudo.decode("utf-8-sig")
    except UnicodeDecodeError:
        texto = crudo.decode("cp1252", "replace")
    lineas = [x.strip() for x in texto.splitlines() if x.strip()]
    archivos = [re.match(r'FILE\s+(?:"([^"]+)"|(\S+))\s+BINARY', x, re.I) for x in lineas if x.upper().startswith("FILE")]
    if len(archivos) != 1 or not archivos[0]:
        fuera("ese .cue tendría que nombrar un solo archivo .bin, y no es así.")
    nombre = archivos[0].group(1) or archivos[0].group(2)
    bin_ = os.path.join(os.path.dirname(os.path.abspath(ruta)), nombre)
    if not os.path.isfile(bin_):
        fuera(f"el .cue nombra «{nombre}», y no está a su lado.")
    resto = lineas[[x.upper().startswith("FILE") for x in lineas].index(True) + 1:]
    if not any(re.match(r"TRACK\s+01\s+MODE2/2352", x, re.I) for x in resto):
        fuera("la pista tendría que ser MODE2/2352, y no lo es.")
    return bin_, resto


def comprobar(f, total):
    """¿Es el juego que hace falta? Lo dice la lista de archivos del disco."""
    def sector(n):
        f.seek(n * SECTOR + DATOS)
        return f.read(2048)

    if total % SECTOR:
        fuera("el .bin está incompleto: su tamaño no es un número entero de sectores.")
    principal = sector(16)
    if principal[1:6] != b"CD001":
        fuera("el .bin no se puede leer como un disco de PlayStation.")
    donde, cuanto = (int.from_bytes(principal[156 + i:160 + i], "little") for i in (2, 10))
    raiz = b"".join(sector(donde + i) for i in range(min(cuanto, 65536) // 2048))
    if b"SLUS_013.84" not in raiz:
        otro = re.search(rb"S[A-Z]{3}_\d{3}\.\d\d", raiz)
        fuera("ese disco es " + (otro.group().decode() if otro else "otro") + ". Hace falta la versión americana, SLUS-01384.")


def main():
    cue, salida = sys.argv[1:3]
    origen, resto = leer_cue(cue)
    total = os.path.getsize(origen)
    os.makedirs(salida, exist_ok=True)
    with open(origen, "rb") as f:
        comprobar(f, total)
        f.seek(0)
        partes = (total + PARTE - 1) // PARTE
        for n in range(1, partes + 1):
            destino = os.path.join(salida, f"chronicles.bin.part{n:02d}")
            with open(destino + ".tmp", "wb") as g:
                g.write(f.read(PARTE))
            os.replace(destino + ".tmp", destino)
            print(f"{destino}: {os.path.getsize(destino):,} bytes")
    with open(os.path.join(salida, "chronicles.cue"), "w", encoding="ascii", newline="\r\n") as g:
        g.write('FILE "chronicles.bin" BINARY\n' + "".join(f"  {x}\n" for x in resto))
    print(f"SLUS-01384, {total:,} bytes en {partes} partes")


main()
