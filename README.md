# Reproductor de Subtítulos LRC por Consola

Este proyecto es un reproductor de subtítulos LRC implementado en Haskell. Permite:

- Leer archivos `.lrc` con información de la canción y sus subtítulos.
- Convertir el archivo LRC en una lista de líneas (`[String]`).
- Reproducir canciones en Windows usando el reproductor por defecto.
- Sincronizar la visualización de subtítulos con la canción (con delay ajustable).

## Uso

1. Coloca el archivo `.mp3` de la canción y su correspondiente `.lrc` en el mismo directorio del proyecto.
2. Modifica el nombre del archivo en `main.hs` o ajusta la función para que lea cualquier LRC.
3. Compila y ejecuta:

```bash
ghc main.hs -o reproductor
./reproductor
