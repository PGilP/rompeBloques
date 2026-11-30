# piece-catalog Specification

## Purpose

Define el conjunto fijo de piezas del juego, su forma y su color, y establece que las piezas nunca se rotan.

## Requirements

### Requirement: Conjunto de piezas
El juego SHALL ofrecer exactamente estas 37 piezas, contando cada orientación como una pieza distinta: punto 1x1 (1); líneas de 2, 3, 4 y 5 celdas en horizontal y vertical (8); cuadrados 2x2 y 3x3 (2); rectángulos de 6 celdas 3x2 y 2x3 (2); esquina de 3 celdas (4 orientaciones); L grande de 5 celdas en 3x3 (4); L de 4 celdas (8); T de 4 celdas (4); S/Z de 4 celdas (4).

#### Scenario: Inventario completo
- **WHEN** se consulta el catálogo de piezas
- **THEN** contiene 37 piezas distintas y ninguna forma está repetida

#### Scenario: Piezas conectadas
- **WHEN** se examina cualquier pieza del catálogo
- **THEN** todas sus celdas están conectadas por un lado con al menos otra celda de la pieza (salvo el punto 1x1)

### Requirement: Sin rotación
En el modo clásico, las piezas SHALL colocarse siempre con la orientación con la que aparecen y el jugador no SHALL tener ninguna forma de rotarlas. Solo en el modo con giro el jugador SHALL poder girarlas (ver la capacidad `piece-tray`). Girar una pieza SHALL dar siempre otra pieza del catálogo de la misma familia y el mismo número de celdas, y girarla 4 veces SHALL devolver la pieza original.

#### Scenario: Tocar una pieza
- **WHEN** en el modo clásico el jugador toca una pieza de la bandeja sin arrastrarla
- **THEN** la pieza mantiene su orientación

#### Scenario: Giro dentro del catálogo
- **WHEN** se gira 90° en sentido horario cualquier pieza del catálogo
- **THEN** el resultado es otra pieza del catálogo con la misma familia y el mismo número de celdas, y tras 4 giros vuelve a ser la original

### Requirement: Color de las piezas
Cada pieza SHALL tener un color según su familia (punto, línea, cuadrado, esquina, L, T, S/Z). Sus celdas SHALL conservar ese color al quedar colocadas en el tablero.

#### Scenario: Celdas colocadas conservan el color
- **WHEN** el jugador coloca una pieza T en el tablero
- **THEN** las celdas que ocupa se muestran con el color de la familia T
