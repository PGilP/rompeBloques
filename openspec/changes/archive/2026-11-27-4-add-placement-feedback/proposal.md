# Proposal

## Why

Tras `3-add-scoring` el juego funciona, pero cuesta apuntar con el dedo (no se ve dónde caerá la pieza) y eliminar líneas no se siente gratificante porque las celdas desaparecen de golpe. Este change añade la información y las animaciones que hacen el juego cómodo y satisfactorio.

## What Changes

- Sombra de previsualización: al arrastrar se ve en qué celdas caerá la pieza.
- Resaltado de las filas y columnas que se completarían al soltar.
- Las piezas que no caben en ningún sitio se muestran atenuadas en la bandeja.
- Animación de la pieza volviendo a la bandeja si se suelta en un sitio inválido.
- Animación de eliminación de líneas (las celdas se encogen y desaparecen con partículas).
- Textos flotantes: puntos ganados, "¡Combo xN!" y "¡Tablero limpio!".

## Capabilities

### New Capabilities
- `placement-feedback`: la información visual mientras se arrastra una pieza y las animaciones de respuesta al colocar y eliminar líneas.

### Modified Capabilities

## Impact

- `board_model.gd` gana una consulta sin efectos para saber qué líneas completaría una colocación.
- `board_view.gd` dibuja la sombra y el resaltado. `tray_view.gd` atenúa piezas y anima el retorno.
- Nuevas escenas de efecto (celda eliminada, texto flotante) en `scenes/effects/`.
- Sin cambios en reglas ni puntuación. Requiere `3-add-scoring` archivado (los textos usan la puntuación y la racha).
