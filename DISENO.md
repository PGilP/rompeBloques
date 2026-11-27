# RompeBloques — Documento de diseño

> Documento de diseño inicial. La especificación viva está en `openspec/` (changes en curso y `openspec/specs/` cuando se archiven).

Proyecto personal para aprender Godot. Puzzle de bloques para Android, en vertical.

## Tecnología
- Godot 4 (versión estándar, GDScript, no .NET).
- Exportación: Android (APK). Orientación vertical.
- Código muy comentado: el autor está empezando con Godot.

## Mecánica principal
- Cuadrícula de **8x8**.
- **Bandeja de 3 piezas**: el jugador arrastra cada pieza a la cuadrícula. Al usar las 3, se generan otras 3.
- **Sin rotación**: las piezas se colocan tal como salen.
- Al colocar una pieza, toda **fila o columna completa** se elimina (pueden caer varias a la vez, filas y columnas a la vez).
- **Fin de partida**: ninguna pieza que queda en la bandeja cabe en la cuadrícula.
- Modo único: infinito, por puntos.

## Piezas (clásico variado)
Cada orientación cuenta como una pieza distinta:
- Punto 1x1
- Líneas de 2, 3, 4 y 5 (horizontal y vertical)
- Cuadrados 2x2 y 3x3
- Esquinas pequeñas (3 celdas, 4 orientaciones) y L grandes (5 celdas, 4 orientaciones)
- L de 4 celdas (8 orientaciones)
- T (4 orientaciones)
- S/Z (4 orientaciones)

## Generador de piezas
- Aleatorio con pesos: cuanto más lleno está el tablero, más probables son las piezas pequeñas.
- No garantiza que quepan (el game over es posible), pero evita rachas muy injustas.

## Puntuación (valores iniciales, ajustables)
- **Por celda colocada**: +1 por celda de la pieza.
- **Por líneas**: 10 puntos por celda eliminada × número de líneas eliminadas a la vez
  (1 línea = 80, 2 líneas = 320, 3 líneas = 720…).
- **Racha (combo)**: cada colocación que elimina líneas sube la racha; los puntos de líneas se
  multiplican por la racha. La racha se pierde al colocar 3 piezas seguidas sin eliminar nada.
- **Tablero vacío**: +500 puntos extra (y cambia el estilo artístico, ver abajo).

## Estilos artísticos
Estilos: **Neón**, **Minimalista pastel**, **Pixel art retro**, **Madera**, **Gominolas**.
- Cada estilo cambia fondo, tablero, bloques y efectos. **Solo es visual**: no afecta a las reglas.
- Al **vaciar por completo la cuadrícula**, se pasa a un estilo **aleatorio** distinto del actual.
- El estilo que aparece queda **desbloqueado** para siempre.
- Al principio solo está desbloqueado un estilo (Neón).
- En el menú se puede **elegir el estilo inicial** entre los desbloqueados.

## Feedback de juego (primera versión)
- **Sombra de previsualización** al arrastrar: dónde cae la pieza y qué líneas se completarían.
- **Animaciones al eliminar** líneas, con texto de combo.
- Sin sonido ni vibración por ahora.

## Guardado (local, en el dispositivo)
- Récord de puntuación.
- Partida en curso (tablero, bandeja, puntos, racha, estilo actual): al reabrir se continúa.
- Estilos desbloqueados.

## Fuera de alcance por ahora
Rotación, bloques especiales, power-ups, sonido, vibración, rankings online, monetización, iOS.
